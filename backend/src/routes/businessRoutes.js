const express = require('express');
const router = express.Router();
const businessController = require('../controllers/businessController');
const authMiddleware = require('../middleware/authMiddleware');

// GET /api/businesses - Get all businesses with filters
router.get('/', businessController.getAllBusinesses);

// GET /api/businesses/:id - Get specific business
router.get('/:id', businessController.getBusinessById);

// GET /api/businesses/municipality/:municipality - Get by municipality
router.get('/municipality/:municipality', businessController.getByMunicipality);

// GET /api/businesses/type/:type - Get by type
router.get('/type/:type', businessController.getByType);

// POST /api/businesses - Create new business listing (requires auth)
router.post('/', authMiddleware, businessController.createBusiness);

// PUT /api/businesses/:id - Update business (requires auth)
router.put('/:id', authMiddleware, businessController.updateBusiness);

// DELETE /api/businesses/:id - Delete business (requires auth)
router.delete('/:id', authMiddleware, businessController.deleteBusiness);

module.exports = router;
