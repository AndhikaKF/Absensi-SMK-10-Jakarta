-- ==========================================
-- SISTEM ABSENSI SEKOLAH - DATABASE SCHEMA (MYSQL)
-- ==========================================

-- 1. STUDENTS
CREATE TABLE IF NOT EXISTS students (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    class VARCHAR(20) NOT NULL,
    attendance_number INT NOT NULL,
    nis VARCHAR(20) NOT NULL UNIQUE,
    role VARCHAR(10) NOT NULL DEFAULT 'siswa',
    face_embedding TEXT, -- Simpan JSON array of floats
    qr_code VARCHAR(100) UNIQUE,
    face_registered BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (
        name,
        class,
        attendance_number
    )
);

-- 2. TEACHERS
CREATE TABLE IF NOT EXISTS teachers (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    nip VARCHAR(30) UNIQUE,
    class_assigned VARCHAR(20),
    role VARCHAR(10) NOT NULL DEFAULT 'guru',
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. ATTENDANCE
CREATE TABLE IF NOT EXISTS attendance (
    id VARCHAR(36) PRIMARY KEY,
    student_id VARCHAR(36),
    date DATE NOT NULL,
    check_in_time DATETIME,
    method ENUM(
        'face',
        'qr',
        'manual',
        'alfa'
    ),
    status ENUM(
        'hadir',
        'izin',
        'sakit',
        'alfa'
    ) NOT NULL,
    late_status ENUM('ontime', 'terlambat'),
    face_match_score FLOAT,
    face_fail_reason ENUM(
        'no_face_detected',
        'face_mismatch'
    ),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (student_id, date),
    FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
);

-- 4. FACE SCAN LOGS
CREATE TABLE IF NOT EXISTS face_scan_logs (
    id VARCHAR(36) PRIMARY KEY,
    student_id VARCHAR(36),
    attempted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    face_detected BOOLEAN NOT NULL,
    match_score FLOAT,
    result ENUM(
        'success',
        'mismatch',
        'no_face'
    ) NOT NULL,
    fallback_used BOOLEAN DEFAULT FALSE,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    ip_address VARCHAR(45),
    FOREIGN KEY (student_id) REFERENCES students (id)
);

-- 5. LEAVE REQUESTS
CREATE TABLE IF NOT EXISTS leave_requests (
    id VARCHAR(36) PRIMARY KEY,
    student_id VARCHAR(36),
    date DATE NOT NULL,
    type ENUM('izin', 'sakit') NOT NULL,
    reason TEXT NOT NULL,
    proof_url TEXT,
    status ENUM(
        'pending',
        'approved',
        'rejected'
    ) NOT NULL DEFAULT 'pending',
    reviewed_by VARCHAR(36),
    reviewed_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES teachers (id)
);

-- 6. SESSIONS
CREATE TABLE IF NOT EXISTS sessions (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    user_type ENUM('siswa', 'guru', 'admin') NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    expired_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexing
CREATE INDEX idx_attendance_date ON attendance (date);

CREATE INDEX idx_leave_status ON leave_requests (status);