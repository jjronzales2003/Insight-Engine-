const express = require('express');
const router = express.Router();
const reviewController = require('../controllers/reviewController');
const authMiddleware = require('../middleware/authMiddleware');

// GET /api/reviews - Get all reviews with filters
router.get('/', reviewController.getAllReviews);

// GET /api/reviews/:id - Get specific review
router.get('/:id', reviewController.getReviewById);

// GET /api/reviews/business/:businessId - Get reviews for specific business
router.get('/business/:businessId', reviewController.getBusinessReviews);

// POST /api/reviews - Create new review
router.post('/', authMiddleware, reviewController.createReview);

// PUT /api/reviews/:id - Update review (requires auth)
router.put('/:id', authMiddleware, reviewController.updateReview);

// DELETE /api/reviews/:id - Delete review (requires auth)
router.delete('/:id', authMiddleware, reviewController.deleteReview);

// POST /api/reviews/:id/helpful - Mark review as helpful
router.post('/:id/helpful', reviewController.markHelpful);

module.exports = router;
