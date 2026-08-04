'use strict';
const { initializeApp, cert, getApps } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const fs = require('fs');
const path = require('path');
const config = require('../config/config');

// Only initialize if not already initialized
if (!getApps().length) {
    const credPath = path.resolve(config.firebase.credentialsPath);
    if (fs.existsSync(credPath)) {
        process.env.GOOGLE_APPLICATION_CREDENTIALS = credPath;
        const serviceAccount = require(credPath);
        initializeApp({
            credential: cert(serviceAccount)
        });
        console.log('Firebase Admin initialized with service account.');
    } else {
        console.log('Firebase credentials file not found, initializing with project ID...');
        initializeApp({
            projectId: 'andx-68e53'
        });
    }
}

const firestore = getFirestore();
// Make FieldValue available on firestore object for convenience
firestore.FieldValue = FieldValue;

module.exports = {
    firestore,
    FieldValue,
};
