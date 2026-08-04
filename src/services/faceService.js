'use strict';
const config = require('../config/config');

const faceService = {
    /**
     * Compare two face embeddings using Cosine Similarity
     * @param {Array} embedding1 - The registered face embedding
     * @param {Array} embedding2 - The face embedding from the camera
     * @returns {number} similarity score (0 to 1)
     */
    calculateSimilarity(embedding1, embedding2) {
        if (!embedding1 || !embedding2) return 0;

        // Convert to float arrays if they are strings
        const v1 = typeof embedding1 === 'string' ? JSON.parse(embedding1) : embedding1;
        const v2 = typeof embedding2 === 'string' ? JSON.parse(embedding2) : embedding2;

        if (v1.length !== v2.length) return 0;

        let dotProduct = 0;
        let norm1 = 0;
        let norm2 = 0;

        for (let i = 0; i < v1.length; i++) {
            dotProduct += v1[i] * v2[i];
            norm1 += v1[i] * v1[i];
            norm2 += v2[i] * v2[i];
        }

        return dotProduct / (Math.sqrt(norm1) * Math.sqrt(norm2));
    },

    isMatch(score) {
        return score >= config.face.matchThreshold;
    }
};

module.exports = faceService;
