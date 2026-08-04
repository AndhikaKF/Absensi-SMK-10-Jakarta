'use strict';
const express = require('express');
const router = express.Router();
const path = require('path');
const leaveRequestController = require('../controllers/leaveRequestController');
const authMiddleware = require('../middleware/authMiddleware');
const { requireSiswa, requireStaff } = require('../middleware/roleMiddleware');
const multer = require('multer');

// Upload bukti: max 5MB, hanya gambar atau PDF
const upload = multer({
    dest: 'uploads/proofs/',
    limits: { fileSize: 5 * 1024 * 1024 }, // 5MB max
    fileFilter: (req, file, cb) => {
        const allowedTypes = /jpeg|jpg|png|webp|pdf/;
        const extOk = allowedTypes.test(path.extname(file.originalname).toLowerCase());
        const mimeOk = /image\/(jpeg|png|webp)|application\/pdf/.test(file.mimetype);
        if (extOk && mimeOk) {
            cb(null, true);
        } else {
            cb(new Error('Hanya file gambar (JPEG, PNG, WEBP) atau PDF yang diperbolehkan sebagai bukti.'));
        }
    }
});

router.use(authMiddleware);

// Siswa
router.post('/', requireSiswa, upload.single('attachment'), leaveRequestController.submitRequest);
router.get('/my', requireSiswa, leaveRequestController.getMyRequests);

// Guru/Staff
router.get('/pending', requireStaff, leaveRequestController.getPendingRequests);
router.get('/today', requireStaff, leaveRequestController.getTodayLeaveByClass);
router.get('/student/:studentId', requireStaff, leaveRequestController.getStudentRequests);
router.patch('/:id/status', requireStaff, leaveRequestController.updateStatus);

module.exports = router;
