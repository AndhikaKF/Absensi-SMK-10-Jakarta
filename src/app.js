'use strict';
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const config = require('./config/config');
const errorMiddleware = require('./middleware/errorMiddleware');

// Route imports
const authRoutes = require('./routes/authRoutes');
const attendanceRoutes = require('./routes/attendanceRoutes');
const studentRoutes = require('./routes/studentRoutes');
const leaveRequestRoutes = require('./routes/leaveRequestRoutes');
const reportRoutes = require('./routes/reportRoutes');
const profileRoutes = require('./routes/profileRoutes');
const settingsRoutes = require('./routes/settingsRoutes');

const app = express();

// ── Security Middlewares ─────────────────────────────────────────────────────
app.use(helmet());

// CORS – hanya izinkan origin yang dikenal (Android app + localhost dev)
app.use(cors({
    origin: function (origin, callback) {
        // Allow requests with no origin (mobile apps, curl, etc.)
        if (!origin) return callback(null, true);
        // Allow localhost for development
        if (origin.startsWith('http://localhost') || origin.startsWith('http://10.') || origin.startsWith('http://192.168.')) {
            return callback(null, true);
        }
        callback(new Error('Not allowed by CORS'));
    },
    methods: ['GET', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
}));

app.use(express.json({ limit: '1mb' }));

// ── Rate Limiters ─────────────────────────────────────────────────────────────

// Login: max 10 percobaan per 1 menit per IP
const loginLimiter = rateLimit({
    windowMs: 60 * 1000,   // 1 menit
    max: 10,
    standardHeaders: true,
    legacyHeaders: false,
    message: { success: false, message: 'Terlalu banyak percobaan login. Silakan coba lagi setelah 1 menit.' },
    skip: () => config.nodeEnv === 'test',
});

// Absensi (wajah & QR): max 30 request per 1 menit per IP
const attendanceLimiter = rateLimit({
    windowMs: 60 * 1000,   // 1 menit
    max: 30,
    standardHeaders: true,
    legacyHeaders: false,
    message: { success: false, message: 'Terlalu banyak request absensi. Silakan tunggu sebentar.' },
    skip: () => config.nodeEnv === 'test',
});

// Face register: max 5 kali per 5 menit per IP
const faceRegisterLimiter = rateLimit({
    windowMs: 5 * 60 * 1000, // 5 menit
    max: 5,
    standardHeaders: true,
    legacyHeaders: false,
    message: { success: false, message: 'Terlalu banyak percobaan registrasi wajah. Silakan coba lagi setelah 5 menit.' },
    skip: () => config.nodeEnv === 'test',
});

// ── Routes ────────────────────────────────────────────────────────────────────
app.use('/uploads', express.static(require('path').join(__dirname, '../uploads')));

app.use('/api/auth', loginLimiter, authRoutes);
app.use('/api/attendance', attendanceLimiter, attendanceRoutes);
app.use('/api/students', studentRoutes);           // face-register limiter applied inside studentRoutes
app.use('/api/leave-requests', leaveRequestRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/profile', profileRoutes);
app.use('/api/settings', settingsRoutes);

// Export limiters so routes can use them
app.locals.faceRegisterLimiter = faceRegisterLimiter;

// Health check
app.get('/health', (req, res) => res.status(200).json({ status: 'ok' }));

// 404 handler
app.use((req, res) => {
    res.status(404).json({ success: false, message: 'Resource not found' });
});

// Error handler
app.use(errorMiddleware);

module.exports = app;
