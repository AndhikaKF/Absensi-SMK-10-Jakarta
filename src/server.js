'use strict';
// Load .env first so FIREBASE_CREDENTIALS_PATH is available
require('dotenv').config();

// Set GOOGLE_APPLICATION_CREDENTIALS before any Firebase modules are loaded.
// The Firestore gRPC layer (google-gax) resolves credentials independently
// from the Admin SDK and requires this env var.
const path = require('path');
const fs = require('fs');
const credPath = path.resolve(process.env.FIREBASE_CREDENTIALS_PATH || './firebase-service-account.json');
if (fs.existsSync(credPath)) {
    process.env.GOOGLE_APPLICATION_CREDENTIALS = credPath;
}

require('./win-tf-helper');
const app = require('./app');
const config = require('./config/config');
const { startAutoAlfaJob } = require('./jobs/autoAlfa.job');

const PORT = config.port;

// Prevent server crash from unhandled Face-API / TensorFlow rejections
process.on('unhandledRejection', (reason, promise) => {
    console.error('[UnhandledRejection] Caught unhandled rejection at:', promise, 'reason:', reason?.message || reason);
    // Do NOT exit — keep server alive
});

process.on('uncaughtException', (err) => {
    console.error('[UncaughtException] Caught uncaught exception:', err.message || err);
    // Only exit for truly fatal errors
    if (err.message && err.message.includes('EADDRINUSE')) {
        process.exit(1);
    }
});

// Start Cron Jobs
startAutoAlfaJob();

const server = app.listen(PORT, () => {
    console.log(`========================================`);
    console.log(`🚀 Absensi Backend running on port ${PORT}`);
    console.log(`📅 Mode: ${config.nodeEnv}`);
    console.log(`📍 Timezone: ${config.attendance.timezone}`);
    console.log(`========================================`);
});

// Graceful stop
process.on('SIGTERM', () => {
    console.log('SIGTERM signal received: closing HTTP server');
    server.close(() => {
        console.log('HTTP server closed');
        process.exit(0);
    });
});
