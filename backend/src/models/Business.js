const { db } = require('../config/firebase');

class Business {
  // Create a new business
  static async create(businessData) {
    try {
      const businessRef = db.collection('businesses').doc();
      const docData = {
        ...businessData,
        createdAt: new Date(),
        updatedAt: new Date()
      };
      await businessRef.set(docData);
      return { ...docData, _id: businessRef.id };
    } catch (error) {
      throw error;
    }
  }

  // Find one business by filter
  static async findOne(filter) {
    try {
      if (filter._id) {
        const doc = await db.collection('businesses').doc(filter._id).get();
        return doc.exists ? { ...doc.data(), _id: doc.id } : null;
      }
      return null;
    } catch (error) {
      throw error;
    }
  }

  // Find all businesses with filters and populate
  static async find(filter) {
    try {
      let query = db.collection('businesses');

      if (filter.municipality) {
        query = query.where('municipality', '==', filter.municipality);
      }
      if (filter.type) {
        query = query.where('type', '==', filter.type);
      }

      const snapshot = await query.orderBy('createdAt', 'desc').limit(100).get();
      const businesses = [];

      for (const doc of snapshot.docs) {
        const data = doc.data();
        businesses.push({ ...data, _id: doc.id });
      }

      return businesses;
    } catch (error) {
      throw error;
    }
  }

  // Get business by ID with populated owner
  static async findById(id) {
    try {
      const doc = await db.collection('businesses').doc(id).get();
      return doc.exists ? { ...doc.data(), _id: doc.id } : null;
    } catch (error) {
      throw error;
    }
  }

  // Find businesses by owner
  static async findByOwner(ownerId) {
    try {
      const snapshot = await db.collection('businesses')
        .where('owner', '==', ownerId)
        .orderBy('createdAt', 'desc')
        .get();

      const businesses = [];
      for (const doc of snapshot.docs) {
        businesses.push({ ...doc.data(), _id: doc.id });
      }
      return businesses;
    } catch (error) {
      throw error;
    }
  }

  // Update business
  static async updateOne(filter, updateData) {
    try {
      if (filter._id) {
        await db.collection('businesses').doc(filter._id).update({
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

  // Save business
  async save() {
    try {
      if (this._id) {
        await db.collection('businesses').doc(this._id).set(this);
      } else {
        const ref = db.collection('businesses').doc();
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

  // Populate owner (get user data)
  async populate(field, select) {
    try {
      if (field === 'owner') {
        const { db } = require('../config/firebase');
        const userDoc = await db.collection('users').doc(this.owner).get();
        if (userDoc.exists) {
          const userData = userDoc.data();
          if (select === 'name email phone') {
            this.ownerData = {
              name: userData.name,
              email: userData.email,
              phone: userData.phone,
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

  // Delete business
  static async deleteOne(filter) {
    try {
      if (filter._id) {
        await db.collection('businesses').doc(filter._id).delete();
        return { deletedCount: 1 };
      }
      return { deletedCount: 0 };
    } catch (error) {
      throw error;
    }
  }

  // Find with pagination and search
  static async findWithSearch(filter, search, limit = 100) {
    try {
      let query = db.collection('businesses');

      if (filter.municipality) {
        query = query.where('municipality', '==', filter.municipality);
      }
      if (filter.type) {
        query = query.where('type', '==', filter.type);
      }

      const snapshot = await query.orderBy('createdAt', 'desc').limit(limit).get();
      const businesses = [];

      for (const doc of snapshot.docs) {
        const data = doc.data();
        if (search) {
          const searchLower = search.toLowerCase();
          if (
            data.name?.toLowerCase().includes(searchLower) ||
            data.description?.toLowerCase().includes(searchLower)
          ) {
            businesses.push({ ...data, _id: doc.id });
          }
        } else {
          businesses.push({ ...data, _id: doc.id });
        }
      }

      return businesses;
    } catch (error) {
      throw error;
    }
  }
}

module.exports = Business;
