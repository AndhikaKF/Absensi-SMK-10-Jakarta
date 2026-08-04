'use strict';
const express = require('express');
const router = express.Router();
const settingsController = require('../controllers/settingsController');
const authMiddleware = require('../middleware/authMiddleware');
const { requireStaff } = require('../middleware/roleMiddleware');

// Get system status (Public or Authenticated)
router.get('/status', settingsController.getStatus);

// Update system status (Admin only)
router.post('/status', authMiddleware, requireStaff, settingsController.updateStatus);

// Get notification configuration (Authenticated users)
router.get('/notification', authMiddleware, settingsController.getNotificationConfig);

// Update notification configuration (Admin only)
router.post('/notification', authMiddleware, requireStaff, settingsController.updateNotificationConfig);

module.exports = router;