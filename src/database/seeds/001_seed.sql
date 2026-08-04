-- SEED DATA (MYSQL)

-- Admin (password: admin123)
INSERT INTO
    teachers (
        id,
        name,
        nip,
        role,
        password_hash
    )
VALUES (
        '74889c25-f71f-49b8-8c1c-c9c0f9941a54',
        'Super Admin',
        '123456789',
        'admin',
        '$2b$10$zpSAKFY5jDRtqeXMNRomgOnAREvf3qYJB398xG5sobMt0zgMI7jTC'
    );

-- Guru (password: guru123)
INSERT INTO
    teachers (
        id,
        name,
        nip,
        class_assigned,
        role,
        password_hash
    )
VALUES (
        'd55239a5-78e8-4678-8d48-8df0399d8212',
        'Budi Santoso, S.Pd',
        '19850101',
        'XI-IPA-1',
        'guru',
        '$2b$10$mdznHSZk.TNJ50dS/QilY.5M2DjZA2NXGhRldx7ygLiIw/JkfwYXO'
    ),
    (
        'e66340b6-89f9-5789-9e59-9eg1400e9323',
        'Siti Aminah, M.Pd',
        '19870512',
        'XI-IPA-2',
        'guru',
        '$2b$10$mdznHSZk.TNJ50dS/QilY.5M2DjZA2NXGhRldx7ygLiIw/JkfwYXO'
    );

-- Siswa
INSERT INTO
    students (
        id,
        name,
        class,
        attendance_number,
        nis,
        qr_code
    )
VALUES (
        'a11017a1-12b2-34c3-45d4-56e567f67890',
        'Andi Pratama',
        'XI-IPA-1',
        1,
        '20240001',
        'QR-20240001-XYZ'
    ),
    (
        'b22028b2-23c3-45d4-56e5-67f678g78901',
        'Beni Wijaya',
        'XI-IPA-1',
        2,
        '20240002',
        'QR-20240002-XYZ'
    ),
    (
        'c33039c3-34d4-56e5-67f6-78g789h89012',
        'Citra Lestari',
        'XI-IPA-1',
        3,
        '20240003',
        'QR-20240003-XYZ'
    ),
    (
        'd44040d4-45e5-67f6-78g7-89h890i90123',
        'Dedi Kurniawan',
        'XI-IPA-2',
        1,
        '20240004',
        'QR-20240004-XYZ'
    ),
    (
        'e55051e5-56f6-78g7-89h8-90i901j01234',
        'Eka Putri',
        'XI-IPA-2',
        2,
        '20240005',
        'QR-20240005-XYZ'
    );