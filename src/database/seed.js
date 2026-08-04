'use strict';
const fs = require('fs');
const path = require('path');
const db = require('./db');

async function runSqlFile(filePath) {
    const sql = fs.readFileSync(filePath, 'utf8');
    const statements = sql
        .split(/;(?=(?:[^'"]|'[^']*'|"[^"]*")*$)/)
        .map(s => s.trim())
        .filter(s => s.length > 0);

    for (const statement of statements) {
        try {
            await db.pool.execute(statement);
        } catch (err) {
            console.error(`Error executing statement: ${statement.substring(0, 50)}...`);
            console.error(err.message);
        }
    }
}

async function seed() {
    console.log('Running seeds...');
    await runSqlFile(path.join(__dirname, 'seeds', '001_seed.sql'));
    console.log('Seeding finished.');
    process.exit(0);
}

seed().catch(err => {
    console.error(err);
    process.exit(1);
});
