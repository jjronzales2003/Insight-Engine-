const Business = require('../models/Business');
const User = require('../models/User');

// Get all businesses with optional filters
exports.getAllBusinesses = async (req, res) => {
  try {
    const { municipality, type, search } = req.query;
    
    // Build filter
    let filter = {};
    if (municipality) filter.municipality = municipality;
    if (type) filter.type = type;
    if (search) {
      filter.$or = [
        { name: { $regex: search, $options: 'i' } },
        { description: { $regex: search, $options: 'i' } }
      ];
    }

    const businesses = await Business.find(filter)
      .populate('owner', 'name email phone')
      .sort({ createdAt: -1 })
      .limit(100);

    res.json({
      success: true,
      count: businesses.length,
      data: businesses
    });
  } catch (error) {
    console.error('Get businesses error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Get single business by ID
exports.getBusinessById = async (req, res) => {
  try {
    const { id } = req.params;
    const business = await Business.findById(id)
      .populate('owner', 'name email phone');

    if (!business) {
      return res.status(404).json({ success: false, error: 'Business not found' });
    }

    res.json({ success: true, data: business });
  } catch (error) {
    console.error('Get business error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Create new business (requires authentication)
exports.createBusiness = async (req, res) => {
  try {
    const { name, type, description, location, municipality, contact, email, website, image } = req.body;
    const userId = req.user?.id || req.body.ownerId; // For test purposes

    if (!userId) {
      return res.status(401).json({ success: false, error: 'Authentication required' });
    }

    if (!name || !type || !location || !municipality) {
      return res.status(400).json({ 
        success: false, 
        error: 'Name, type, location, and municipality are required' 
      });
    }

    const business = new Business({
      name,
      type,
      description,
      location,
      municipality,
      owner: userId,
      contact,
      email,
      website,
      image
    });

    await business.save();
    await business.populate('owner', 'name email phone');

    res.status(201).json({
      success: true,
      message: 'Business created successfully',
      data: business
    });
  } catch (error) {
    console.error('Create business error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Update business
exports.updateBusiness = async (req, res) => {
  try {
    const { id } = req.params;
    const updates = req.body;

    const business = await Business.findByIdAndUpdate(
      id,
      { ...updates, updatedAt: Date.now() },
      { new: true, runValidators: true }
    ).populate('owner', 'name email phone');

    if (!business) {
      return res.status(404).json({ success: false, error: 'Business not found' });
    }

    res.json({
      success: true,
      message: 'Business updated successfully',
      data: business
    });
  } catch (error) {
    console.error('Update business error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Delete business
exports.deleteBusiness = async (req, res) => {
  try {
    const { id } = req.params;
    const business = await Business.findByIdAndDelete(id);

    if (!business) {
      return res.status(404).json({ success: false, error: 'Business not found' });
    }

    res.json({
      success: true,
      message: 'Business deleted successfully'
    });
  } catch (error) {
    console.error('Delete business error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Get businesses by municipality
exports.getByMunicipality = async (req, res) => {
  try {
    const { municipality } = req.params;
    const businesses = await Business.find({ municipality })
      .populate('owner', 'name email phone')
      .sort({ createdAt: -1 });

    res.json({
      success: true,
      municipality,
      count: businesses.length,
      data: businesses
    });
  } catch (error) {
    console.error('Get by municipality error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Get businesses by type
exports.getByType = async (req, res) => {
  try {
    const { type } = req.params;
    const businesses = await Business.find({ type })
      .populate('owner', 'name email phone')
      .sort({ createdAt: -1 });

    res.json({
      success: true,
      type,
      count: businesses.length,
      data: businesses
    });
  } catch (error) {
    console.error('Get by type error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};
