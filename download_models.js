const fs = require('fs');
const path = require('path');

const srcDir = path.join(__dirname, 'node_modules', '@vladmandic', 'face-api', 'model');
const destDir = path.join(__dirname, 'src', 'models', 'face-api');

console.log('==================================================');
const targetFiles = [
  'ssd_mobilenetv1_model-weights_manifest.json',
  'ssd_mobilenetv1_model.bin',
  'face_landmark_68_model-weights_manifest.json',
  'face_landmark_68_model.bin',
  'face_recognition_model-weights_manifest.json',
  'face_recognition_model.bin'
];

async function run() {
  console.log('🔄 MENYIAPKAN MODEL FACE-API SECARA OFFLINE...');
  console.log(`Sumber: ${srcDir}`);
  console.log(`Tujuan: ${destDir}`);
  console.log('==================================================
');

  if (!fs.existsSync(srcDir)) {
    console.error('❌ Error: Folder node_modules/@vladmandic/face-api/model tidak ditemukan!');
    console.error('   Silakan jalankan "npm install" terlebih dahulu.');
    process.exit(1);
  }

  if (!fs.existsSync(destDir)) {
    fs.mkdirSync(destDir, { recursive: true });
  }

  try {
    for (const file of targetFiles) {
      const srcFile = path.join(srcDir, file);
      const destFile = path.join(destDir, file);

      if (fs.existsSync(srcFile)) {
        fs.copyFileSync(srcFile, destFile);
        const size = fs.statSync(destFile).size;
        console.log(`✅ Berhasil menyalin ${file} (${(size / 1024 / 1024).toFixed(2)} MB)`);
      } else {
        console.warn(`⚠️ Warning: File ${file} tidak ditemukan di folder sumber.`);
      }
    }
    console.log('
🎉 Selesai! Semua model AI wajah siap digunakan offline.');
  } catch (err) {
    console.error(`❌ Gagal menyalin model: ${err.message}`);
  }
}

run();
