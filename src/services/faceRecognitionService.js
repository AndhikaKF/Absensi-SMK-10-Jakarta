'use strict';
// ============================================================
// faceRecognitionService.js
// Mengirimkan file gambar ke Python FastAPI microservice (port 5000)
// untuk mendeteksi wajah & mengekstrak embedding 128-dimensi.
// ============================================================

const fs = require('fs');

/**
 * Ekstrak face embedding 128-dimensi dari file gambar dengan memanggil Python Face Service.
 * @param {string} filePath — path absolut ke file gambar
 * @returns {Promise<number[]|null>} array 128 float atau null
 */
async function getEmbeddingFromFile(filePath) {
    try {
        if (!fs.existsSync(filePath)) {
            console.error(`[FaceService] File not found at path: ${filePath}`);
            return null;
        }

        const fileBuffer = fs.readFileSync(filePath);
        // Gunakan global Blob & FormData bawaan Node.js (v18+)
        const fileBlob = new Blob([fileBuffer]);
        
        const formData = new FormData();
        formData.append('file', fileBlob, 'image.jpg');

        console.log(`[FaceService] Requesting embedding from Python face service...`);
        const response = await fetch('http://localhost:5000/extract-embedding', {
            method: 'POST',
            body: formData
        });

        if (!response.ok) {
            const errText = await response.text();
            console.error(`[FaceService] Python service returned HTTP ${response.status}: ${errText}`);
            return null;
        }

        const resData = await response.json();
        if (resData.success && resData.embedding) {
            console.log(`[FaceService] Embedding extracted successfully. Length: ${resData.embedding.length}`);
            return resData.embedding;
        }

        console.warn(`[FaceService] Python service failed: ${resData.message}`);
        return null;
    } catch (err) {
        console.error('[FaceService] Error connecting to Python face service:', err.message);
        return null;
    }
}

module.exports = {
    getEmbeddingFromFile
};
