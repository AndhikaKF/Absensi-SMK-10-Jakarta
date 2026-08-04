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

const leaveRequestRepository = {
    async create(data) {
        const id = uuidv4();
        const leaveData = {
            student_id: data.student_id,
            start_date: data.start_date, // format YYYY-MM-DD
            end_date: data.end_date, // format YYYY-MM-DD
            type: data.type,
            reason: data.reason,
            proof_url: data.proof_url || null,
            status: 'pending',
            created_at: new Date()
        };
        await firestore.collection('leave_requests').doc(id).set(leaveData);
        return { id, ...leaveData };
    },

    async findById(id) {
        const doc = await firestore.collection('leave_requests').doc(id).get();
        return mapDoc(doc);
    },

    async findByStudent(student_id) {
        const snapshot = await firestore.collection('leave_requests')
            .where('student_id', '==', student_id)
            .get();

        const requests = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (mapped) requests.push(mapped);
        });

        // Sort by start_date DESC
        requests.sort((a, b) => (b.start_date || '').localeCompare(a.start_date || ''));
        return requests;
    },

    /**
     * Cari pengajuan yang bentrok (overlap) dengan rentang tanggal baru.
     * Hanya cek status 'pending' dan 'approved' (bukan 'rejected').
     * Overlap terjadi jika: existingStart <= newEnd && existingEnd >= newStart
     */
    async findConflictingRequests(studentId, startDate, endDate) {
        const snapshot = await firestore.collection('leave_requests')
            .where('student_id', '==', studentId)
            .get();

        const conflicts = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (!mapped) return;
            // Lewati yang sudah ditolak
            if (mapped.status === 'rejected') return;
            // Cek overlap: existing.start <= newEnd && existing.end >= newStart
            if (mapped.start_date <= endDate && mapped.end_date >= startDate) {
                conflicts.push(mapped);
            }
        });
        return conflicts;
    },

    /**
     * Cari pengajuan dengan status 'pending' yang masih menunggu persetujuan.
     */
    async findActivePendingByStudent(studentId) {
        const snapshot = await firestore.collection('leave_requests')
            .where('student_id', '==', studentId)
            .where('status', '==', 'pending')
            .get();

        const requests = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (mapped) requests.push(mapped);
        });
        return requests;
    },

    async findPendingByClass(className = null) {
        // 1. Get all pending leave requests
        const snapshot = await firestore.collection('leave_requests')
            .where('status', '==', 'pending')
            .get();

        const requests = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (mapped) requests.push(mapped);
        });

        // 2. Fetch student details for each request and filter by class if provided
        const enriched = [];
        for (const req of requests) {
            const studentDoc = await firestore.collection('students').doc(req.student_id).get();
            const studentData = mapDoc(studentDoc);
            
            if (studentData) {
                if (className && studentData.class !== className) {
                    continue; // Skip if it doesn't match the requested class
                }
                
                enriched.push({
                    ...req,
                    student: {
                        name: studentData.name,
                        nis: studentData.nis,
                        class: studentData.class
                    }
                });
            }
        }

        // Sort by created_at ascending (oldest pending first)
        enriched.sort((a, b) => {
            const dateA = a.created_at ? a.created_at.getTime() : 0;
            const dateB = b.created_at ? b.created_at.getTime() : 0;
            return dateA - dateB;
        });

        return enriched;
    },

    async update(id, updateData) {
        await firestore.collection('leave_requests').doc(id).update({
            ...updateData,
            updated_at: new Date()
        });
        const doc = await firestore.collection('leave_requests').doc(id).get();
        return mapDoc(doc);
    },

    async updateStatus(id, status, reviewedBy) {
        await firestore.collection('leave_requests').doc(id).update({
            status,
            reviewed_by: reviewedBy,
            reviewed_at: new Date(),
            updated_at: new Date()
        });
        const doc = await firestore.collection('leave_requests').doc(id).get();
        return mapDoc(doc);
    },

    async findTodayByClass(classPrefix) {
        // Get today's date as YYYY-MM-DD in local timezone
        const now = new Date();
        const todayStr = now.toLocaleDateString('sv-SE', { timeZone: 'Asia/Jakarta' }); // 'sv-SE' gives YYYY-MM-DD

        // Fetch all leave requests and filter in-memory for those covering today
        const snapshot = await firestore.collection('leave_requests').get();

        const requests = [];
        snapshot.forEach(doc => {
            const mapped = mapDoc(doc);
            if (mapped && mapped.start_date <= todayStr && mapped.end_date >= todayStr) {
                requests.push(mapped);
            }
        });

        // Enrich with student info and filter by class prefix
        const enriched = [];
        for (const req of requests) {
            const studentDoc = await firestore.collection('students').doc(req.student_id).get();
            const studentData = mapDoc(studentDoc);
            if (studentData && studentData.class && studentData.class.startsWith(classPrefix)) {
                enriched.push({
                    ...req,
                    student_name: studentData.name,
                    student_nis: studentData.nis,
                    student_class: studentData.class,
                });
            }
        }

        // Sort by student name
        enriched.sort((a, b) => (a.student_name || '').localeCompare(b.student_name || ''));
        return enriched;
    }
};

module.exports = leaveRequestRepository;