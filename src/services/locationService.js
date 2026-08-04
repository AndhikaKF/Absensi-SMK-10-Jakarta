'use strict';

/**
 * Polygon titik-titik batas area sekolah SMKN 10 Jakarta
 * Urutan titik membentuk poligon tertutup (arah searah/berlawanan jarum jam)
 */
const SCHOOL_POLYGON = [
    { lat: -6.255849, lon: 106.869618 },
    { lat: -6.255943, lon: 106.869892 },
    { lat: -6.255756, lon: 106.869995 },
    { lat: -6.255682, lon: 106.869762 },
    { lat: -6.255488, lon: 106.869812 },
    { lat: -6.255329, lon: 106.869826 },
    { lat: -6.255187, lon: 106.869825 },
];

const locationService = {
    /**
     * Calculate distance between two points in meters using Haversine formula
     */
    getDistance(lat1, lon1, lat2, lon2) {
        const R = 6371e3; // Earth radius in meters
        const phi1 = (lat1 * Math.PI) / 180;
        const phi2 = (lat2 * Math.PI) / 180;
        const deltaPhi = ((lat2 - lat1) * Math.PI) / 180;
        const deltaLambda = ((lon2 - lon1) * Math.PI) / 180;

        const a =
            Math.sin(deltaPhi / 2) * Math.sin(deltaPhi / 2) +
            Math.cos(phi1) * Math.cos(phi2) * Math.sin(deltaLambda / 2) * Math.sin(deltaLambda / 2);
        const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

        return R * c; // Distance in meters
    },

    /**
     * Point-in-Polygon check menggunakan Ray Casting algorithm.
     * Menentukan apakah titik (lat, lon) berada di dalam polygon area sekolah.
     * @param {number} lat - Latitude pengguna
     * @param {number} lon - Longitude pengguna
     * @param {Array<{lat, lon}>} polygon - Array titik-titik poligon sekolah
     * @returns {boolean}
     */
    isInsidePolygon(lat, lon, polygon) {
        let inside = false;
        const n = polygon.length;

        for (let i = 0, j = n - 1; i < n; j = i++) {
            const xi = polygon[i].lon, yi = polygon[i].lat;
            const xj = polygon[j].lon, yj = polygon[j].lat;

            const intersect =
                ((yi > lat) !== (yj > lat)) &&
                (lon < ((xj - xi) * (lat - yi)) / (yj - yi) + xi);

            if (intersect) inside = !inside;
        }

        return inside;
    },

    /**
     * Hitung centroid (pusat) dari polygon untuk referensi jarak fallback
     * @param {Array<{lat, lon}>} polygon
     * @returns {{lat: number, lon: number}}
     */
    getPolygonCentroid(polygon) {
        const sumLat = polygon.reduce((sum, p) => sum + p.lat, 0);
        const sumLon = polygon.reduce((sum, p) => sum + p.lon, 0);
        return { lat: sumLat / polygon.length, lon: sumLon / polygon.length };
    },

    /**
     * Hitung radius yang membungkus seluruh polygon (bounding circle)
     * @param {Array<{lat, lon}>} polygon
     * @returns {number} radius dalam meter
     */
    getPolygonBoundingRadius(polygon) {
        const centroid = this.getPolygonCentroid(polygon);
        let maxDist = 0;
        for (const point of polygon) {
            const dist = this.getDistance(centroid.lat, centroid.lon, point.lat, point.lon);
            if (dist > maxDist) maxDist = dist;
        }
        // Tambahkan buffer 30m untuk toleransi GPS
        return maxDist + 30;
    },

    /**
     * Cek apakah pengguna berada di dalam area sekolah.
     * Menggunakan Point-in-Polygon sebagai metode utama.
     * Fallback: jika di luar polygon, cek apakah dalam radius batas poligon + buffer GPS 30m.
     * @param {number} lat - Latitude pengguna
     * @param {number} lon - Longitude pengguna
     * @returns {boolean}
     */
    isWithinSchoolArea(lat, lon) {
        // 1. Cek langsung apakah di dalam polygon sekolah
        if (this.isInsidePolygon(lat, lon, SCHOOL_POLYGON)) {
            return true;
        }

        // 2. Fallback: GPS bisa tidak akurat, beri toleransi batas radius polygon + 30m buffer
        const centroid = this.getPolygonCentroid(SCHOOL_POLYGON);
        const boundingRadius = this.getPolygonBoundingRadius(SCHOOL_POLYGON);
        const distanceToCentroid = this.getDistance(lat, lon, centroid.lat, centroid.lon);

        return distanceToCentroid <= boundingRadius;
    },

    /**
     * Backward-compatible: isWithinRange tetap ada untuk menjaga kompatibilitas.
     * Sekarang menggunakan polygon check, parameter schoolLat/schoolLon/radius diabaikan.
     * @param {number} lat 
     * @param {number} lon 
     * @param {number} schoolLat - (diabaikan, tetap ada untuk kompatibilitas)
     * @param {number} schoolLon - (diabaikan, tetap ada untuk kompatibilitas)
     * @param {number} radius    - (diabaikan, tetap ada untuk kompatibilitas)
     * @returns {boolean}
     */
    isWithinRange(lat, lon, schoolLat, schoolLon, radius) {
        return this.isWithinSchoolArea(lat, lon);
    },

    /**
     * Ekspos polygon dan centroid untuk keperluan API response/debug
     */
    getSchoolPolygon() {
        return SCHOOL_POLYGON;
    },

    getSchoolCentroid() {
        return this.getPolygonCentroid(SCHOOL_POLYGON);
    }
};

module.exports = locationService;
