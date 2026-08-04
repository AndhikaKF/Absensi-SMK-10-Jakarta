'use strict';
const fs = require('fs');
const path = require('path');
const db = require('./db');

async function runSqlFile(filePath) {
    const sql = fs.readFileSync(filePath, 'utf8');
    // Split by semicolon but ignore inside quotes/comments (simple version)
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

async function migrate() {
    console.log('Running migrations...');
    await runSqlFile(path.join(__dirname, 'migrations', '001_init.sql'));
    console.log('Migration finished.');
    process.exit(0);
}

migrate().catch(err => {
    console.error(err);
    process.exit(1);
});
