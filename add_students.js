"'use strict';
const db = require('./src/database/db');
const { v4: uuidv4 } = require('uuid');

async function addStudents() {
    console.log('=== ADDING STUDENTS TO DATABASE ===');

    const student1 = {
        id: uuidv4(),
        name: 'Reza Mahendra',
        class: 'XI-RPL',
        attendance_number: 6,
        nis: '20240008',
        qr_code: 'QR-20240008-XYZ'
    };

    const student2 = {
        id: uuidv4(),
        name: 'Siska Lestari',
        class: 'XI-RPL',
        attendance_number: 7,
        nis: '20240009',
        qr_code: 'QR-20240009-XYZ'
    };

    try {
        // Insert student 1
        console.log(`Inserting ${student1.name} (${student1.class}, Absen: ${student1.attendance_number})...`);
        await db.pool.execute(
            'INSERT INTO students (id, name, class, attendance_number, nis, qr_code) VALUES (?, ?, ?, ?, ?, ?)',
            [student1.id, student1.name, student1.class, student1.attendance_number, student1.nis, student1.qr_code]
        );
        console.log(`Success: ${student1.name} inserted with ID: ${student1.id}`);

        // Insert student 2
        console.log(`Inserting ${student2.name} (${student2.class}, Absen: ${student2.attendance_number})...`);
        await db.pool.execute(
            'INSERT INTO students (id, name, class, attendance_number, nis, qr_code) VALUES (?, ?, ?, ?, ?, ?)',
            [student2.id, student2.name, student2.class, student2.attendance_number, student2.nis, student2.qr_code]
        );
        console.log(`Success: ${student2.name} inserted with ID: ${student2.id}`);

        console.log('\
🎉 ALL STUDENTS INSERTED SUCCESSFULLY FOR TESTING!');
        
        // Print all current XI-RPL students to verify
        const [rows] = await db.pool.execute("SELECT name, class, attendance_number, nis FROM students WHERE class = 'XI-RPL' ORDER BY attendance_number");
        console.log('\
Current XI-RPL Students in Database:');
        console.table(rows);

    } catch (err) 
<truncated 229 bytes>
