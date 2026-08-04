'use strict';
const db = require('./src/database/db');

async function listStudents() {
    try {
        const [rows] = await db.pool.execute("SELECT id, name, class, attendance_number, nis FROM students ORDER BY class, attendance_number");
        console.log('Current Students in Database:');
        console.table(rows);
    } catch (err) {
        console.error(err);
    } finally {
        await db.pool.end();
        process.exit(0);
    }
}

listStudents().catch(err => {
    console.error(err);
    process.exit(1);
});
