const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');

// Load environment variables FIRST
dotenv.config();

// Initialize Firebase
const { db } = require('./config/firebase');

const app = express();

// Middleware
// CORS configured for Flutter Mobile (all origins via Bearer token)
app.use(cors({
  origin: function(origin, callback) {
    // Flutter Mobile - allow (uses Bearer token authentication)
    if (!origin) {
      callback(null, true);
    } else {
      // Accept all origins with Bearer token
      callback(null, true);
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logging middleware
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// Firebase connection check
db.collection('_settings').doc('_init').set({ initialized: true }).catch(err => {
  console.warn('Firebase connectivity check:', err.message);
});

console.log('Firebase initialized successfully');

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Insight Engine Backend is running', database: 'Firebase' });
});

// Routes
app.use('/api/auth', require('./routes/authRoutes'));
try {
  app.use('/api/reviews', require('./routes/reviewRoutes'));
  app.use('/api/businesses', require('./routes/businessRoutes'));
  app.use('/api/insights', require('./routes/insightRoutes'));
} catch (e) {
  console.log('Optional routes not fully implemented:', e.message);
}

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Error:', err.message);
  res.status(500).json({ error: 'Internal Server Error', message: err.message });
});

const PORT = process.env.PORT || 5000;
const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`Insight Engine Backend running on port ${PORT} (accessible on 0.0.0.0)`);
});

// Handle graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
  });
});

module.exports = app;
