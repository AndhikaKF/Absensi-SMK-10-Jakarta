"const db = require('./src/database/db');
const bcrypt = require('bcryptjs');

async function cleanDatabase() {
    try {
        console.log('=== CLEANING DB QUOTE CHARACTERS & UPDATING PASSWORDS ===');

        // 1. Clean quotes in teachers table
        console.log('Cleaning quotes in teachers...');
        await db.pool.execute(`
            UPDATE teachers SET 
                id = TRIM(BOTH "'" FROM id),
                name = TRIM(BOTH "'" FROM name),
                nip = TRIM(BOTH "'" FROM nip),
                role = TRIM(BOTH "'" FROM role),
                password_hash = TRIM(BOTH "'" FROM password_hash)
        `);

        // 2. Clean quotes in students table
        console.log('Cleaning quotes in students...');
        await db.pool.execute(`
            UPDATE students SET 
                id = TRIM(BOTH "'" FROM id),
                name = TRIM(BOTH "'" FROM name),
                class = TRIM(BOTH "'" FROM class),
                nis = TRIM(BOTH "'" FROM nis),
                role = TRIM(BOTH "'" FROM role),
                qr_code = TRIM(BOTH "'" FROM qr_code)
        `);

        // 3. Update/Re-hash teacher passwords to remove any hash mismatch
        console.log('Re-hashing teacher and admin passwords...');
        const adminHash = await bcrypt.hash('admin123', 10);
        const guruHash = await bcrypt.hash('guru123', 10);

        // Update Super Admin
        const [adminRes] = await db.pool.execute(
            `UPDATE teachers SET password_hash = ? WHERE nip = ?`,
            [adminHash, '123456789']
        );
        console.log(`Admin update result: ${adminRes.affectedRows} row(s) updated.`);

        // Update Guru Budi
        const [guru1Res] = await db.pool.execute(
            `UPDATE teachers SET password_hash = ? WHERE nip = ?`,
            [guruHash, '19850101']
        );
        console.log(`Guru Budi update result: ${guru1Res.affectedRows} row(s) updated.`);

        // Update Guru Siti
        co
<truncated 504 bytes>
