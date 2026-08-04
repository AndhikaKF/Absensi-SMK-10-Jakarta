'use strict';
const express = require('express');
const router = express.Router();
const path = require('path');
const attendanceController = require('../controllers/attendanceController');
const authMiddleware = require('../middleware/authMiddleware');
const { requireSiswa, requireStaff } = require('../middleware/roleMiddleware');
const multer = require('multer');

// Multer dengan validasi tipe file (hanya gambar) dan ukuran maks 5MB
const upload = multer({
    dest: 'uploads/',
    limits: { fileSize: 5 * 1024 * 1024 }, // 5MB max
    fileFilter: (req, file, cb) => {
        const allowedTypes = /jpeg|jpg|png|webp/;
        const extOk = allowedTypes.test(path.extname(file.originalname).toLowerCase());
        const mimeOk = allowedTypes.test(file.mimetype);
        if (extOk && mimeOk) {
            cb(null, true);
        } else {
            cb(new Error('Hanya file gambar (JPEG, PNG, WEBP) yang diperbolehkan.'));
        }
    }
});

router.use(authMiddleware);

// Siswa routes
router.post('/face', requireSiswa, upload.single('face_image'), attendanceController.checkInFace);
router.post('/qr', requireSiswa, attendanceController.checkInQR);
router.get('/status', attendanceController.getSchoolStatus); // public – hanya data status sistem
router.get('/today', requireSiswa, attendanceController.getTodayStatus);
router.get('/notification-check', requireSiswa, attendanceController.checkNotificationStatus);

// Guru/Admin routes via reportController (usually)
// ...

module.exports = router;
