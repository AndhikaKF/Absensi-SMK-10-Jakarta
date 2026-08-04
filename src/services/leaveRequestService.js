'use strict';
const leaveRequestRepository = require('../repositories/leaveRequestRepository');
const attendanceRepository = require('../repositories/attendanceRepository');
const dayjs = require('dayjs');
const utc = require('dayjs/plugin/utc');
const timezone = require('dayjs/plugin/timezone');

dayjs.extend(utc);
dayjs.extend(timezone);

const VALID_TYPES = ['izin', 'sakit'];
const TZ = 'Asia/Jakarta';

const leaveRequestService = {
    async createRequest(studentId, data) {
        // ── Validasi tipe izin ─────────────────────────────────────────────
        if (!data.type || !VALID_TYPES.includes(data.type)) {
            throw { status: 400, message: `Tipe pengajuan tidak valid. Gunakan salah satu: ${VALID_TYPES.join(', ')}.` };
        }

        // ── Validasi alasan tidak boleh kosong ─────────────────────────────
        if (!data.reason || !data.reason.trim()) {
            throw { status: 400, message: 'Alasan pengajuan wajib diisi.' };
        }

        // ── Validasi format tanggal ────────────────────────────────────────
        const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
        if (!data.start_date || !dateRegex.test(data.start_date)) {
            throw { status: 400, message: 'Format tanggal mulai tidak valid. Gunakan format YYYY-MM-DD.' };
        }
        if (!data.end_date || !dateRegex.test(data.end_date)) {
            throw { status: 400, message: 'Format tanggal selesai tidak valid. Gunakan format YYYY-MM-DD.' };
        }

        const today = dayjs().tz(TZ).startOf('day');
        const startDate = dayjs.tz(data.start_date, TZ).startOf('day');
        const endDate = dayjs.tz(data.end_date, TZ).startOf('day');

        // ── Tanggal selesai tidak boleh sebelum tanggal mulai ──────────────
        if (endDate.isBefore(startDate)) {
            throw { status: 400, message: 'Tanggal selesai tidak boleh sebelum tanggal mulai.' };
        }

        // ── Tanggal mulai tidak boleh lebih dari 7 hari ke belakang ────────
        const maxRetrodays = 7;
        if (startDate.isBefore(today.subtract(maxRetrodays, 'day'))) {
            throw { status: 400, message: `Pengajuan retroaktif hanya diizinkan maksimal ${maxRetrodays} hari ke belakang.` };
        }

        // ── Durasi maks 30 hari ────────────────────────────────────────────
        if (endDate.diff(startDate, 'day') > 30) {
            throw { status: 400, message: 'Durasi pengajuan maksimal 30 hari.' };
        }

        // ── 1. Cek apakah siswa masih punya pengajuan PENDING ─────────────
        const activePending = await leaveRequestRepository.findActivePendingByStudent(studentId);
        if (activePending && activePending.length > 0) {
            throw {
                status: 409,
                message: 'Anda masih memiliki pengajuan izin/sakit yang sedang menunggu persetujuan Admin. Mohon tunggu proses persetujuan selesai.'
            };
        }

        // ── 2. Cek apakah ada pengajuan yang bentrok/beririsan tanggal ──────
        const conflicts = await leaveRequestRepository.findConflictingRequests(studentId, data.start_date, data.end_date);
        if (conflicts && conflicts.length > 0) {
            throw {
                status: 409,
                message: 'Anda sudah mengajukan izin/sakit untuk tanggal yang sama atau beririsan.'
            };
        }

        // ── 3. Cek apakah siswa sudah melakukan absensi hadir pada tanggal tsb ──
        for (let d = dayjs(startDate); d.isBefore(endDate) || d.isSame(endDate, 'day'); d = d.add(1, 'day')) {
            const dateStr = d.format('YYYY-MM-DD');
            const existingAtt = await attendanceRepository.findByStudentAndDate(studentId, dateStr);
            if (existingAtt && (existingAtt.status === 'hadir' || existingAtt.status === 'HADIR PULANG')) {
                throw {
                    status: 409,
                    message: `Anda sudah melakukan absensi hadir pada tanggal ${dateStr}, sehingga tidak bisa mengajukan izin/sakit.`
                };
            }
        }

        return await leaveRequestRepository.create({
            student_id: studentId,
            start_date: data.start_date,
            end_date: data.end_date,
            type: data.type,
            reason: data.reason,
            proof_url: data.proof_url
        });
    },

    async getMyRequests(studentId) {
        return await leaveRequestRepository.findByStudent(studentId);
    },

    async getPendingRequests(className) {
        return await leaveRequestRepository.findPendingByClass(className);
    },

    async approveRequest(id, teacherId) {
        const request = await leaveRequestRepository.findById(id);
        if (!request) throw { status: 404, message: 'Pengajuan tidak ditemukan.' };

        // Update status pengajuan
        const updated = await leaveRequestRepository.updateStatus(id, 'approved', teacherId);

        // Update/Insert status di tabel attendance untuk rentang tanggal
        const startDate = new Date(request.start_date);
        const endDate = new Date(request.end_date);
        
        // Loop tiap hari
        for (let d = new Date(startDate); d <= endDate; d.setDate(d.getDate() + 1)) {
            const dateStr = d.toLocaleDateString('sv-SE', { timeZone: 'Asia/Jakarta' });
            
            const attendanceData = {
                student_id: request.student_id,
                date: dateStr,
                status: request.type, // 'izin' atau 'sakit'
                note: `Disetujui dari pengajuan ${request.type}`
            };

            const existing = await attendanceRepository.findByStudentAndDate(request.student_id, dateStr);
            if (!existing) {
                await attendanceRepository.create(attendanceData);
            }
        }

        return updated;
    },

    async rejectRequest(id, teacherId) {
        return await leaveRequestRepository.updateStatus(id, 'rejected', teacherId);
    },

    async getTodayLeaveByClass(classPrefix) {
        return await leaveRequestRepository.findTodayByClass(classPrefix);
    }
};

module.exports = leaveRequestService;
