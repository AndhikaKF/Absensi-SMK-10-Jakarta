'use strict';
const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const { requireAdmin } = require('../middleware/roleMiddleware');

router.use(authMiddleware);
router.use(requireAdmin);

// CRUD Guru (Admin only)
// router.get('/', teacherController.getAll);
// router.post('/', teacherController.create);

module.exports = router;
