'use strict';
const reportService = require('../services/reportService');

const reportController = {
    async getDailySummary(req, res, next) {
        try {
            const className = req.query.class || req.user.class;
            const date = req.query.date;
            const result = await reportService.getDailySummary(className, date);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getClassSummary(req, res, next) {
        try {
            const classPrefix = req.query.classPrefix || req.user.class || '';
            const result = await reportService.getClassSummary(classPrefix);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getMonthlyReport(req, res, next) {
        try {
            const studentId = req.params.studentId || req.user.id;
            const result = await reportService.getMonthlyReport(studentId);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getBehaviorAnalysis(req, res, next) {
        try {
            const className = req.query.class || req.user.class;
            const result = await reportService.getBehaviorAnalysis(className);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getStudentRecap(req, res, next) {
        try {
            const dayjs = require('dayjs');
            const studentId = req.params.studentId;
            if (!studentId) {
                return res.status(400).json({ success: false, message: 'studentId diperlukan.' });
            }
            // Default: dari bulan lalu sampai hari ini
            const toDate   = req.query.to   || dayjs().format('YYYY-MM-DD');
            const fromDate = req.query.from || dayjs().subtract(1, 'month').format('YYYY-MM-DD');
            const result = await reportService.getStudentRecap(studentId, fromDate, toDate);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    },

    async getClassMonthlyRecap(req, res, next) {
        try {
            const classPrefix = req.query.classPrefix || req.user.class || '';
            const year = req.query.year || new Date().getFullYear();
            const month = req.query.month || (new Date().getMonth() + 1); // 1-12
            const result = await reportService.getClassMonthlyRecap(classPrefix, year, month);
            res.status(200).json({ success: true, data: result });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = reportController;
