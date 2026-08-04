'use strict';
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const config = require('../config/config');
const studentRepository = require('../repositories/studentRepository');
const teacherRepository = require('../repositories/teacherRepository');
const sessionRepository = require('../repositories/sessionRepository');

const authService = {
    async loginSiswa(data) {
        const student = await studentRepository.findByLoginCredentials(
            data.name, data.class, data.attendance_number, data.nis
        );

        if (!student) {
            throw { status: 401, message: 'Data siswa tidak ditemukan atau NIS salah.' };
        }

        const token = this.generateToken(student.id, 'siswa');
        const expiredAt = new Date();
        expiredAt.setFullYear(expiredAt.getFullYear() + 1); // 1 year for siswa

        await sessionRepository.create(student.id, 'siswa', token, expiredAt);

        return {
            token,
            expires_in: config.jwt.expiresSiswa,
            user: {
                id: student.id,
                name: student.name,
                class: student.class,
                role: student.role,
                face_registered: student.face_registered
            }
        };
    },

    async loginGuru(nip, password) {
        const teacher = await teacherRepository.findByNip(nip);
        if (!teacher) {
            throw { status: 401, message: 'NIP tidak terdaftar.' };
        }

        const isMatch = await bcrypt.compare(password, teacher.password_hash);
        if (!isMatch) {
            throw { status: 401, message: 'Password salah.' };
        }

        const token = this.generateToken(teacher.id, teacher.role);
        const expiredAt = new Date();
        expiredAt.setDate(expiredAt.getDate() + 30); // 30 days for guru/admin

        await sessionRepository.create(teacher.id, teacher.role, token, expiredAt);

        return {
            token,
            expires_in: config.jwt.expiresGuru,
            user: {
                id: teacher.id,
                name: teacher.name,
                nip: teacher.nip,
                role: teacher.role,
                class_assigned: teacher.class_assigned
            }
        };
    },

    async verifyToken(token) {
        try {
            const decoded = jwt.verify(token, config.jwt.secret);
            const session = await sessionRepository.findByToken(token);

            if (!session) {
                throw new Error('Session not found');
            }

            let user;
            if (decoded.role === 'siswa') {
                user = await studentRepository.findById(decoded.id);
            } else {
                user = await teacherRepository.findById(decoded.id);
            }

            if (!user) {
                throw new Error('User not found');
            }

            return {
                valid: true,
                user: {
                    id: user.id,
                    name: user.name,
                    role: user.role,
                    class: user.class || user.class_assigned,
                    face_registered: user.face_registered || false
                }
            };
        } catch (err) {
            throw { status: 401, message: 'Token tidak valid atau sudah kedaluwarsa.' };
        }
    },

    generateToken(id, role) {
        const expires = role === 'siswa' ? config.jwt.expiresSiswa : config.jwt.expiresGuru;
        return jwt.sign({ id, role }, config.jwt.secret, { expiresIn: expires });
    },

    async logout(token) {
        return await sessionRepository.deleteByToken(token);
    }
};

module.exports = authService;
