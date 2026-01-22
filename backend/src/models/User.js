const { db } = require('../config/firebase');

class User {
  // Create a new user
  static async create(userData) {
    try {
      const userRef = db.collection('users').doc(userData.id || db.collection('users').doc().id);
      const docData = {
        ...userData,
        createdAt: new Date(),
        updatedAt: new Date()
      };
      await userRef.set(docData);
      return { ...docData, _id: userRef.id };
    } catch (error) {
      throw error;
    }
  }

  // Find user by email
  static async findOne(filter) {
    try {
      if (filter.email) {
        const snapshot = await db.collection('users')
          .where('email', '==', filter.email)
          .limit(1)
          .get();
        
        if (snapshot.empty) return null;
        const doc = snapshot.docs[0];
        return { ...doc.data(), _id: doc.id };
      }
      
      if (filter._id) {
        const doc = await db.collection('users').doc(filter._id).get();
        return doc.exists ? { ...doc.data(), _id: doc.id } : null;
      }
      
      return null;
    } catch (error) {
      throw error;
    }
  }

  // Find user by ID
  static async findById(id) {
    try {
      const doc = await db.collection('users').doc(id).get();
      return doc.exists ? { ...doc.data(), _id: doc.id } : null;
    } catch (error) {
      throw error;
    }
  }

  // Update user
  static async updateOne(filter, updateData) {
    try {
      if (filter._id) {
        await db.collection('users').doc(filter._id).update({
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

  // Save user
  async save() {
    try {
      if (this._id) {
        await db.collection('users').doc(this._id).set(this);
      } else {
        const ref = db.collection('users').doc();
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

  // Get user (for model instantiation)
  static async get(id) {
    return this.findById(id);
  }

  // Delete user
  static async deleteOne(filter) {
    try {
      if (filter._id) {
        await db.collection('users').doc(filter._id).delete();
        return { deletedCount: 1 };
      }
      return { deletedCount: 0 };
    } catch (error) {
      throw error;
    }
  }
}

module.exports = User;
