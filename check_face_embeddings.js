'use strict';
require('dotenv').config();
const { getFirestore } = require('firebase-admin/firestore');
// Import db.js which initializes Firebase the correct way
const { firestore: db } = require('./src/database/db');

async function checkFaceEmbeddings() {
    console.log('Mengecek status registrasi wajah siswa...\n');
    
    const snapshot = await db.collection('students').get();
    let registeredCount = 0;
    let notRegisteredCount = 0;
    
    snapshot.forEach(doc => {
        const data = doc.data();
        const hasEmbedding = data.face_embedding && (
            Array.isArray(data.face_embedding) ? data.face_embedding.length > 0 : true
        );
        
        if (hasEmbedding) {
            registeredCount++;
            const embLen = Array.isArray(data.face_embedding) ? data.face_embedding.length : 'non-array';
            console.log(`[✓ REGISTERED] ${data.name || 'Unknown'} (NIS: ${data.nis}) — embedding length: ${embLen}`);
        } else {
            notRegisteredCount++;
            console.log(`[✗ NOT REGISTERED] ${data.name || 'Unknown'} (NIS: ${data.nis})`);
        }
    });
    
    console.log(`\n=== SUMMARY ===`);
    console.log(`Sudah registrasi wajah: ${registeredCount}`);
    console.log(`Belum registrasi wajah: ${notRegisteredCount}`);
    console.log(`Total: ${snapshot.size}`);
    
    if (registeredCount > 0) {
        console.log('\n⚠️  Ada siswa yang sudah punya embedding LAMA (face-api.js).');
        console.log('   Siswa tersebut perlu RE-REGISTRASI wajah dengan sistem baru (Python SFace).');
        console.log('   Jalankan script reset jika diperlukan: node reset_face_embeddings.js');
    }
    
    process.exit(0);
}

checkFaceEmbeddings().catch(e => {
    console.error('Error:', e.message);
    process.exit(1);
});
