'use strict';
const express = require('express');
const router = express.Router();
const reportController = require('../controllers/reportController');
const authMiddleware = require('../middleware/authMiddleware');
const { requireStaff } = require('../middleware/roleMiddleware');

router.use(authMiddleware);

router.get('/daily', requireStaff, reportController.getDailySummary);
router.get('/class-summary', requireStaff, reportController.getClassSummary);
router.get('/monthly/:studentId', reportController.getMonthlyReport);
router.get('/monthly', reportController.getMonthlyReport);
router.get('/behavior', requireStaff, reportController.getBehaviorAnalysis);
router.get('/student-recap/:studentId', requireStaff, reportController.getStudentRecap);
router.get('/class-monthly-recap', requireStaff, reportController.getClassMonthlyRecap);

module.exports = router;
