const db = require('./src/database/db');
const { v4: uuidv4 } = require('uuid');

async function addStudents() {
    console.log('=== ADDING TEST STUDENTS ===');

    const students = [
        {
            name: 'Fajar Pratama',
            class: 'XI-IPA-1',
            attendance_number: 4,
            nis: '20240006'
        },
        {
            name: 'Gita Cahyani',
            class: 'XI-IPA-1',
            attendance_number: 5,
            nis: '20240007'
        }
    ];

    for (const student of students) {
        // Cek apakah sudah ada
        const [existing] = await db.pool.execute('SELECT id FROM students WHERE nis = ?', [student.nis]);
        if (existing.length > 0) {
            console.log(`Siswa dengan NIS ${student.nis} (${student.name}) sudah ada di database.`);
            continue;
        }

        const id = uuidv4();
        await db.pool.execute(
            'INSERT INTO students (id, name, class, attendance_number, nis) VALUES (?, ?, ?, ?, ?)',
            [id, student.name, student.class, student.attendance_number, student.nis]
        );
        console.log(`✅ Siswa berhasil ditambahkan: ${student.name} (NIS: ${student.nis})`);
    }

    console.log('Selesai!');
    process.exit(0);
}

addStudents().catch(err => {
    console.error(err);
    process.exit(1);
});
