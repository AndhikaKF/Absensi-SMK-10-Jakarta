const { firestore } = require('./src/database/db');

async function listStudentsFS() {
    try {
        const snapshot = await firestore.collection('students').get();
        if (snapshot.empty) {
            console.log('No students found in Firestore.');
            return;
        }
        
        const students = [];
        snapshot.forEach(doc => {
            students.push({ id: doc.id, ...doc.data() });
        });
        
        console.table(students.map(s => ({
            name: s.name,
            nis: s.nis,
            class: s.class,
            attendance_number: s.attendance_number
        })));
    } catch(err) {
        console.error('Error fetching students:', err);
    }
}

listStudentsFS();
