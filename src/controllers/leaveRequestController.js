'use strict';
const leaveRequestService = require('../services/leaveRequestService');

const leaveRequestController = {
    async submitRequest(req, res, next) {
        try {
            const studentId = req.user.id;
            // Normalize path separators to forward slashes for URL use
            const proofUrl = req.file ? req.file.path.replace(/\\/g, '/') : null;
            const data = {
                ...req.body,
                proof_url: proofUrl
            };
            const result = await leaveRequestService.createRequest(studentId, data);
            res.status(201).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getMyRequests(req, res, next) {
        try {
            const studentId = req.user.id;
            const result = await leaveRequestService.getMyRequests(studentId);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getPendingRequests(req, res, next) {
        try {
            const className = req.query.classPrefix || req.user.class || null;
            const result = await leaveRequestService.getPendingRequests(className);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async updateStatus(req, res, next) {
        try {
            const { id } = req.params;
            const { status } = req.body; // 'approved' or 'rejected'
            const teacherId = req.user.id;

            let result;
            if (status === 'approved') {
                result = await leaveRequestService.approveRequest(id, teacherId);
            } else if (status === 'rejected') {
                result = await leaveRequestService.rejectRequest(id, teacherId);
            } else {
                throw { status: 400, message: 'Status tidak valid. Gunakan "approved" atau "rejected".' };
            }

            res.status(200).json({
                success: true,
                message: `Pengajuan berhasil di-${status}.`,
                data: result
            });
        } catch (err) {
            next(err);
        }
    },

    async getStudentRequests(req, res, next) {
        try {
            const { studentId } = req.params;
            const result = await leaveRequestService.getMyRequests(studentId);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getTodayLeaveByClass(req, res, next) {
        try {
            const classPrefix = req.query.class || '';
            const result = await leaveRequestService.getTodayLeaveByClass(classPrefix);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = leaveRequestController;
