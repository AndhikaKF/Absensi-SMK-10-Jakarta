const db = require('./src/database/db');

async function test() {
  const [rows] = await db.pool.execute("SELECT id, name, nip, role, password_hash FROM teachers");
  for (const row of rows) {
    console.log(JSON.stringify(row));
  }
  db.pool.end();
}
test();
