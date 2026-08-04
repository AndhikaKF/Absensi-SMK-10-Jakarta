'use strict';
require('dotenv').config();
const { firestore: db } = require('./src/database/db');
const { FieldValue } = require('firebase-admin/firestore');

async function resetFaceEmbeddings() {
    console.log('Mereset face_embedding semua siswa agar bisa registrasi ulang dengan model baru...\n');
    
    const snapshot = await db.collection('students').get();
    let resetCount = 0;
    
    for (const doc of snapshot.docs) {
        const data = doc.data();
        if (data.face_embedding) {
            await doc.ref.update({
                face_embedding: FieldValue.delete(),
                face_registered: false
            });
            resetCount++;
            console.log(`[RESET] ${data.name || 'Unknown'} (NIS: ${data.nis})`);
        }
    }
    
    console.log(`\n=== SELESAI ===`);
    console.log(`Total siswa yang direset: ${resetCount}`);
    console.log('\nSemua siswa sekarang perlu melakukan registrasi wajah ulang di aplikasi.');
    
    process.exit(0);
}

resetFaceEmbeddings().catch(e => {
    console.error('Error:', e.message);
    process.exit(1);
});
