'use strict';
require('dotenv').config();
const path = require('path');
const fs = require('fs');
const credPath = path.resolve(process.env.FIREBASE_CREDENTIALS_PATH || './firebase-service-account.json');
console.log('credPath:', credPath);
console.log('exists:', fs.existsSync(credPath));
if (fs.existsSync(credPath)) {
    process.env.GOOGLE_APPLICATION_CREDENTIALS = credPath;
}
console.log('GOOGLE_APPLICATION_CREDENTIALS:', process.env.GOOGLE_APPLICATION_CREDENTIALS);

// Now require db.js like app.js would
const { firestore } = require('./src/database/db');
console.log('Firestore instance obtained');
console.log('GOOGLE_APPLICATION_CREDENTIALS after db load:', process.env.GOOGLE_APPLICATION_CREDENTIALS);

// Try a query
firestore.collection('students').limit(1).get()
    .then(s => { console.log('SUCCESS:', s.size); process.exit(0) })
    .catch(e => { console.log('ERROR:', e.code, e.message.substring(0, 300)); process.exit(1) });
