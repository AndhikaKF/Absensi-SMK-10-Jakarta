"const mysql = require('mysql2/promise');
const attendanceService = require('./src/services/attendanceService');
const studentRepository = require('./src/repositories/studentRepository');

async function runFaceAttendanceTest() {
    console.log('=== INTEGRATION TEST: FACE ATTENDANCE SIMILARITY ===\
');

    const connection = await mysql.createConnection({
        host: 'localhost',
        user: 'root',
        password: '',
        database: 'absensi_db'
    });

    // 1. Get info on Andi Pratama
    let [rows] = await connection.execute("SELECT id, name, face_registered, face_embedding FROM students WHERE name = 'Andi Pratama'");
    const andi = rows[0];
    if (!andi) {
        console.error('Andi Pratama tidak ditemukan.');
        await connection.end();
        return;
    }

    console.log(`1. Info Siswa (Awal):`);
    console.log(`   Nama: ${andi.name}`);
    
    // Clean up any existing attendance for today to prevent Conflict errors during the test
    const today = new Date().toISOString().slice(0, 10);
    await connection.execute("DELETE FROM attendances WHERE student_id = ? AND date = ?", [andi.id, today]);
    await connection.execute("DELETE FROM face_scan_logs WHERE student_id = ?", [andi.id]);
    console.log(`   Sesi absensi hari ini dibersihkan untuk testing.\
`);

    // 2. Register a face with our custom alternating pattern (biometricMode = success)
    // List.generate(128, (i) => (i % 2 == 0) ? 0.5 : -0.5) -> [0.5, -0.5, 0.5, -0.5, ...]
    const registeredEmbedding = [];
    for (let i = 0; i < 128; i++) {
        registeredEmbedding.push(i % 2 === 0 ? 0.5 : -0.5);
    }
    
    console.log(`2. Mendaftarkan Wajah Andi Pratama (Simulasi Registrasi)...`);
    await studentRepository.updateFaceEmbedding(andi.id, JSON.stringify(registeredEmbedding));
    console.log(`   Wajah Andi Pratama Terdaftar.\
`);

    // 3. Test Case A: Wajah Anda Sendiri (Cocok / biometricMode = match)
    // Sends the exact same pattern: List.generate(128, 
<truncated 3152 bytes>
