'use strict';
const studentService = require('../services/studentService');
const faceRecognitionService = require('../services/faceRecognitionService');
const studentRepository = require('../repositories/studentRepository');
const faceService = require('../services/faceService');

const studentController = {
    async registerFace(req, res, next) {
        try {
            const studentId = req.user.id;

            if (!req.file || !req.file.path) {
                return res.status(400).json({
                    success: false,
                    message: 'Foto wajah wajib diunggah untuk registrasi.'
                });
            }

            // Cek apakah siswa sudah pernah mendaftar wajah
            const student = await studentRepository.findById(studentId);
            if (!student) {
                return res.status(404).json({ success: false, message: 'Data siswa tidak ditemukan.' });
            }
            if (student.face_registered === true && student.face_embedding) {
                return res.status(409).json({
                    success: false,
                    message: 'Wajah kamu sudah terdaftar sebelumnya.'
                });
            }

            // Ekstrak embedding nyata dari foto yang diunggah
            const embedding = await faceRecognitionService.getEmbeddingFromFile(req.file.path);

            if (!embedding) {
                return res.status(422).json({
                    success: false,
                    message: 'Wajah tidak terdeteksi pada foto. Pastikan wajah Anda terlihat jelas dan pencahayaan cukup.'
                });
            }

            // Cek apakah wajah ini sudah terdaftar di akun siswa lain
            const otherStudents = await studentRepository.findOtherRegisteredFaces(studentId);
            for (const other of otherStudents) {
                if (!other.face_embedding) continue;
                const score = faceService.calculateSimilarity(other.face_embedding, embedding);
                if (faceService.isMatch(score)) {
                    return res.status(409).json({
                        success: false,
                        message: 'Wajah ini sudah terdaftar pada akun siswa lain. Gunakan wajah kamu sendiri untuk registrasi.'
                    });
                }
            }

            const result = await studentService.registerFace(studentId, embedding);
            res.status(200).json({
                success: true,
                message: 'Registrasi wajah berhasil.',
                data: { face_registered: result.face_registered }
            });
        } catch (err) {
            next(err);
        }
    },

    async getAll(req, res, next) {
        try {
            const result = await studentService.getAllStudents(req.query);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async create(req, res, next) {
        try {
            const result = await studentService.registerStudent(req.body);
            res.status(201).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async delete(req, res, next) {
        try {
            const { id } = req.params;
            await studentService.deleteStudent(id);
            res.status(200).json({ success: true, message: 'Data siswa berhasil dihapus' });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = studentController;