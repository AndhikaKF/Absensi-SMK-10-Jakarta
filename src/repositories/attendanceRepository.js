'use strict';
const { firestore } = require('../database/db');
const { v4: uuidv4 } = require('uuid');
const dayjs = require('dayjs');
const utc = require('dayjs/plugin/utc');
const timezone = require('dayjs/plugin/timezone');

dayjs.extend(utc);
dayjs.extend(timezone);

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

const attendanceRepository = {
  async create(data) {
    const id = uuidv4();
    const attendanceData = {
      student_id: data.student_id || null,
      date: data.date || null, // YYYY-MM-DD
      check_in_time: data.check_in_time ? new Date(data.check_in_time) : null,
      method: data.method || null,
      status: data.status || null,
      late_status: data.late_status || null,
      face_match_score: data.face_match_score === undefined ? null : data.face_match_score,
      face_fail_reason: data.face_fail_reason || null,
      latitude: data.latitude === undefined ? null : data.latitude,
      longitude: data.longitude === undefined ? null : data.longitude,
      note: data.note || null,
      created_at: new Date()
    };
    await firestore.collection('attendance').doc(id).set(attendanceData);
    return { id, ...attendanceData };
  },

  async findByStudentAndDate(student_id, date) {
    const snapshot = await firestore.collection('attendance')
      .where('student_id', '==', student_id)
      .where('date', '==', date)
      .limit(1)
      .get();

    if (snapshot.empty) return null;
    return mapDoc(snapshot.docs[0]);
  },

  async findByStudent(student_id) {
    const snapshot = await firestore.collection('attendance')
      .where('student_id', '==', student_id)
      .get();

    const list = [];
    snapshot.forEach(doc => {
      const mapped = mapDoc(doc);
      if (mapped) list.push(mapped);
    });
    // sort by date descending
    list.sort((a, b) => b.date.localeCompare(a.date));
    return list;
  },

  async update(id, updateData) {
    await firestore.collection('attendance').doc(id).update({
      ...updateData,
      updated_at: new Date()
    });
    const doc = await firestore.collection('attendance').doc(id).get();
    return mapDoc(doc);
  },

  async findAll() {
    const snapshot = await firestore.collection('attendance').get();
    const list = [];
    snapshot.forEach(doc => {
      const mapped = mapDoc(doc);
      if (mapped) list.push(mapped);
    });
    list.sort((a, b) => b.date.localeCompare(a.date));
    return list;
  },

  async updateCheckOut(id, updateData) {
    await firestore.collection('attendance').doc(id).update({
      check_out_time: updateData.check_out_time || null,
      method_checkout: updateData.method || null,
      status: updateData.status || 'HADIR PULANG',
      late_status_checkout: updateData.late_status || null,
      note_checkout: updateData.note || null,
      updated_at: new Date()
    });
    const doc = await firestore.collection('attendance').doc(id).get();
    return mapDoc(doc);
  },

  async logFaceScan(data) {
    const id = uuidv4();
    await firestore.collection('face_scan_logs').doc(id).set({
      student_id: data.student_id || null,
      face_detected: data.face_detected || false,
      match_score: data.match_score || null,
      result: data.result || null,
      latitude: data.latitude || null,
      longitude: data.longitude || null,
      ip_address: data.ip_address || null,
      created_at: new Date()
    });
    return { id, ...data };
  },

  async findReportData(dateObj, filters) {
    const tzDate = dateObj ? dayjs(dateObj).tz('Asia/Jakarta') : dayjs().tz('Asia/Jakarta');
    const startOfMonth = tzDate.startOf('month').format('YYYY-MM-DD');
    const endOfMonth = tzDate.endOf('month').format('YYYY-MM-DD');

    let query = firestore.collection('attendance')
        .where('date', '>=', startOfMonth)
        .where('date', '<=', endOfMonth);

    const snapshot = await query.get();
    const list = [];
    snapshot.forEach(doc => {
      const mapped = mapDoc(doc);
      if (mapped) list.push(mapped);
    });

    return list;
  }
};

module.exports = attendanceRepository;