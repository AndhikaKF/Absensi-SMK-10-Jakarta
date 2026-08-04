'use strict';
const { firestore } = require('../database/db');
const db = firestore;
const dayjs = require('dayjs');
const utc = require('dayjs/plugin/utc');
const timezone = require('dayjs/plugin/timezone');
const config = require('../config/config');

dayjs.extend(utc);
dayjs.extend(timezone);

const settingsRepository = {
    async getSystemStatus() {
        try {
            const now = dayjs().tz(config.attendance.timezone);
            const dayOfWeek = now.day(); // 0 = Minggu (Sunday), 6 = Sabtu (Saturday)
            const isWeekend = (dayOfWeek === 0 || dayOfWeek === 6);

            const docRef = db.collection('settings').doc('system_status');
            const docSnap = await docRef.get();
            
            let manualActive = true;
            let manualReason = '';

            if (docSnap.exists) {
                const data = docSnap.data();
                manualActive = data.is_active !== false;
                manualReason = data.inactive_reason || 'Sistem sedang dinonaktifkan oleh sekolah.';
            }

            if (isWeekend) {
                return {
                    is_active: false,
                    inactive_reason: 'Aplikasi dinonaktifkan karena hari libur sekolah (Sabtu & Minggu).',
                    is_weekend: true,
                    manual_active: manualActive
                };
            }

            return {
                is_active: manualActive,
                inactive_reason: manualActive ? '' : manualReason,
                is_weekend: false,
                manual_active: manualActive
            };
        } catch (error) {
            console.error('Error fetching system status:', error);
            const now = dayjs().tz(config.attendance.timezone);
            const dayOfWeek = now.day();
            const isWeekend = (dayOfWeek === 0 || dayOfWeek === 6);
            if (isWeekend) {
                return {
                    is_active: false,
                    inactive_reason: 'Aplikasi dinonaktifkan karena hari libur sekolah (Sabtu & Minggu).',
                    is_weekend: true,
                    manual_active: true
                };
            }
            return {
                is_active: true,
                inactive_reason: '',
                is_weekend: false,
                manual_active: true
            };
        }
    },

    async updateSystemStatus(isActive, reason) {
        const docRef = db.collection('settings').doc('system_status');
        await docRef.set({
            is_active: isActive,
            inactive_reason: reason || '',
            updated_at: new Date()
        }, { merge: true });
        
        return { is_active: isActive, inactive_reason: reason };
    },

    async getNotificationSettings() {
        try {
            const docRef = db.collection('settings').doc('notification_config');
            const docSnap = await docRef.get();
            
            if (!docSnap.exists) {
                // Return default values
                return {
                    morning_enabled: true,
                    morning_reminder_1: "05:35",
                    morning_reminder_2: "06:10",
                    morning_reminder_3: "06:25",
                    evening_enabled: true,
                    evening_reminder_1: "15:00",
                    evening_reminder_2: "16:00",
                    evening_reminder_3: "16:55",
                    holidays: [], // Array of strings YYYY-MM-DD
                    school_days: [1, 2, 3, 4, 5] // 1=Mon, 5=Fri
                };
            }
            
            return docSnap.data();
        } catch (error) {
            console.error('Error fetching notification settings:', error);
            return null;
        }
    },

    async updateNotificationSettings(data) {
        const docRef = db.collection('settings').doc('notification_config');
        await docRef.set({
            ...data,
            updated_at: new Date()
        }, { merge: true });
        
        return data;
    }
};

module.exports = settingsRepository;