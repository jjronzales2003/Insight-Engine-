const { db } = require('../config/firebase');

class Insight {
  // Create a new insight
  static async create(insightData) {
    try {
      const insightRef = db.collection('insights').doc();
      const docData = {
        ...insightData,
        createdAt: new Date(),
        updatedAt: new Date()
      };
      await insightRef.set(docData);
      return { ...docData, _id: insightRef.id };
    } catch (error) {
      throw error;
    }
  }

  // Find one insight by filter
  static async findOne(filter) {
    try {
      if (filter._id) {
        const doc = await db.collection('insights').doc(filter._id).get();
        return doc.exists ? { ...doc.data(), _id: doc.id } : null;
      }
      if (filter.business) {
        const snapshot = await db.collection('insights')
          .where('business', '==', filter.business)
          .orderBy('analysisDate', 'desc')
          .limit(1)
          .get();
        
        if (snapshot.empty) return null;
        const doc = snapshot.docs[0];
        return { ...doc.data(), _id: doc.id };
      }
      return null;
    } catch (error) {
      throw error;
    }
  }

  // Find insights by business
  static async findByBusiness(businessId) {
    try {
      const snapshot = await db.collection('insights')
        .where('business', '==', businessId)
        .orderBy('analysisDate', 'desc')
        .get();

      const insights = [];
      for (const doc of snapshot.docs) {
        insights.push({ ...doc.data(), _id: doc.id });
      }
      return insights;
    } catch (error) {
      throw error;
    }
  }

  // Find all insights with filters
  static async find(filter) {
    try {
      let query = db.collection('insights');

      if (filter.business) {
        query = query.where('business', '==', filter.business);
      }

      const snapshot = await query.orderBy('analysisDate', 'desc').limit(100).get();
      const insights = [];

      for (const doc of snapshot.docs) {
        insights.push({ ...doc.data(), _id: doc.id });
      }
      return insights;
    } catch (error) {
      throw error;
    }
  }

  // Get insight by ID
  static async findById(id) {
    try {
      const doc = await db.collection('insights').doc(id).get();
      return doc.exists ? { ...doc.data(), _id: doc.id } : null;
    } catch (error) {
      throw error;
    }
  }

  // Update insight
  static async updateOne(filter, updateData) {
    try {
      if (filter._id) {
        await db.collection('insights').doc(filter._id).update({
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

  // Save insight
  async save() {
    try {
      if (this._id) {
        await db.collection('insights').doc(this._id).set(this);
      } else {
        const ref = db.collection('insights').doc();
        this._id = ref.id;
        await ref.set({
          ...this,
          analysisDate: this.analysisDate || new Date(),
          createdAt: this.createdAt || new Date(),
          updatedAt: new Date()
        });
      }
      return this;
    } catch (error) {
      throw error;
    }
  }

  // Delete insight
  static async deleteOne(filter) {
    try {
      if (filter._id) {
        await db.collection('insights').doc(filter._id).delete();
        return { deletedCount: 1 };
      }
      return { deletedCount: 0 };
    } catch (error) {
      throw error;
    }
  }

  // Get latest insights
  static async getLatest(limit = 10) {
    try {
      const snapshot = await db.collection('insights')
        .orderBy('analysisDate', 'desc')
        .limit(limit)
        .get();

      const insights = [];
      for (const doc of snapshot.docs) {
        insights.push({ ...doc.data(), _id: doc.id });
      }
      return insights;
    } catch (error) {
      throw error;
    }
  }
}

module.exports = Insight;
