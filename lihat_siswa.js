const db = require('./src/database/db');

async function lihatSiswa() {
    try {
        console.log('Mengambil data siswa dari database...
');
        const result = await db.query('SELECT * FROM students');
        const rows = result.rows;
        
        if (rows.length === 0) {
            console.log('Tidak ada data siswa ditemukan.');
        } else {
            console.table(rows.map(s => ({
                id: s.id,
                nis: s.nis,
                name: s.name,
                class: s.class,
                attendance_number: s.attendance_number,
                face_registered: s.face_registered ? 'Yes' : 'No'
            })));
        }
    } catch (err) {
        console.error('Error:', err.message);
    } finally {
        process.exit(0);
    }
}

lihatSiswa();
