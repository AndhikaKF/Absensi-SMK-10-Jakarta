'use strict';
const authService = require('../services/authService');

const authMiddleware = async (req, res, next) => {
    try {
        const authHeader = req.headers.authorization;
        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({ success: false, message: 'Authorization token required' });
        }

        const token = authHeader.split(' ')[1];
        const result = await authService.verifyToken(token);

        req.user = result.user;
        req.token = token;
        next();
    } catch (err) {
        return res.status(err.status || 401).json({ success: false, message: err.message });
    }
};

module.exports = authMiddleware;
