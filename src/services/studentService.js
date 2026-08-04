'use strict';
const qrcode = require('qrcode');
const studentRepository = require('../repositories/studentRepository');

const studentService = {
    async registerStudent(data) {
        // 1. Generate QR Code Token
        const qrToken = `QR-${data.nis}-${Math.random().toString(36).substr(2, 9).toUpperCase()}`;

        // 2. Save to DB
        const student = await studentRepository.create({
            ...data,
            qr_code: qrToken
        });

        return student;
    },

    async registerFace(studentId, faceEmbedding) {
        // Store as native array — Firestore handles arrays natively
        // faceService.calculateSimilarity also handles both string and array formats
        return await studentRepository.updateFaceEmbedding(studentId, faceEmbedding);
    },

    async getAllStudents(filters) {
        return await studentRepository.findAll(filters);
    },

    async getStudentDetail(id) {
        return await studentRepository.findById(id);
    },

    async deleteStudent(id) {
        return await studentRepository.delete(id);
    }
};

module.exports = studentService;
