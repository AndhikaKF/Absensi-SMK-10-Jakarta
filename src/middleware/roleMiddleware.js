'use strict';

const roleMiddleware = (allowedRoles) => {
    return (req, res, next) => {
        const userRole = req.user && req.user.role ? req.user.role.trim() : null;
        if (!req.user || !allowedRoles.includes(userRole)) {
            const errorMsg = `Akses ditolak. User: ${req.user ? req.user.name : 'Unknown'}, Role: '${userRole}', Butuh salah satu dari: [${allowedRoles}]`;
            console.log(`[Role Error] ${errorMsg}`);
            return res.status(403).json({
                success: false,
                message: errorMsg
            });
        }
        next();
    };
};

module.exports = {
    requireSiswa: roleMiddleware(['siswa']),
    requireGuru: roleMiddleware(['guru']),
    requireAdmin: roleMiddleware(['admin']),
    requireStaff: roleMiddleware(['guru', 'admin'])
};
