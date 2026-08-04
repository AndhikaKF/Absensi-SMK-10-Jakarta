const mysql = require('mysql2/promise');
const config = require('./src/config/config');

async function test() {
    try {
        const connection = await mysql.createConnection(config.db.connectionString);
        console.log('Database connection successful!');
        await connection.end();
    } catch (e) {
        console.error('Database connection failed:', e.message);
    }
}
test();