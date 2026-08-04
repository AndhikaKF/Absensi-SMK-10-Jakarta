'use strict';
const { firestore } = require('../database/db');
const { v4: uuidv4 } = require('uuid');

function mapDoc(doc) {
    if (!doc.exists) return null;
    const data = doc.data();
    for (const key in data) {
        if (data[key] && typeof data[key].toDate === 'function') {
            data[key] = data[key].toDate();
        }
    }
    return { id: doc.id, ...data };
}

const sessionRepository = {
    async create(userId, userType, token, expiredAt) {
        const id = uuidv4();
        const sessionData = {
            user_id: userId,
            user_type: userType,
            token,
            expired_at: expiredAt instanceof Date ? expiredAt : new Date(expiredAt),
            created_at: new Date()
        };
        await firestore.collection('sessions').doc(id).set(sessionData);
        return { id, ...sessionData };
    },

    async findByToken(token) {
        const snapshot = await firestore.collection('sessions')
            .where('token', '==', token)
            .limit(1)
            .get();

        if (snapshot.empty) return null;
        return mapDoc(snapshot.docs[0]);
    },

    async deleteByToken(token) {
        const snapshot = await firestore.collection('sessions')
            .where('token', '==', token)
            .get();

        const batch = firestore.batch();
        snapshot.forEach(doc => {
            batch.delete(doc.ref);
        });
        await batch.commit();
        return true;
    },

    async deleteByUserId(userId) {
        const snapshot = await firestore.collection('sessions')
            .where('user_id', '==', userId)
            .get();

        const batch = firestore.batch();
        snapshot.forEach(doc => {
            batch.delete(doc.ref);
        });
        await batch.commit();
        return true;
    }
};

module.exports = sessionRepository;
