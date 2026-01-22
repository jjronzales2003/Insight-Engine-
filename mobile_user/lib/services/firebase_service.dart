import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== READ-ONLY OPERATIONS ====================

  /// Get all businesses (Read-only)
  static Future<List<Map<String, dynamic>>> getBusinesses({
    String? category,
    String? municipality,
  }) async {
    try {
      Query query = _firestore.collection('businesses');

      if (category != null && category.isNotEmpty) {
        query = query.where('type', isEqualTo: category);
      }

      if (municipality != null && municipality.isNotEmpty) {
        query = query.where('municipality', isEqualTo: municipality);
      }

      final snapshot =
          await query.orderBy('averageRating', descending: true).get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error fetching businesses: $e');
      return [];
    }
  }

  /// Get single business by ID (Read-only)
  static Future<Map<String, dynamic>?> getBusinessById(String id) async {
    try {
      final doc = await _firestore.collection('businesses').doc(id).get();
      if (doc.exists) {
        return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
      }
      return null;
    } catch (e) {
      print('Error fetching business: $e');
      return null;
    }
  }

  /// Get reviews for a business (Read-only)
  static Future<List<Map<String, dynamic>>> getReviews({
    String? businessId,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore.collection('reviews');

      if (businessId != null && businessId.isNotEmpty) {
        query = query.where('business', isEqualTo: businessId);
      }

      query = query.where('status', isEqualTo: 'approved');
      query = query.orderBy('createdAt', descending: true).limit(limit);

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  /// Get insights for a business (Read-only)
  static Future<Map<String, dynamic>?> getInsights(String businessId) async {
    try {
      final snapshot = await _firestore
          .collection('insights')
          .where('business', isEqualTo: businessId)
          .orderBy('analysisDate', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return {
          'id': snapshot.docs.first.id,
          ...snapshot.docs.first.data() as Map<String, dynamic>
        };
      }
      return null;
    } catch (e) {
      print('Error fetching insights: $e');
      return null;
    }
  }

  /// Search businesses by name (Read-only)
  static Future<List<Map<String, dynamic>>> searchBusinesses(
      String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('businesses')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error searching businesses: $e');
      return [];
    }
  }

  /// Get featured businesses (Read-only)
  static Future<List<Map<String, dynamic>>> getFeaturedBusinesses() async {
    try {
      final snapshot = await _firestore
          .collection('businesses')
          .orderBy('averageRating', descending: true)
          .limit(5)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error fetching featured businesses: $e');
      return [];
    }
  }

  /// Get categories (Read-only)
  static Future<List<String>> getCategories() async {
    try {
      final snapshot = await _firestore.collection('businesses').get();
      final categories = snapshot.docs
          .map((doc) => (doc.data())['type'] as String?)
          .where((type) => type != null)
          .toSet()
          .toList();
      return categories as List<String>;
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  /// Get municipalities (Read-only)
  static List<String> getMunicipalities() {
    return [
      'Buenavista',
      'Jordan',
      'Nueva Valencia',
      'San Lorenzo',
      'Sibunag',
    ];
  }

  // ==================== WRITE OPERATIONS (Reviews) ====================

  /// Submit a new review
  static Future<Map<String, dynamic>> submitReview({
    required String businessId,
    required String authorName,
    required String authorEmail,
    required int rating,
    required String title,
    required String content,
    List<String>? categories,
  }) async {
    try {
      final reviewData = {
        'business': businessId,
        'authorName': authorName,
        'authorEmail': authorEmail,
        'rating': rating,
        'title': title,
        'content': content,
        'categories': categories ?? [],
        'status': 'pending', // Awaiting admin approval
        'sentiment': null, // Will be analyzed by admin
        'sentimentScore': null,
        'helpful': 0,
        'unhelpful': 0,
        'verified': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('reviews').add(reviewData);

      return {
        'success': true,
        'message': 'Review submitted successfully! Awaiting approval.',
        'reviewId': docRef.id,
      };
    } catch (e) {
      print('Error submitting review: $e');
      return {
        'success': false,
        'message': 'Failed to submit review: $e',
      };
    }
  }

  /// Get analytics for insights dashboard
  static Future<Map<String, dynamic>> getAnalytics() async {
    try {
      // Get total businesses
      final businessSnapshot = await _firestore.collection('businesses').get();
      final totalBusinesses = businessSnapshot.docs.length;

      // Get total reviews
      final reviewSnapshot = await _firestore.collection('reviews').get();
      final totalReviews = reviewSnapshot.docs.length;

      // Calculate average rating
      double totalRating = 0;
      int ratedBusinesses = 0;
      for (var doc in businessSnapshot.docs) {
        final data = doc.data();
        if (data['averageRating'] != null) {
          totalRating += (data['averageRating'] as num).toDouble();
          ratedBusinesses++;
        }
      }
      final averageRating =
          ratedBusinesses > 0 ? totalRating / ratedBusinesses : 0.0;

      // Get sentiment distribution
      int positive = 0, negative = 0, neutral = 0;
      for (var doc in reviewSnapshot.docs) {
        final sentiment = doc.data()['sentiment'] as String?;
        if (sentiment == 'positive')
          positive++;
        else if (sentiment == 'negative')
          negative++;
        else if (sentiment == 'neutral') neutral++;
      }

      // Get top categories
      Map<String, int> categoryCount = {};
      for (var doc in businessSnapshot.docs) {
        final type = doc.data()['type'] as String?;
        if (type != null) {
          categoryCount[type] = (categoryCount[type] ?? 0) + 1;
        }
      }

      // Get municipality distribution
      Map<String, int> municipalityCount = {};
      for (var doc in businessSnapshot.docs) {
        final municipality = doc.data()['municipality'] as String?;
        if (municipality != null) {
          municipalityCount[municipality] =
              (municipalityCount[municipality] ?? 0) + 1;
        }
      }

      return {
        'totalBusinesses': totalBusinesses,
        'totalReviews': totalReviews,
        'averageRating': averageRating,
        'sentimentDistribution': {
          'positive': positive,
          'negative': negative,
          'neutral': neutral,
        },
        'categoryDistribution': categoryCount,
        'municipalityDistribution': municipalityCount,
      };
    } catch (e) {
      print('Error fetching analytics: $e');
      return {
        'totalBusinesses': 0,
        'totalReviews': 0,
        'averageRating': 0.0,
        'sentimentDistribution': {'positive': 0, 'negative': 0, 'neutral': 0},
        'categoryDistribution': {},
        'municipalityDistribution': {},
      };
    }
  }
}
