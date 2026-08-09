# 🏫 Sistem Absensi Sekolah - SMKN 10 Jakarta (ANDX)

Aplikasi absensi sekolah modern menggunakan pemindaian wajah (*Face Scan* dengan AI) dan Kode QR (*QR Code*), yang terbagi menjadi aplikasi Mobile untuk Siswa dan Desktop untuk Admin/Guru.

---

## 🏗️ Arsitektur Proyek

Sistem ini terdiri dari tiga komponen utama:
1. **Node.js Backend REST API** (Folder `src/`) — Menggunakan Express, Firebase Firestore, Firebase Cloud Storage, dan database terintegrasi.
2. **Python Face Service** (Folder `python-face-service/`) — Layanan AI untuk ekstraksi vektor wajah (*embedding*) menggunakan OpenCV **YuNet** (Face Detection) dan **SFace** (Face Recognition).
3. **Flutter App** (Folder `andx/`) — Menggunakan framework GetX:
   - **Mobile Target (Android)**: Untuk siswa (Login Siswa, Absen Masuk/Pulang dengan Wajah & GPS, Izin/Sakit, QR Scan).
   - **Desktop Target (Windows)**: Untuk Admin & Guru (Kontrol Keaktifan Absensi, Rekap Harian & Bulanan, History Siswa).

---

## 🚀 Cara Menjalankan Development

### 1. Prasyarat (Prerequisites)
Pastikan komputer Anda sudah terinstal:
- **Node.js** (v18+)
- **Python** (v3.8+)
- **Flutter SDK**
- **Visual Studio Community 2022** (dengan beban kerja *Desktop Development with C++* terinstal untuk target Windows Desktop)

### 2. Jalankan Otomatis via Script (.bat)

- **Untuk Siswa (Android Mobile)**:
  Hubungkan perangkat Android Anda melalui USB (aktifkan USB debugging), lalu jalankan:
  ```bash
  .\start.bat
  ```

- **Untuk Admin / Guru (Windows Desktop)**:
  Jalankan perintah berikut di PowerShell/CMD:
  ```bash
  .\start_desktop.bat
  ```

---

## 🔒 Fitur Keamanan Kehadiran
- **Geofencing GPS**: Mencegah absen di luar radius lingkungan SMKN 10 Jakarta.
- **Validasi Pose Wajah (Anti-Spam)**: Kamera mendeteksi dan memastikan wajah tampak depan penuh (tidak diterima jika tampak samping/belakang).
- **Seleksi Wajah Terdekat**: Otomatis memilih wajah orang terdekat dari layar kamera jika berada di keramaian.
- **Cegah Wajah Ganda**: Wajah yang sudah terdaftar milik satu siswa tidak dapat didaftarkan kembali oleh siswa lain.
