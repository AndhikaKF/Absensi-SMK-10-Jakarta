'use strict';
const attendanceService = require('../services/attendanceService');
const attendanceRepository = require('../repositories/attendanceRepository');
const settingsRepository = require('../repositories/settingsRepository');
const leaveRequestRepository = require('../repositories/leaveRequestRepository');
const dayjs = require('dayjs');
const config = require('../config/config');

const attendanceController = {
    async checkInFace(req, res, next) {
        try {
            const studentId = req.user.id;
            const ip = req.ip;
            // Prepare data object, include face detection status and embedding
            const body = req.body || {};
            if (req.file && req.file.path) {
                const faceRecognition = require('../services/faceRecognitionService');
                const embedding = await faceRecognition.getEmbeddingFromFile(req.file.path);
                if (!embedding) {
                    // No face detected in uploaded image
                    await attendanceRepository.logFaceScan({
                        student_id: studentId,
                        face_detected: false,
                        result: 'no_face',
                        ip_address: ip
                    });
                    throw { status: 422, face_fail_reason: 'no_face_detected', message: 'Wajah tidak terdeteksi pada foto yang diunggah.' };
                }
                body.face_detected = true;
                body.face_embedding = embedding;

                // Tambahkan Watermark Lokasi & Timestamp pada gambar yang diunggah
                try {
                    const canvas = require('canvas');
                    const fs = require('fs');
                    const dayjs = require('dayjs');
                    const config = require('../config/config');

                    const img = await canvas.loadImage(req.file.path);
                    const cvs = canvas.createCanvas(img.width, img.height);
                    const ctx = cvs.getContext('2d');
                    ctx.drawImage(img, 0, 0);
                    
                    ctx.fillStyle = 'white';
                    ctx.shadowColor = 'black';
                    ctx.shadowBlur = 5;
                    ctx.shadowOffsetX = 2;
                    ctx.shadowOffsetY = 2;
                    ctx.textAlign = 'right';
                    
                    // Teks Lokasi
                    ctx.font = 'bold 24px Arial';
                    ctx.fillText('Area SMKN 10 Jakarta', img.width - 20, img.height - 50);
                    
                    // Waktu
                    const timeStr = dayjs().tz(config.attendance.timezone).format('YYYY/MM/DD HH:mm:ss');
                    ctx.font = '20px Arial';
                    ctx.fillText(timeStr, img.width - 20, img.height - 20);
                    
                    const buffer = cvs.toBuffer('image/jpeg');
                    fs.writeFileSync(req.file.path, buffer);
                } catch (e) {
                    console.error('Gagal menambahkan watermark:', e);
                }
            } else {
                body.face_detected = false;
            }
            const result = await attendanceService.checkInByFace(studentId, body, ip);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            // Forward face_match_score ke error response jika ada
            if (err.face_match_score !== undefined) {
                return res.status(err.status || 422).json({
                    success: false,
                    message: err.message,
                    face_fail_reason: err.face_fail_reason,
                    face_match_score: err.face_match_score,
                    fallback: err.fallback || null
                });
            }
            next(err);
        }
    },

    async checkInQR(req, res, next) {
        try {
            const studentId = req.user.id;
            const { qr_token, latitude, longitude } = req.body;
            console.log(`DEBUG QR: Student ${studentId} scan token: [${qr_token}]`);
            const result = await attendanceService.checkInByQR(studentId, qr_token, { latitude, longitude });

            res.status(200).json({
                success: true,
                data: result
            });
        } catch (err) {
            next(err);
        }
    },
    async getSchoolStatus(req, res, next) {
        try {
            const result = await attendanceService.getSchoolStatus();
            res.status(200).json({
                success: true,
                data: result
            });
        } catch (err) {
            next(err);
        }
    },
    async getTodayStatus(req, res, next) {
        try {
            const studentId = req.user.id;
            const result = await attendanceService.getTodayStatus(studentId);
            res.status(200).json({
                success: true,
                data: result // null if not attended, object if attended
            });
        } catch (err) {
            next(err);
        }
    },
    
    async checkNotificationStatus(req, res, next) {
        try {
            const studentId = req.user.id;
            const today = dayjs().tz(config.attendance.timezone).format('YYYY-MM-DD');

            // Get notification config
            const notifConfig = await settingsRepository.getNotificationSettings();
            
            // Check if system is active
            const systemStatus = await settingsRepository.getSystemStatus();
            
            // Check attendance for today
            const attendance = await attendanceRepository.findByStudentAndDate(studentId, today);
            
            // Check approved leave request for today
            const leaveRequests = await leaveRequestRepository.findByStudent(studentId);
            const todayLeave = leaveRequests.find(lr => lr.date === today && lr.status === 'approved');

            // Logic for notification eligibility
            let should_notify_morning = false;
            let should_notify_evening = false;
            
            if (systemStatus.is_active && !todayLeave) {
                // Morning logic: notify if no attendance record at all
                if (!attendance || !attendance.check_in_time) {
                    should_notify_morning = true;
                }
                
                // Evening logic: notify if attended in morning but no check_out_time yet
                if (attendance && attendance.check_in_time && !attendance.check_out_time) {
                    should_notify_evening = true;
                }
            }

            res.status(200).json({
                success: true,
                data: {
                    should_notify_morning,
                    should_notify_evening,
                    notification_config: notifConfig
                }
            });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = attendanceController;
