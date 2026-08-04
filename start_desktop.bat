@echo off
chcp 65001 >nul
title ANDX Admin Desktop - Start Development
color 0B

echo.
echo ==================================================
echo   ANDX - Menjalankan Backend + Python + Flutter Desktop (Admin)
echo ==================================================
echo.

:: Bersihkan port 5000 & 3000 dari proses lama
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5000" ^| findstr "LISTENING"') do taskkill /f /pid %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":3000" ^| findstr "LISTENING"') do taskkill /f /pid %%a >nul 2>&1

:: 1. Jalankan Python Face Service di window terpisah
echo [1/3] Menjalankan Python Face Service (port 5000)...
start "ANDX Python Face Service" cmd /k "cd /d D:\andx\python-face-service && python app.py"

:: 2. Jalankan backend di window terpisah
echo.
echo [2/3] Menjalankan Node.js Backend (npm run dev)...
start "ANDX Backend" cmd /k "cd /d D:\andx && npm run dev"

:: Tunggu backend siap
echo    Menunggu server siap (3 detik)...
timeout /t 3 /nobreak >nul

:: 3. Jalankan Flutter Desktop App (Admin)
echo.
echo [3/3] Menjalankan Flutter Desktop App (Admin)...
cd /d D:\andx\andx
flutter run -d windows -t lib/main_desktop.dart
