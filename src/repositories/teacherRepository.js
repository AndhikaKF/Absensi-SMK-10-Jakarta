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

const teacherRepository = {
    async findByNip(nip) {
        const snapshot = await firestore.collection('teachers')
            .where('nip', '==', nip)
            .limit(1)
            .get();

        if (snapshot.empty) return null;
        return mapDoc(snapshot.docs[0]);
    },

    async findById(id) {
        const doc = await firestore.collection('teachers').doc(id).get();
        return mapDoc(doc);
    },

    async create(data) {
        const id = uuidv4();
        const teacherData = {
            name: data.name,
            nip: data.nip || null,
            class_assigned: data.class_assigned || null,
            role: data.role || 'guru',
            password_hash: data.password_hash,
            created_at: new Date()
        };
        await firestore.collection('teachers').doc(id).set(teacherData);
        return { id, ...teacherData };
    },

    async update(id, data) {
        await firestore.collection('teachers').doc(id).update({
            name: data.name,
            nip: data.nip || null,
            class_assigned: data.class_assigned || null
        });
        return this.findById(id);
    },

    async delete(id) {
        await firestore.collection('teachers').doc(id).delete();
        return true;
    }
};

module.exports = teacherRepository;
