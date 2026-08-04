/**
 * reset_siswa.js
 * 
 * Script untuk mereset semua data siswa ke kondisi "belum pernah login":
 * 1. face_registered → 0
 * 2. face_embedding  → NULL
 * 3. Hapus semua sesi (sessions)
 * 4. Hapus semua riwayat absensi (attendance)
 * 5. Hapus semua log face scan (face_scan_logs)
 * 6. Hapus semua pengajuan izin (leave_requests)
 */

const db = require('./src/database/db');

async function resetSiswa() {
    console.log('='.repeat(50));
    console.log('🔄 RESET SISWA - Mengembalikan ke kondisi awal');
    console.log('='.repeat(50));

    try {
        // 1. Reset face_registered dan face_embedding
        const resetFace = await db.query(
            'UPDATE students SET face_registered = 0, face_embedding = NULL'
        );
        console.log(`\
✅ [1/5] Reset face_registered & face_embedding untuk semua siswa`);

        // 2. Hapus semua sessions
        await db.query('DELETE FROM sessions');
        console.log('✅ [2/5] Hapus semua sesi (sessions) → token lama tidak valid lagi');

        // 3. Hapus semua attendance
        await db.query('DELETE FROM attendance');
        console.log('✅ [3/5] Hapus semua riwayat absensi (attendance)');

        // 4. Hapus semua face_scan_logs
        await db.query('DELETE FROM face_scan_logs');
        console.log('✅ [4/5] Hapus semua log face scan (face_scan_logs)');

        // 5. Hapus semua leave_requests
        await db.query('DELETE FROM leave_requests');
        console.log('✅ [5/5] Hapus semua pengajuan izin (leave_requests)');

        // Tampilkan hasil akhir
        console.log('\
' + '='.repeat(50));
        console.log('📋 Data siswa setelah reset:');
        console.log('='.repeat(50));

        const result = await db.query('SELECT id, name, nis, class, attendance_number, face_registered, face_embedding FROM students');
        console.table(result.rows.map(s => ({
            name: s.name,
            nis: s.nis,
            class: s.class,
            no_absen: s.attendan
<truncated 551 bytes>
