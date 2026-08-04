'use strict';
const dayjs = require('dayjs');

const utc = require('dayjs/plugin/utc');
const timezone = require('dayjs/plugin/timezone');
const config = require('../config/config');
const attendanceRepository = require('../repositories/attendanceRepository');
const studentRepository = require('../repositories/studentRepository');
const faceService = require('./faceService');
const locationService = require('./locationService');
const settingsRepository = require('../repositories/settingsRepository');

dayjs.extend(utc);
dayjs.extend(timezone);

const attendanceService = {
    async checkInByFace(studentId, data, ip) {
    const student = await studentRepository.findById(studentId);
    if (!student) throw { status: 404, message: 'Siswa tidak ditemukan.' };

        // Cek status sistem terlebih dahulu
        const systemStatus = await settingsRepository.getSystemStatus();
        if (!systemStatus.is_active) {
            throw { status: 403, message: systemStatus.inactive_reason || 'Absensi sedang dinonaktifkan oleh sekolah.' };
        }

        const now = dayjs().tz(config.attendance.timezone);
        const dateStr = now.format('YYYY-MM-DD');

        const today = dayjs().tz(config.attendance.timezone).format('YYYY-MM-DD');
        const existing = await attendanceRepository.findByStudentAndDate(studentId, today);

        if (existing && (existing.status === 'izin' || existing.status === 'sakit')) {
            throw { status: 403, message: `Anda tidak dapat melakukan absensi karena berstatus ${existing.status.toUpperCase()} hari ini.` };
        }

        // 0.5. Cek Geofencing (Untuk Semua Sesi)
        if (data.latitude && data.longitude) {
            const inRange = locationService.isWithinRange(
                data.latitude,
                data.longitude,
                config.attendance.schoolLat,
                config.attendance.schoolLon,
                config.attendance.allowedRadius
            );

            if (!inRange) {
                throw {
                    status: 403,
                    message: 'Anda berada di luar jangkauan sekolah. Silakan masuk ke area sekolah untuk absen.'
                };
            }
        }

        const isCheckoutSession = this.isCheckoutTime(now);

        if (isCheckoutSession) {
            // Sesi Absen Pulang
            if (!existing) {
                throw { status: 403, message: 'Anda belum melakukan absen pagi. Tidak bisa melakukan absen pulang.' };
            }
            if (existing.check_out_time) {
                throw { status: 409, message: 'Anda sudah melakukan absen pulang hari ini.' };
            }
        } else {
            // Sesi Absen Pagi
            if (existing) {
                throw { status: 409, message: 'Anda sudah melakukan absen pagi hari ini.' };
            }
        }

        // 1.5 Cek apakah wajah sudah terdaftar
        if (!student.face_embedding) {
            throw {
                status: 400,
                message: 'Wajah Anda belum terdaftar. Silakan daftarkan wajah Anda terlebih dahulu melalui menu Registrasi Wajah.'
            };
        }

        // 2. Logika Face Detection
        if (!data.face_detected) {
            await attendanceRepository.logFaceScan({
                student_id: studentId,
                face_detected: false,
                result: 'no_face',
                ip_address: ip
            });
            throw {
                status: 422,
                face_fail_reason: 'no_face_detected',
                message: 'Wajah tidak terdeteksi. Mohon lepas penutup wajah.'
            };
        }

        // Embedding sudah diekstrak di controller layer dan dikirim sebagai face_embedding
        const faceEmbedding = data.face_embedding;

        // Ensure the face is not registered to another student
        const otherStudents = await studentRepository.findOtherRegisteredFaces(studentId);
        for (const other of otherStudents) {
            if (!other.face_embedding) continue;
            const otherScore = faceService.calculateSimilarity(other.face_embedding, faceEmbedding);
            if (faceService.isMatch(otherScore)) {
                throw {
                    status: 422,
                    message: 'Wajah Anda terdaftar pada akun lain. Silakan gunakan akun yang sesuai.'
                };
            }
        }

        const score = faceService.calculateSimilarity(student.face_embedding, faceEmbedding);
        const isMatch = faceService.isMatch(score);


        console.log(`[FaceMatch] Student: ${student.name} (${studentId}) | Score: ${score.toFixed(4)} | Threshold: ${config.face.matchThreshold} | Match: ${isMatch}`);

        if (!isMatch) {
            await attendanceRepository.logFaceScan({
                student_id: studentId,
                face_detected: true,
                match_score: score,
                result: 'mismatch',
                ip_address: ip
            });
            throw {
                status: 422,
                face_fail_reason: 'face_mismatch',
                face_match_score: score,
                fallback: 'qr',
                message: 'Wajah tidak cocok. Gunakan Scan QR sebagai alternatif.'
            };
        }

        // 3. Sukses -> Catat Absensi (Masuk atau Pulang)
        if (isCheckoutSession) {
            const { late_status } = this.determineCheckoutStatus(now);
            await attendanceRepository.updateCheckOut(existing.id, {
                check_out_time: now.toDate(),
                method: 'face',
                status: 'HADIR PULANG',
                late_status,
                note: 'Pulang via Face Scan'
            });

            await attendanceRepository.logFaceScan({
                student_id: studentId,
                face_detected: true,
                match_score: score,
                result: 'success_checkout',
                latitude: data.latitude,
                longitude: data.longitude,
                ip_address: ip
            });

            return {
                status: 'HADIR PULANG',
                late_status,
                method: 'face',
                check_out_time: now.toISOString(),
                message: late_status === 'terlambat'
                    ? `⚠️ Kamu terlambat absen pulang! Jam pulang ${config.attendance.schoolExitTime} - ${config.attendance.schoolExitLateLimit} WIB.`
                    : '✅ Absensi pulang berhasil! Hati-hati di jalan.'
            };
        } else {
            const { late_status } = this.determineStatus(now);
            await attendanceRepository.create({
                student_id: studentId,
                date: today,
                check_in_time: now.toDate(),
                method: 'face',
                status: 'hadir',
                late_status,
                face_match_score: score,
                latitude: data.latitude,
                longitude: data.longitude,
                note: 'Berhasil via Face Scan'
            });

            await attendanceRepository.logFaceScan({
                student_id: studentId,
                face_detected: true,
                match_score: score,
                result: 'success',
                latitude: data.latitude,
                longitude: data.longitude,
                ip_address: ip
            });

            return {
                status: 'hadir',
                late_status,
                method: 'face',
                check_in_time: now.toISOString(),
                message: late_status === 'terlambat'
                    ? `⚠️ Anda terlambat! Jam masuk ${config.attendance.schoolEntryTime} WIB.`
                    : '✅ Absensi berhasil! Selamat datang.'
            };
        }
    },

    async checkInByQR(studentId, qrToken, locationData = {}) {
        const student = await studentRepository.findById(studentId);
        if (!student) throw { status: 404, message: 'Siswa tidak ditemukan.' };

        // Cek status sistem terlebih dahulu
        const systemStatus = await settingsRepository.getSystemStatus();
        if (!systemStatus.is_active) {
            throw { status: 403, message: systemStatus.inactive_reason || 'Absensi sedang dinonaktifkan oleh sekolah.' };
        }

        const now = dayjs().tz(config.attendance.timezone);
        const dateStr = now.format('YYYY-MM-DD');

        // Menggunakan QR Token Global (Satu QR untuk 1 Sekolah)
        // Di sistem nyata, token ini bisa dirotasi tiap jam dan disimpan di database/redis
        const validSchoolQRToken = process.env.SCHOOL_QR_TOKEN || 'SMKN10-ABSEN-VALID';

        if (!qrToken || qrToken.trim() !== validSchoolQRToken) {
            throw { status: 403, message: 'QR Code sekolah tidak valid atau sudah kadaluarsa.' };
        }

        const today = dayjs().tz(config.attendance.timezone).format('YYYY-MM-DD');
        const existing = await attendanceRepository.findByStudentAndDate(studentId, today);

        if (existing && (existing.status === 'izin' || existing.status === 'sakit')) {
            throw { status: 403, message: `Anda tidak dapat melakukan absensi karena berstatus ${existing.status.toUpperCase()} hari ini.` };
        }

        // 0.5 Cek Geofencing
        if (locationData.latitude && locationData.longitude) {
            const inRange = locationService.isWithinRange(
                locationData.latitude,
                locationData.longitude,
                config.attendance.schoolLat,
                config.attendance.schoolLon,
                config.attendance.allowedRadius
            );

            if (!inRange) {
                throw {
                    status: 403,
                    message: 'Anda berada di luar jangkauan sekolah. Silakan masuk ke area sekolah untuk absen via QR.'
                };
            }
        }

        const isCheckoutSession = this.isCheckoutTime(now);

        if (isCheckoutSession) {
            // Sesi Absen Pulang
            if (!existing) {
                throw { status: 403, message: 'Anda belum melakukan absen pagi. Tidak bisa melakukan absen pulang.' };
            }
            if (existing.check_out_time) {
                throw { status: 409, message: 'Anda sudah melakukan absen pulang hari ini.' };
            }
        } else {
            // Sesi Absen Pagi
            if (existing) {
                throw { status: 409, message: 'Anda sudah melakukan absensi hari ini.' };
            }
        }

        if (isCheckoutSession) {
            const { late_status } = this.determineCheckoutStatus(now);
            await attendanceRepository.updateCheckOut(existing.id, {
                check_out_time: now.toDate(),
                method: 'qr',
                status: 'HADIR PULANG',
                late_status,
                note: 'Pulang via QR Fallback'
            });

            return {
                status: 'HADIR PULANG',
                late_status,
                method: 'qr',
                check_out_time: now.toISOString(),
                message: late_status === 'terlambat'
                    ? `⚠️ Kamu terlambat absen pulang! Jam pulang ${config.attendance.schoolExitTime} - ${config.attendance.schoolExitLateLimit} WIB.`
                    : '✅ Absensi pulang berhasil via QR!'
            };
        } else {
            const { late_status } = this.determineStatus(now);
            await attendanceRepository.create({
                student_id: studentId,
                date: today,
                check_in_time: now.toDate(),
                method: 'qr',
                status: 'hadir',
                late_status,
                latitude: locationData.latitude,
                longitude: locationData.longitude,
                note: 'Hadir via QR Fallback'
            });

            return {
                status: 'hadir',
                late_status,
                method: 'qr',
                message: late_status === 'terlambat'
                    ? `⚠️ Anda terlambat! Jam masuk ${config.attendance.schoolEntryTime} WIB.`
                    : '✅ Absensi berhasil via QR!'
            };
        }
    },

    determineStatus(checkInTime) {
        const [hour, minute] = config.attendance.schoolEntryTime.split(':').map(Number);
        const cutoff = checkInTime.clone().hour(hour).minute(minute).second(0);

        return {
            status: 'hadir',
            late_status: checkInTime.isAfter(cutoff) ? 'terlambat' : 'ontime'
        };
    },

    isCheckoutTime(time) {
        const [hour, minute] = (config.attendance.schoolExitTime || '15:00').split(':').map(Number);
        const checkoutStart = time.clone().hour(hour).minute(minute).second(0);
        return time.isAfter(checkoutStart) || time.isSame(checkoutStart);
    },

    determineCheckoutStatus(checkOutTime) {
        const [hour, minute] = (config.attendance.schoolExitLateLimit || '17:00').split(':').map(Number);
        const lateLimit = checkOutTime.clone().hour(hour).minute(minute).second(0);
        return {
            status: 'HADIR PULANG',
            late_status: checkOutTime.isAfter(lateLimit) ? 'terlambat' : 'ontime'
        };
    },

    async getSchoolStatus() {
        const now = dayjs().tz(config.attendance.timezone);
        const dateStr = now.format('YYYY-MM-DD');

        const systemStatus = await settingsRepository.getSystemStatus();

        return {
            is_system_active: systemStatus.is_active,
            system_inactive_reason: systemStatus.inactive_reason,
            current_time: now.format('HH:mm:ss'),
            date: dateStr,
            school_lat: config.attendance.schoolLat,
            school_lon: config.attendance.schoolLon,
            allowed_radius: config.attendance.allowedRadius
        };
    },

    async getTodayStatus(studentId) {
        const today = dayjs().tz(config.attendance.timezone).format('YYYY-MM-DD');
        return await attendanceRepository.findByStudentAndDate(studentId, today);
    },

    async getStudentHistory(studentId) {
        return await attendanceRepository.findByStudent(studentId);
    }
};

module.exports = attendanceService;
