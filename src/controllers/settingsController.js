'use strict';
const settingsRepository = require('../repositories/settingsRepository');

const settingsController = {
    async getStatus(req, res, next) {
        try {
            const status = await settingsRepository.getSystemStatus();
            res.status(200).json({ success: true, data: status });
        } catch (err) {
            next(err);
        }
    },

    async updateStatus(req, res, next) {
        try {
            const { is_active, inactive_reason } = req.body;
            
            // Validate inputs
            if (typeof is_active !== 'boolean') {
                return res.status(400).json({ success: false, message: 'is_active must be a boolean' });
            }

            const updatedStatus = await settingsRepository.updateSystemStatus(is_active, inactive_reason);
            
            res.status(200).json({ 
                success: true, 
                message: 'Status sistem berhasil diperbarui',
                data: updatedStatus
            });
        } catch (err) {
            next(err);
        }
    },

    async getNotificationConfig(req, res, next) {
        try {
            const config = await settingsRepository.getNotificationSettings();
            if (!config) {
                return res.status(500).json({ success: false, message: 'Failed to fetch notification settings' });
            }
            res.status(200).json({ success: true, data: config });
        } catch (err) {
            next(err);
        }
    },

    async updateNotificationConfig(req, res, next) {
        try {
            const updatedConfig = await settingsRepository.updateNotificationSettings(req.body);
            res.status(200).json({ 
                success: true, 
                message: 'Pengaturan notifikasi berhasil diperbarui',
                data: updatedConfig
            });
        } catch (err) {
            next(err);
        }
    }
};

module.exports = settingsController;