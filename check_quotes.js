const db = require('./src/database/db');

async function test() {
  const [rows] = await db.pool.execute("SELECT id, name, nip, role FROM teachers LIMIT 1");
  console.log('NIP:', rows[0].nip);
  console.log('Length:', rows[0].nip.length);
  console.log('Char code 0:', rows[0].nip.charCodeAt(0));
  
  const [students] = await db.pool.execute("SELECT name, nis FROM students LIMIT 1");
  console.log('Student NIS:', students[0].nis);
  console.log('Length:', students[0].nis.length);
  console.log('Char code 0:', students[0].nis.charCodeAt(0));
  
  db.pool.end();
}
test();
