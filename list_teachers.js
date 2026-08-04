'use strict';
const db = require('./src/database/db');

async function listTeachers() {
    try {
        const [rows] = await db.pool.execute("SELECT id, name, nip, role, password_hash FROM teachers");
        console.log('Current Teachers in Database:');
        console.table(rows);
    } catch (err) {
        console.error(err);
    } finally {
        await db.pool.end();
        process.exit(0);
    }
}

listTeachers().catch(err => {
    console.error(err);
    process.exit(1);
});
