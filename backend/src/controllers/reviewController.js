const Review = require('../models/Review');
const Business = require('../models/Business');

// Get all reviews with optional filters
exports.getAllReviews = async (req, res) => {
  try {
    const { businessId, status } = req.query;
    
    let filter = { status: 'approved' }; // Only approved reviews by default
    if (businessId) filter.business = businessId;
    if (status) filter.status = status;

    const reviews = await Review.find(filter)
      .populate('author', 'name email')
      .populate('business', 'name')
      .sort({ createdAt: -1 })
      .limit(100);

    res.json({
      success: true,
      count: reviews.length,
      data: reviews
    });
  } catch (error) {
    console.error('Get reviews error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Get reviews for specific business
exports.getBusinessReviews = async (req, res) => {
  try {
    const { businessId } = req.params;

    // Verify business exists
    const business = await Business.findById(businessId);
    if (!business) {
      return res.status(404).json({ success: false, error: 'Business not found' });
    }

    const reviews = await Review.find({ 
      business: businessId,
      status: 'approved'
    })
      .populate('author', 'name email')
      .sort({ createdAt: -1 });

    // Calculate statistics
    const stats = {
      totalReviews: reviews.length,
      averageRating: reviews.length > 0 
        ? (reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length).toFixed(2)
        : 0,
      ratingDistribution: {
        5: reviews.filter(r => r.rating === 5).length,
        4: reviews.filter(r => r.rating === 4).length,
        3: reviews.filter(r => r.rating === 3).length,
        2: reviews.filter(r => r.rating === 2).length,
        1: reviews.filter(r => r.rating === 1).length
      },
      sentimentDistribution: {
        positive: reviews.filter(r => r.sentiment === 'positive').length,
        neutral: reviews.filter(r => r.sentiment === 'neutral').length,
        negative: reviews.filter(r => r.sentiment === 'negative').length
      }
    };

    res.json({
      success: true,
      businessId,
      stats,
      reviews
    });
  } catch (error) {
    console.error('Get business reviews error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Get single review
exports.getReviewById = async (req, res) => {
  try {
    const { id } = req.params;
    const review = await Review.findById(id)
      .populate('author', 'name email')
      .populate('business', 'name');

    if (!review) {
      return res.status(404).json({ success: false, error: 'Review not found' });
    }

    res.json({ success: true, data: review });
  } catch (error) {
    console.error('Get review error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Create new review
exports.createReview = async (req, res) => {
  try {
    const { businessId, userId, rating, title, content } = req.body;

    // Validate input
    if (!businessId || !userId || !rating || !title || !content) {
      return res.status(400).json({
        success: false,
        error: 'businessId, userId, rating, title, and content are required'
      });
    }

    if (rating < 1 || rating > 5) {
      return res.status(400).json({
        success: false,
        error: 'Rating must be between 1 and 5'
      });
    }

    // Verify business exists
    const business = await Business.findById(businessId);
    if (!business) {
      return res.status(404).json({ success: false, error: 'Business not found' });
    }

    const review = new Review({
      business: businessId,
      author: userId,
      rating,
      title,
      content,
      status: 'approved', // Auto-approve for now
      sentiment: analyzeSentiment(content) // Simple sentiment analysis
    });

    await review.save();
    await review.populate('author', 'name email');
    await review.populate('business', 'name');

    // Update business average rating
    const allReviews = await Review.find({ business: businessId, status: 'approved' });
    const avgRating = allReviews.length > 0
      ? allReviews.reduce((sum, r) => sum + r.rating, 0) / allReviews.length
      : 0;

    await Business.findByIdAndUpdate(businessId, {
      averageRating: Number(avgRating.toFixed(2)),
      totalReviews: allReviews.length
    });

    res.status(201).json({
      success: true,
      message: 'Review created successfully',
      data: review
    });
  } catch (error) {
    console.error('Create review error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Update review
exports.updateReview = async (req, res) => {
  try {
    const { id } = req.params;
    const updates = req.body;

    const review = await Review.findByIdAndUpdate(
      id,
      { ...updates, updatedAt: Date.now() },
      { new: true, runValidators: true }
    ).populate('author', 'name email').populate('business', 'name');

    if (!review) {
      return res.status(404).json({ success: false, error: 'Review not found' });
    }

    res.json({
      success: true,
      message: 'Review updated successfully',
      data: review
    });
  } catch (error) {
    console.error('Update review error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Delete review
exports.deleteReview = async (req, res) => {
  try {
    const { id } = req.params;
    const review = await Review.findByIdAndDelete(id);

    if (!review) {
      return res.status(404).json({ success: false, error: 'Review not found' });
    }

    // Recalculate business stats
    const allReviews = await Review.find({ business: review.business, status: 'approved' });
    const avgRating = allReviews.length > 0
      ? allReviews.reduce((sum, r) => sum + r.rating, 0) / allReviews.length
      : 0;

    await Business.findByIdAndUpdate(review.business, {
      averageRating: Number(avgRating.toFixed(2)),
      totalReviews: allReviews.length
    });

    res.json({
      success: true,
      message: 'Review deleted successfully'
    });
  } catch (error) {
    console.error('Delete review error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Mark review as helpful
exports.markHelpful = async (req, res) => {
  try {
    const { id } = req.params;
    const { helpful } = req.body;

    const review = await Review.findByIdAndUpdate(
      id,
      { $inc: { [helpful ? 'helpful' : 'unhelpful']: 1 } },
      { new: true }
    ).populate('author', 'name email').populate('business', 'name');

    if (!review) {
      return res.status(404).json({ success: false, error: 'Review not found' });
    }

    res.json({
      success: true,
      message: `Review marked as ${helpful ? 'helpful' : 'unhelpful'}`,
      data: review
    });
  } catch (error) {
    console.error('Mark helpful error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};

// Simple sentiment analysis function
function analyzeSentiment(text) {
  const positiveWords = ['excellent', 'great', 'amazing', 'wonderful', 'fantastic', 'love', 'best', 'good', 'awesome', 'perfect'];
  const negativeWords = ['bad', 'terrible', 'awful', 'hate', 'worst', 'horrible', 'poor', 'worst', 'disgusting', 'disappointing'];
  
  const lowerText = text.toLowerCase();
  const positiveCount = positiveWords.filter(word => lowerText.includes(word)).length;
  const negativeCount = negativeWords.filter(word => lowerText.includes(word)).length;

  if (positiveCount > negativeCount) return 'positive';
  if (negativeCount > positiveCount) return 'negative';
  return 'neutral';
}
