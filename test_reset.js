"const mysql = require('mysql2/promise');
const authService = require('./src/services/authService');
const studentRepository = require('./src/repositories/studentRepository');

async function testReset() {
    console.log('=== INTEGRATION TEST: LOGOUT FACE RESET ===');
    
    const connection = await mysql.createConnection({
        host: 'localhost',
        user: 'root',
        password: '',
        database: 'absensi_db'
    });

    // 1. Dapatkan info Andi Pratama
    let [rows] = await connection.execute("SELECT id, name, face_registered FROM students WHERE name = 'Andi Pratama'");
    const andi = rows[0];
    if (!andi) {
        console.error('Andi Pratama tidak ditemukan.');
        await connection.end();
        return;
    }

    console.log(`\
1. State Awal Andi Pratama:`);
    console.log(`   Nama: ${andi.name}`);
    console.log(`   Wajah Terdaftar: ${andi.face_registered ? '✅ YA' : '❌ TIDAK'}`);

    // Jika belum terdaftar, kita daftarkan dulu dummy datanya untuk pengujian
    if (!andi.face_registered) {
        console.log('   (Mendaftarkan wajah Andi Pratama terlebih dahulu untuk test)');
        await studentRepository.updateFaceEmbedding(andi.id, JSON.stringify(Array(128).fill(0.5)));
        const [reCheck] = await connection.execute("SELECT face_registered FROM students WHERE id = ?", [andi.id]);
        console.log(`   State Wajah Baru: ${reCheck[0].face_registered ? '✅ YA' : '❌ TIDAK'}`);
    }

    // 2. Buat Dummy Session Token untuk Andi agar bisa mensimulasikan logout
    console.log('\
2. Membuat Sesi Login Palsu untuk Andi Pratama...');
    const token = authService.generateToken(andi.id, 'siswa');
    const expiredAt = new Date();
    expiredAt.setFullYear(expiredAt.getFullYear() + 1);
    
    const sessionRepo = require('./src/repositories/sessionRepository');
    await sessionRepo.create(andi.id, 'siswa', token, expiredAt);
    console.log('   Sesi berhasil dibuat.');

    // 3. Panggil authService.logout(token)
  
<truncated 1010 bytes>
