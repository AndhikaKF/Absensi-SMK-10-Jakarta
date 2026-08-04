const mysql = require('mysql2/promise');

async function clearSessions() {
    try {
        const connection = await mysql.createConnection({
            host: 'localhost',
            user: 'root',
            password: '',
            database: 'absensi_db'
        });

        // Hapus semua data dari table sessions
        const [result] = await connection.execute('DELETE FROM sessions');
        console.log(`
=== CLEAR SESSIONS SUCCESS ===`);
        console.log(`Berhasil menghapus ${result.affectedRows} sesi aktif dari database.`);
        console.log(`Semua pengguna (Siswa & Guru/Admin) telah di-logout di sisi server.
`);
        
        await connection.end();
    } catch (err) {
        console.error('Gagal menghapus sesi:', err.message);
    }
}

clearSessions().catch(console.error);
