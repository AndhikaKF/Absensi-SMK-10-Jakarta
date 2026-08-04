'use strict';
require('dotenv').config();

const config = {
  port: parseInt(process.env.PORT, 10) || 3000,
  nodeEnv: process.env.NODE_ENV || 'development',

  db: {
    connectionString: process.env.DATABASE_URL,
  },

  firebase: {
    credentialsPath: process.env.FIREBASE_CREDENTIALS_PATH || './firebase-service-account.json',
  },

  jwt: {
    secret: process.env.JWT_SECRET || 'default_secret_change_in_production',
    expiresSiswa: process.env.JWT_EXPIRES_IN_SISWA || '365d',
    expiresGuru: process.env.JWT_EXPIRES_IN_GURU || '30d',
  },

  attendance: {
    schoolEntryTime: process.env.SCHOOL_ENTRY_TIME || '06:30',
    schoolExitTime: process.env.SCHOOL_EXIT_TIME || '15:00',
    schoolExitLateLimit: process.env.SCHOOL_EXIT_LATE_LIMIT || '17:00',
    timezone: process.env.TIMEZONE || 'Asia/Jakarta',
    // Centroid dari polygon batas sekolah SMKN 10 Jakarta (rata-rata 7 titik koordinat)
    schoolLat: parseFloat(process.env.SCHOOL_LAT) || -6.255605,
    schoolLon: parseFloat(process.env.SCHOOL_LON) || 106.869824,
    // Legacy radius (tidak digunakan, geofencing kini pakai polygon di locationService.js)
    allowedRadius: parseInt(process.env.ALLOWED_RADIUS_METERS) || 200,
  },

  face: {
    matchThreshold: parseFloat(process.env.FACE_MATCH_THRESHOLD) || 0.38,
  },
};

module.exports = config;
