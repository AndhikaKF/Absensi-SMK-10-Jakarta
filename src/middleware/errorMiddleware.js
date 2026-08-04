'use strict';
const multer = require('multer');

const errorMiddleware = (err, req, res, next) => {
    // ── Handle Multer errors ───────────────────────────────────────────────
    if (err instanceof multer.MulterError) {
        if (err.code === 'LIMIT_FILE_SIZE') {
            return res.status(413).json({ success: false, message: 'Ukuran file terlalu besar. Maksimum 5MB.' });
        }
        return res.status(400).json({ success: false, message: `Upload error: ${err.message}` });
    }

    // ── Handle file type validation errors ────────────────────────────────
    if (err && err.message && err.message.includes('Hanya file gambar')) {
        return res.status(415).json({ success: false, message: err.message });
    }

    console.error('[Error]', err);

    const status = err.status || 500;
    const message = err.message || 'Terjadi kesalahan pada server internal.';

    res.status(status).json({
        success: false,
        message,
        ...(err.face_fail_reason && { face_fail_reason: err.face_fail_reason }),
        ...(err.fallback && { fallback: err.fallback }),
        ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
    });
};

module.exports = errorMiddleware;
