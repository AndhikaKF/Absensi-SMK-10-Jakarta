'use strict';
const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const studentRepository = require('../repositories/studentRepository');
const teacherRepository = require('../repositories/teacherRepository');

// Always fetch fresh data from DB so face_registered is always accurate
router.get('/', authMiddleware, async (req, res) => {
    try {
        let user;
        if (req.user.role === 'siswa') {
            user = await studentRepository.findById(req.user.id);
        } else {
            user = await teacherRepository.findById(req.user.id);
        }

        if (!user) {
            return res.status(404).json({ success: false, message: 'User not found' });
        }

        // Return only safe fields (don't expose face_embedding vector)
        res.status(200).json({
            success: true,
            data: {
                id: user.id,
                name: user.name,
                role: user.role,
                nis: user.nis || null,
                class: user.class || user.class_assigned || null,
                face_registered: user.face_registered || false,
            }
        });
    } catch (err) {
        res.status(500).json({ success: false, message: 'Gagal mengambil profil.' });
    }
});

module.exports = router;
