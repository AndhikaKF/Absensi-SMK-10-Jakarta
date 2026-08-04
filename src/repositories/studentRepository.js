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

const studentRepository = {
    async findByLoginCredentials(name, className, attendanceNumber, nis) {
        const snapshot = await firestore.collection('students')
            .where('name', '==', name)
            .where('class', '==', className)
            .where('attendance_number', '==', parseInt(attendanceNumber, 10))
            .where('nis', '==', nis)
            .limit(1)
            .get();

        if (snapshot.empty) return null;
        return mapDoc(snapshot.docs[0]);
    },

    async findById(id) {
        const doc = await firestore.collection('students').doc(id).get();
        return mapDoc(doc);
    },

    async findByNis(nis) {
        const snapshot = await firestore.collection('students')
            .where('nis', '==', nis)
            .limit(1)
            .get();

        if (snapshot.empty) return null;
        return mapDoc(snapshot.docs[0]);
    },

    async findAll(filters = {}) {
        let query = firestore.collection('students');

        if (filters.class) {
            query = query.where('class', '>=', filters.class)
                         .where('class', '<=', filters.class + '\\uf8ff');
        }

        const snapshot = await query.get();
        const students = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (mapped) students.push(mapped);
        });

        // Client-side sort to match: ORDER BY class ASC, attendance_number ASC
        students.sort((a, b) => {
            const classCompare = (a.class || '').localeCompare(b.class || '');
            if (classCompare !== 0) return classCompare;
            return (a.attendance_number || 0) - (b.attendance_number || 0);
        });

        return students;
    },

    async create(studentData) {
        const id = studentData.id || uuidv4();
        await firestore.collection('students').doc(id).set({
            ...studentData,
            id: id,
            created_at: firestore.FieldValue.serverTimestamp()
        });
        return { id, ...studentData };
    },

    async update(id, updateData) {
        await firestore.collection('students').doc(id).update({
            ...updateData,
            updated_at: firestore.FieldValue.serverTimestamp()
        });
        return this.findById(id);
    },

    async delete(id) {
        await firestore.collection('students').doc(id).delete();
        return true;
    },

    async updateFaceEmbedding(id, faceEmbedding) {
        await firestore.collection('students').doc(id).update({
            face_embedding: faceEmbedding,
            face_registered: true,
            updated_at: firestore.FieldValue.serverTimestamp()
        });
        return { face_registered: true };
    },

    async findOtherRegisteredFaces(excludeId) {
        const snapshot = await firestore.collection('students')
            .where('face_registered', '==', true)
            .get();
        const results = [];
        snapshot.forEach(doc => {
            if (doc.id !== excludeId) {
                const mapped = mapDoc(doc);
                if (mapped) results.push(mapped);
            }
        });
        return results;
    }
};

module.exports = studentRepository;