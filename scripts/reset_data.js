'use strict';
/**
 * Script Reset Data Absensi & Wajah Siswa
 *
 * Fungsi:
 * 1. Reset semua data wajah siswa (face_embedding = null, face_registered = false)
 * 2. Hapus semua dokumen di koleksi 'attendance'
 * 3. Hapus semua dokumen di koleksi 'face_scan_logs'
 *
 * Jalankan dengan: node scripts/reset_data.js
 */

const { initializeApp, cert, getApps } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const fs = require('fs');
const path = require('path');

// ── Initialize Firebase ──────────────────────────────────────────────────────
// Cari service account key di berbagai kemungkinan lokasi
const possiblePaths = [
    path.resolve(__dirname, '..', 'andx-68e53-firebase-adminsdk-fbsvc-c94401d4b4.json'),
    path.resolve(__dirname, '..', 'firebase-service-account.json'),
    path.resolve(__dirname, '..', 'src', 'config', 'serviceAccountKey.json'),
    path.resolve(__dirname, '..', 'serviceAccountKey.json'),
];

let resolvedCredPath = null;
for (const p of possiblePaths) {
    if (fs.existsSync(p)) { resolvedCredPath = p; break; }
}

if (!getApps().length) {
    if (resolvedCredPath) {
        const serviceAccount = require(resolvedCredPath);
        initializeApp({ credential: cert(serviceAccount) });
        console.log('Firebase initialized with service account:', resolvedCredPath);
    } else {
        initializeApp({ projectId: 'andx-68e53' });
        console.log('Firebase initialized with project ID (no credentials file found)');
    }
}

const firestore = getFirestore();

// ── Helper: delete all docs in a collection in batches ──────────────────────
async function deleteCollection(collectionName) {
    const BATCH_SIZE = 400;
    let deleted = 0;
    while (true) {
        const snapshot = await firestore.collection(collectionName).limit(BATCH_SIZE).get();
        if (snapshot.empty) break;
        const batch = firestore.batch();
        snapshot.docs.forEach(doc => batch.delete(doc.ref));
        await batch.commit();
        deleted += snapshot.size;
        console.log(`  [${collectionName}] Deleted ${deleted} document(s)...`);
    }
    console.log(`  Done [${collectionName}]: total deleted = ${deleted}`);
    return deleted;
}

// ── Helper: reset face data for all students ─────────────────────────────────
async function resetStudentFaceData() {
    const BATCH_SIZE = 400;
    let updated = 0;

    const allSnapshot = await firestore.collection('students').get();
    if (allSnapshot.empty) {
        console.log('  No student documents found.');
        return 0;
    }

    const toReset = allSnapshot.docs.filter(doc => {
        const d = doc.data();
        return d.face_embedding !== undefined || d.face_registered === true;
    });

    if (toReset.length === 0) {
        console.log('  No students with face data found - nothing to reset.');
        return 0;
    }

    for (let i = 0; i < toReset.length; i += BATCH_SIZE) {
        const chunk = toReset.slice(i, i + BATCH_SIZE);
        const batch = firestore.batch();
        chunk.forEach(doc => {
            batch.update(doc.ref, {
                face_embedding: null,
                face_registered: false,
                updated_at: new Date()
            });
        });
        await batch.commit();
        updated += chunk.length;
        console.log(`  [students] Reset ${updated}/${toReset.length} student(s)...`);
    }

    console.log(`  Done [students]: total face reset = ${updated}`);
    return updated;
}

// ── Main ──────────────────────────────────────────────────────────────────────
async function main() {
    console.log('');
    console.log('=======================================================');
    console.log('       RESET DATA ABSENSI & WAJAH SISWA');
    console.log('=======================================================');
    console.log('Operasi ini akan:');
    console.log('  1. Reset semua data wajah siswa (face_embedding = null)');
    console.log('  2. Hapus semua record di koleksi "attendance"');
    console.log('  3. Hapus semua record di koleksi "face_scan_logs"');
    console.log('');
    console.log('Memulai dalam 3 detik...');
    await new Promise(r => setTimeout(r, 3000));

    try {
        console.log('');
        console.log('Step 1: Reset data wajah siswa...');
        const studentsReset = await resetStudentFaceData();

        console.log('');
        console.log('Step 2: Menghapus semua data absensi...');
        const attendanceDeleted = await deleteCollection('attendance');

        console.log('');
        console.log('Step 3: Menghapus semua log scan wajah...');
        const logsDeleted = await deleteCollection('face_scan_logs');

        console.log('');
        console.log('=======================================================');
        console.log('                  RESET SELESAI!');
        console.log('=======================================================');
        console.log(`  Data wajah direset  : ${studentsReset} siswa`);
        console.log(`  Absensi dihapus     : ${attendanceDeleted} record`);
        console.log(`  Log wajah dihapus   : ${logsDeleted} record`);
        console.log('=======================================================');
        console.log('');
        console.log('Semua siswa sekarang bersih. Siap untuk pemakaian baru!');
        console.log('');
    } catch (err) {
        console.error('ERROR:', err.message);
        console.error(err);
        process.exit(1);
    }
    process.exit(0);
}

main();
