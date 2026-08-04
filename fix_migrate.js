const fs = require('fs');

let c = fs.readFileSync('d:/andx/migrate_to_firebase.js', 'utf8').trim();
if (c.startsWith('"') && c.endsWith('"')) {
    c = c.slice(1, -1);
    c = c.replace(/\\r\\n/g, '\n').replace(/\\n/g, '\n').replace(/\\"/g, '"');
    fs.writeFileSync('d:/andx/migrate_to_firebase.js', c);
    console.log('Fixed migrate_to_firebase.js');
}
