"'use strict';
require('./src/win-tf-helper');
/**
 * migrate_to_firebase.js
 * 
 * Script untuk memigrasikan semua data dari database MySQL lokal ke Firebase Firestore.
 * Membaca data dari tabel MySQL: students, teachers, attendance, leave_requests, face_scan_logs, sessions
 * Dan mengunggahnya ke Firestore collections yang bersangkutan.
 */

const mysql = require('mysql2/promise');
const { firestore } = require('./src/database/db');
const config = require('./src/config/config');

async function migrate() {
    console.log('==================================================');
    console.log('🚀 MEMULAI MIGRASI DATA DARI MYSQL KE FIRESTORE...');
    console.log('==================================================\
');

    if (!config.db.connectionString) {
        console.error('❌ Error: DATABASE_URL tidak ditemukan di .env!');
        process.exit(1);
    }

    let connection;
    try {
        connection = await mysql.createConnection(config.db.connectionString);
        console.log('✅ Berhasil terhubung ke database MySQL.');
    } catch (err) {
        console.error('❌ Gagal terhubung ke MySQL:', err.message);
        process.exit(1);
    }

    try {
        // --- 1. MIGRASI STUDENTS ---
        console.log('\
👤 Memulai migrasi data siswa (students)...');
        const [students] = await connection.execute('SELECT * FROM students');
        console.log(`   Ditemukan ${students.length} siswa di MySQL.`);

        for (const s of students) {
            let embedding = null;
            if (s.face_embedding) {
                try {
                    embedding = JSON.parse(s.face_embedding);
                } catch (e) {
                    embedding = s.face_embedding;
                }
            }

            const docData = {
                name: s.name,
                class: s.class,
                attendance_number: parseInt(s.attendance_number, 10),
                nis: s.nis,
                role: s.role || 'siswa',
                face_embedding: embedding,
<truncated 6220 bytes>
