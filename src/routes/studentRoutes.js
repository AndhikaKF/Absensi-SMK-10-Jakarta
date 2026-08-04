'use strict';
const express = require('express');
const router = express.Router();
const path = require('path');
const multer = require('multer');
const studentController = require('../controllers/studentController');
const authMiddleware = require('../middleware/authMiddleware');
const { requireSiswa, requireAdmin } = require('../middleware/roleMiddleware');
const rateLimit = require('express-rate-limit');

// Face register limiter: max 5 percobaan per 5 menit per IP
const faceRegisterLimiter = rateLimit({
    windowMs: 5 * 60 * 1000,
    max: 5,
    standardHeaders: true,
    legacyHeaders: false,
    message: { success: false, message: 'Terlalu banyak percobaan registrasi wajah. Silakan coba lagi setelah 5 menit.' },
});

// Multer dengan validasi tipe file dan ukuran maksimum 5MB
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

// Admin-only management
router.get('/', requireAdmin, studentController.getAll);
router.post('/', requireAdmin, studentController.create);
router.delete('/:id', requireAdmin, studentController.delete);

// Student face registration (rate-limited + file validated)
router.post('/face-register', requireSiswa, faceRegisterLimiter, upload.single('face_image'), studentController.registerFace);

module.exports = router;
