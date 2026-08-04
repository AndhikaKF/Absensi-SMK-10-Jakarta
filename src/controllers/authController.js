'use strict';
const authService = require('../services/authService');

const authController = {
    async login(req, res, next) {
        try {
            const { name, class: className, attendance_number, nis, nip, password } = req.body;

            let result;
            if (nis) {
                // Login Siswa
                result = await authService.loginSiswa({ name, class: className, attendance_number, nis });
            } else {
                // Login Guru/Admin
                result = await authService.loginGuru(nip, password);
            }

            res.status(200).json({
                success: true,
                message: 'Login berhasil',
                data: result
            });
        } catch (err) {
            next(err);
        }
    },

    async verifyToken(req, res, next) {
        try {
            const authHeader = req.headers.authorization;
            if (!authHeader) throw { status: 401, message: 'No token provided' };

            const token = authHeader.split(' ')[1];
            const result = await authService.verifyToken(token);

            res.status(200).json({
                success: true,
                data: result
            });
        } catch (err) {
            next(err);
        }
    },

    async logout(req, res, next) {
        try {
            await authService.logout(req.token);
            res.status(200).json({ success: true, message: 'Logout berhasil' });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = authController;
