'use strict';
const attendanceRepository = require('../repositories/attendanceRepository');
const dayjs = require('dayjs');

const reportService = {
    async getDailySummary(className, date) {
        const studentRepository = require('../repositories/studentRepository');
        const targetDate = date || dayjs().format('YYYY-MM-DD');
        const records = await attendanceRepository.findAll({ class: className, date: targetDate });
        const allStudents = await studentRepository.findAll({ class: className });

        const studentsWithStatus = allStudents.map(student => {
            const record = records.find(r => r.student_id === student.id);
            return {
                id: student.id,
                name: student.name,
                class: student.class,
                attendance_number: student.attendance_number,
                nis: student.nis,
                status: record ? record.status : 'alfa',
                late_status: record ? record.late_status : null,
                check_in_time: record ? record.check_in_time : null,
                check_out_time: record ? record.check_out_time : null,
                method: record ? record.method : null
            };
        });

        // Sort by class and attendance number
        studentsWithStatus.sort((a, b) => {
            const cc = (a.class || '').localeCompare(b.class || '');
            if (cc !== 0) return cc;
            return (a.attendance_number || 0) - (b.attendance_number || 0);
        });

        const summary = {
            date: targetDate,
            class: className,
            stats: {
                hadir: studentsWithStatus.filter(r => r.status === 'hadir' || r.status === 'HADIR PULANG').length,
                izin: studentsWithStatus.filter(r => r.status === 'izin').length,
                sakit: studentsWithStatus.filter(r => r.status === 'sakit').length,
                alfa: studentsWithStatus.filter(r => r.status === 'alfa').length,
            },
            students: studentsWithStatus
        };

        return summary;
    },

    async getClassSummary(classPrefix) {
        return await attendanceRepository.getClassSummary(classPrefix);
    },

    async getMonthlyReport(studentId, month, year) {
        const history = await attendanceRepository.findByStudent(studentId);
        // Filter by month/year logic can be added here
        return history;
    },

    async getBehaviorAnalysis(className) {
        const records = await attendanceRepository.findAll({ class: className });

        // Logic to find students who frequently use QR or are often Alfa
        const analysis = {};
        records.forEach(r => {
            if (!analysis[r.student_id]) {
                analysis[r.student_id] = { name: r.student_name, qr_count: 0, alfa_count: 0 };
            }
            if (r.method === 'qr') analysis[r.student_id].qr_count++;
            if (r.status === 'alfa') analysis[r.student_id].alfa_count++;
        });

        return Object.values(analysis).filter(a => a.qr_count > 3 || a.alfa_count > 2);
    },

    async getStudentRecap(studentId, fromDate, toDate) {
        const history = await attendanceRepository.findByStudent(studentId);

        // Filter records within date range
        const filtered = history.filter(r => {
            if (!r.date) return false;
            return r.date >= fromDate && r.date <= toDate;
        });

        // Sort by date DESC (newest first)
        filtered.sort((a, b) => (b.date || '').localeCompare(a.date || ''));

        return filtered;
    },

    async getClassMonthlyRecap(classPrefix, year, month) {
        const dayjs = require('dayjs');
        // Build date range for the requested month
        const monthStr = String(month).padStart(2, '0');
        const fromDate = `${year}-${monthStr}-01`;
        const lastDay  = dayjs(`${year}-${monthStr}-01`).daysInMonth();
        const toDate   = `${year}-${monthStr}-${String(lastDay).padStart(2, '0')}`;

        // Fetch all attendance records for this class in the month
        const records = await attendanceRepository.findAll({ class: classPrefix });
        const filtered = records.filter(r => r.date >= fromDate && r.date <= toDate);

        // Group by student
        const studentMap = {};
        for (const r of filtered) {
            const sid = r.student_id;
            if (!studentMap[sid]) {
                studentMap[sid] = {
                    student_id: sid,
                    name: r.student_name || '-',
                    class: r.student_class || '-',
                    attendance_number: r.attendance_number,
                    total_hadir: 0,
                    total_alfa: 0,
                    total_izin: 0,
                    total_sakit: 0,
                    total_terlambat: 0,
                };
            }
            const st = r.status || 'alfa';
            if (st === 'hadir') studentMap[sid].total_hadir++;
            else if (st === 'alfa') studentMap[sid].total_alfa++;
            else if (st === 'izin') studentMap[sid].total_izin++;
            else if (st === 'sakit') studentMap[sid].total_sakit++;
            if (r.late_status === 'terlambat') studentMap[sid].total_terlambat++;
        }

        const result = Object.values(studentMap);
        result.sort((a, b) => {
            const cc = (a.class || '').localeCompare(b.class || '');
            if (cc !== 0) return cc;
            return (a.attendance_number || 0) - (b.attendance_number || 0);
        });
        return result;
    }
};

module.exports = reportService;
