@echo off
chcp 65001 >nul
title ANDX - Start Development
color 0A

echo.
echo ==================================================
echo   ANDX - Menjalankan Backend + Python + Flutter (HP via USB)
echo ==================================================
echo.

:: Path ke ADB
set "ADB_PATH=C:\Users\LENOVO\AppData\Local\Android\Sdk\platform-tools\adb.exe"

:: 1. Cek apakah ADB tersedia
echo [1/6] Mengecek ADB...
if not exist "%ADB_PATH%" (
    echo [ERROR] ADB tidak ditemukan di %ADB_PATH%
    echo         Install Android SDK Platform-Tools terlebih dahulu.
    pause
    exit /b 1
)
echo [OK] ADB ditemukan.

:: 2. Cek apakah HP terhubung
echo.
echo [2/6] Mengecek perangkat Android...
"%ADB_PATH%" devices -l 2>nul | findstr /C:"device " >nul
if errorlevel 1 (
    echo.
    echo [WARNING] Tidak ada perangkat Android yang terdeteksi!
    echo.
    echo    Pastikan:
    echo    1. USB Debugging sudah diaktifkan di HP
    echo    2. Kabel USB data terhubung (bukan hanya charger)
    echo    3. HP sudah mengizinkan "Allow USB debugging"
    echo.
    echo    Tekan tombol apapun setelah HP terhubung...
    pause >nul
    "%ADB_PATH%" devices -l 2>nul | findstr /C:"device " >nul
    if errorlevel 1 (
        echo [ERROR] HP masih tidak terdeteksi. Silakan perbaiki koneksi USB.
        pause
        exit /b 1
    )
)
echo [OK] Perangkat Android terdeteksi:
"%ADB_PATH%" devices -l

:: 3. Jalankan adb reverse
echo.
echo [3/6] Menjalankan adb reverse tcp:3000 tcp:3000 ...
"%ADB_PATH%" reverse tcp:3000 tcp:3000
if errorlevel 1 (
    echo [ERROR] Gagal menjalankan adb reverse.
    pause
    exit /b 1
)
echo [OK] adb reverse berhasil! HP sekarang bisa akses localhost:3000

:: Bersihkan port 5000 & 3000 dari proses lama
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5000" ^| findstr "LISTENING"') do taskkill /f /pid %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":3000" ^| findstr "LISTENING"') do taskkill /f /pid %%a >nul 2>&1

:: 4. Jalankan Python Face Service di window terpisah
echo.
echo [4/6] Menjalankan Python Face Service (port 5000)...
start "ANDX Python Face Service" cmd /k "cd /d D:\andx\python-face-service && python app.py"

:: 5. Jalankan backend di window terpisah
echo.
echo [5/6] Menjalankan Node.js Backend (npm run dev)...
start "ANDX Backend" cmd /k "cd /d D:\andx && npm run dev"

:: Tunggu backend siap
echo    Menunggu server siap (5 detik)...
timeout /t 5 /nobreak >nul

:: 6. Jalankan Flutter di perangkat
echo.
echo [6/6] Menjalankan Flutter App di HP...
cd /d D:\andx\andx
flutter run