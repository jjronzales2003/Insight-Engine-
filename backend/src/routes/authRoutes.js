const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const authMiddleware = require('../middleware/authMiddleware');

// Test endpoint
router.get('/test', (req, res) => {
  res.json({ message: 'Auth routes working' });
});

// POST /api/auth/register - Register new user
router.post('/register', authController.register);

// POST /api/auth/login - User login
router.post('/login', authController.login);

// POST /api/auth/logout - User logout
router.post('/logout', authController.logout);

// GET /api/auth/verify - Verify JWT token
router.get('/verify', authController.verifyToken);

// GET /api/auth/me - Get current user (requires auth)
router.get('/me', authMiddleware, authController.getCurrentUser);

// PUT /api/auth/profile - Update user profile (requires auth)
router.put('/profile', authMiddleware, authController.updateProfile);

module.exports = router;
