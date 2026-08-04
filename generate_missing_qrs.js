"const mysql = require('mysql2/promise');
const QRCode = require('qrcode');
const fs = require('fs');
const path = require('path');

async function fixAndGenerateQRs() {
    console.log('=== GENERATING MISSING QR CODES ===\
');

    const connection = await mysql.createConnection({
        host: 'localhost',
        user: 'root',
        password: '',
        database: 'absensi_db'
    });

    // 1. Temukan siswa yang qr_code-nya NULL atau kosong
    const [missingStudents] = await connection.execute(
        "SELECT id, name, nis, qr_code FROM students WHERE qr_code IS NULL OR qr_code = ''"
    );

    if (missingStudents.length > 0) {
        console.log(`Menemukan ${missingStudents.length} siswa yang belum memiliki data QR Code. Memperbarui database...`);
        for (const student of missingStudents) {
            const qrValue = `QR-${student.nis}`;
            await connection.execute(
                "UPDATE students SET qr_code = ? WHERE id = ?",
                [qrValue, student.id]
            );
            console.log(`   ✅ DB Update: ${student.name} (${student.nis}) -> ${qrValue}`);
        }
    } else {
        console.log('Semua siswa sudah memiliki data QR Code di database.');
    }

    // 2. Buat folder 'qrcodes' jika belum ada
    const qrDir = path.join(__dirname, 'qrcodes');
    if (!fs.existsSync(qrDir)) {
        fs.mkdirSync(qrDir);
    }

    // 3. Ambil semua data siswa untuk digenerate file PNG-nya
    const [allStudents] = await connection.execute('SELECT name, nis, qr_code FROM students');
    console.log(`\
Memulai pembuatan file PNG QR Code untuk ${allStudents.length} siswa di folder: ${qrDir}...`);

    for (const student of allStudents) {
        const fileName = `${student.nis}_${student.name.replace(/\\s+/g, '_')}.png`;
        const filePath = path.join(qrDir, fileName);

        // Jika file sudah ada, lewati agar tidak membuang waktu, kecuali jika baru digenerate
        if (fs.existsSync(filePath)) {
            con
<truncated 726 bytes>
