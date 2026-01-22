const { db } = require('../config/firebase');

class Review {
  // Create a new review
  static async create(reviewData) {
    try {
      const reviewRef = db.collection('reviews').doc();
      const docData = {
        ...reviewData,
        createdAt: new Date(),
        updatedAt: new Date()
      };
      await reviewRef.set(docData);
      return { ...docData, _id: reviewRef.id };
    } catch (error) {
      throw error;
    }
  }

  // Find one review by filter
  static async findOne(filter) {
    try {
      if (filter._id) {
        const doc = await db.collection('reviews').doc(filter._id).get();
        return doc.exists ? { ...doc.data(), _id: doc.id } : null;
      }
      return null;
    } catch (error) {
      throw error;
    }
  }

  // Find reviews by business
  static async findByBusiness(businessId) {
    try {
      const snapshot = await db.collection('reviews')
        .where('business', '==', businessId)
        .orderBy('createdAt', 'desc')
        .get();

      const reviews = [];
      for (const doc of snapshot.docs) {
        reviews.push({ ...doc.data(), _id: doc.id });
      }
      return reviews;
    } catch (error) {
      throw error;
    }
  }

  // Find all reviews with filters
  static async find(filter) {
    try {
      let query = db.collection('reviews');

      if (filter.business) {
        query = query.where('business', '==', filter.business);
      }
      if (filter.status) {
        query = query.where('status', '==', filter.status);
      }

      const snapshot = await query.orderBy('createdAt', 'desc').limit(100).get();
      const reviews = [];

      for (const doc of snapshot.docs) {
        reviews.push({ ...doc.data(), _id: doc.id });
      }
      return reviews;
    } catch (error) {
      throw error;
    }
  }

  // Get review by ID
  static async findById(id) {
    try {
      const doc = await db.collection('reviews').doc(id).get();
      return doc.exists ? { ...doc.data(), _id: doc.id } : null;
    } catch (error) {
      throw error;
    }
  }

  // Update review
  static async updateOne(filter, updateData) {
    try {
      if (filter._id) {
        await db.collection('reviews').doc(filter._id).update({
          ...updateData,
          updatedAt: new Date()
        });
        return { modifiedCount: 1 };
      }
      return { modifiedCount: 0 };
    } catch (error) {
      throw error;
    }
  }

  // Save review
  async save() {
    try {
      if (this._id) {
        await db.collection('reviews').doc(this._id).set(this);
      } else {
        const ref = db.collection('reviews').doc();
        this._id = ref.id;
        await ref.set({
          ...this,
          createdAt: this.createdAt || new Date(),
          updatedAt: new Date()
        });
      }
      return this;
    } catch (error) {
      throw error;
    }
  }

  // Populate reference
  async populate(field, select) {
    try {
      if (field === 'business') {
        const { db } = require('../config/firebase');
        const businessDoc = await db.collection('businesses').doc(this.business).get();
        if (businessDoc.exists) {
          this.businessData = { ...businessDoc.data(), _id: businessDoc.id };
        }
      } else if (field === 'author') {
        const { db } = require('../config/firebase');
        const userDoc = await db.collection('users').doc(this.author).get();
        if (userDoc.exists) {
          const userData = userDoc.data();
          if (select === 'name email') {
            this.authorData = {
              name: userData.name,
              email: userData.email,
              _id: userDoc.id
            };
          }
        }
      }
      return this;
    } catch (error) {
      throw error;
    }
  }

  // Delete review
  static async deleteOne(filter) {
    try {
      if (filter._id) {
        await db.collection('reviews').doc(filter._id).delete();
        return { deletedCount: 1 };
      }
      return { deletedCount: 0 };
    } catch (error) {
      throw error;
    }
  }

  // Count reviews for a business
  static async countByBusiness(businessId) {
    try {
      const snapshot = await db.collection('reviews')
        .where('business', '==', businessId)
        .count()
        .get();
      return snapshot.data().count;
    } catch (error) {
      throw error;
    }
  }

  // Get approved reviews
  static async findApproved(filter) {
    try {
      let query = db.collection('reviews').where('status', '==', 'approved');

      if (filter.business) {
        query = query.where('business', '==', filter.business);
      }

      const snapshot = await query.orderBy('createdAt', 'desc').limit(50).get();
      const reviews = [];

      for (const doc of snapshot.docs) {
        reviews.push({ ...doc.data(), _id: doc.id });
      }
      return reviews;
    } catch (error) {
      throw error;
    }
  }
}

module.exports = Review;
