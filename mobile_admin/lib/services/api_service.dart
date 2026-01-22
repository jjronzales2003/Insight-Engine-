import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io' show Platform;

class ApiService {
  // Firebase instances
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Backend API Configuration (fallback for non-auth services)
  static const String _backendIp =
      '192.168.1.32'; // Your laptop's actual LAN IP
  static const String _backendPort = '5000';

  static String get baseUrl {
    if (Platform.isAndroid) {
      // For physical Android device on local network
      return 'http://$_backendIp:$_backendPort/api';
      // For Android emulator: 'http://10.0.2.2:5000/api'
    }
    return 'http://localhost:$_backendPort/api';
  }

  static String? _token;

  // In-memory user database (works without Firebase)
  static final Map<String, Map<String, dynamic>> _users = {};

  // Blocked accounts - after 5 failed attempts
  static final Set<String> _blockedAccounts = {};

  // =============== AUTHENTICATION (Working System with Blocking) ===============

  /// Register a new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String role = 'resident',
  }) async {
    try {
      // Validate input
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        throw Exception('All fields are required');
      }

      email = email.trim().toLowerCase();

      // Validate email format
      if (!_isValidEmail(email)) {
        throw Exception('Invalid email format');
      }

      // Check password length
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }

      // Check if user already exists
      if (_users.containsKey(email)) {
        throw Exception('Email already registered');
      }

      // Determine role
      String determinedRole = role;
      if (email.contains('business')) {
        determinedRole = 'business_owner';
      } else if (email.contains('lgu')) {
        determinedRole = 'lgu_officer';
      }

      // Create user
      final uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
      final token = _generateToken(email);

      _users[email] = {
        'uid': uid,
        'name': name,
        'email': email,
        'password': password, // In real app, use bcrypt hash
        'role': determinedRole,
        'createdAt': DateTime.now(),
        'failedAttempts': 0,
      };

      // Save to local storage
      await setToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', determinedRole);
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);
      await prefs.setString('user_uid', uid);

      print(
          '✅ Registration successful - User: $uid, Email: $email, Role: $determinedRole');

      return {
        'token': token,
        'user': {
          'uid': uid,
          'name': name,
          'email': email,
          'role': determinedRole,
        }
      };
    } catch (e) {
      print('❌ Registration error: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Login user with account blocking after 5 failed attempts
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email and password are required');
      }

      email = email.trim().toLowerCase();

      // Check if account is blocked
      if (_blockedAccounts.contains(email)) {
        throw Exception(
            'Account temporarily blocked. Too many failed login attempts. Try again later.');
      }

      // Check if user exists
      if (!_users.containsKey(email)) {
        throw Exception('Email not registered. Please sign up first.');
      }

      final user = _users[email]!;
      final storedPassword = user['password'];

      // Check password
      if (storedPassword != password) {
        // Increment failed attempts
        user['failedAttempts'] = (user['failedAttempts'] ?? 0) + 1;
        final remainingAttempts = 5 - user['failedAttempts'];

        print(
            '❌ Login failed - Invalid password for $email. Attempts: ${user['failedAttempts']}/5');

        // Block account after 5 failed attempts
        if (user['failedAttempts'] >= 5) {
          _blockedAccounts.add(email);
          throw Exception(
              'Account blocked! Too many failed login attempts. Please contact support.');
        }

        throw Exception(
            'Invalid password. Remaining attempts: $remainingAttempts');
      }

      // Reset failed attempts on successful login
      user['failedAttempts'] = 0;

      // Generate token
      final token = _generateToken(email);
      await setToken(token);

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', user['role']);
      await prefs.setString('user_name', user['name']);
      await prefs.setString('user_email', email);
      await prefs.setString('user_uid', user['uid']);

      print('✅ Login successful - User: ${user['uid']}, Role: ${user['role']}');

      return {
        'token': token,
        'user': {
          'uid': user['uid'],
          'name': user['name'],
          'email': email,
          'role': user['role'],
        }
      };
    } catch (e) {
      print('❌ Login error: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      await clearToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ Logout successful');
    } catch (e) {
      await clearToken();
      print('❌ Logout error: $e');
    }
  }

  /// Get current authenticated user
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final User? currentUser = _firebaseAuth.currentUser;

      if (currentUser == null) {
        return {'name': 'Guest', 'email': '', 'role': 'resident', 'uid': null};
      }

      // Fetch from Firestore
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();

      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        return {
          'uid': currentUser.uid,
          'name': userData['name'] ?? currentUser.displayName ?? 'User',
          'email': currentUser.email,
          'role': userData['role'] ?? 'resident',
          'profileImage': userData['profileImage'],
        };
      }

      return {
        'uid': currentUser.uid,
        'name': currentUser.displayName ?? 'User',
        'email': currentUser.email,
        'role': 'resident',
      };
    } catch (e) {
      return {'name': 'User', 'email': '', 'role': 'resident', 'uid': null};
    }
  }

  /// Verify token validity
  static Future<bool> verifyToken() async {
    try {
      final User? currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return false;

      await currentUser.getIdToken(true);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Handle Firebase Auth errors
  static String _handleFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Email not registered';
      case 'wrong-password':
        return 'Invalid password';
      case 'email-already-in-use':
        return 'Email already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'operation-not-allowed':
        return 'Operation not allowed';
      case 'user-disabled':
        return 'User account has been disabled';
      default:
        return 'Authentication error: ${e.message}';
    }
  }

  // =============== PROVIDERS/BUSINESSES ===============

  /// Get all providers/businesses (MOCK)
  static Future<List<dynamic>> getProviders({
    String? municipality,
    String? type,
    String? search,
    int? limit,
  }) async {
    // Return mock provider data
    List<dynamic> mockProviders = [
      {
        'id': '1',
        'name': 'Isla Nabuad Seafood Restaurant',
        'type': 'Restaurant',
        'municipality': 'Jordan',
        'rating': 4.5,
        'reviews': 28,
        'image': 'https://via.placeholder.com/300x200?text=Restaurant',
      },
      {
        'id': '2',
        'name': 'Guimaras Calamansi Resort',
        'type': 'Resort',
        'municipality': 'Nueva Valencia',
        'rating': 4.8,
        'reviews': 45,
        'image': 'https://via.placeholder.com/300x200?text=Resort',
      },
      {
        'id': '3',
        'name': 'Local Crafts Center',
        'type': 'Shop',
        'municipality': 'Sibunag',
        'rating': 4.2,
        'reviews': 19,
        'image': 'https://via.placeholder.com/300x200?text=Shop',
      },
      {
        'id': '4',
        'name': 'Heritage Beach Resort',
        'type': 'Resort',
        'municipality': 'San Lorenzo',
        'rating': 4.6,
        'reviews': 52,
        'image': 'https://via.placeholder.com/300x200?text=Beach',
      },
      {
        'id': '5',
        'name': 'Buenavista Mango Farm',
        'type': 'Agritourism',
        'municipality': 'Buenavista',
        'rating': 4.3,
        'reviews': 31,
        'image': 'https://via.placeholder.com/300x200?text=Farm',
      },
    ];

    // Apply filters
    if (municipality != null) {
      mockProviders = mockProviders
          .where((p) => p['municipality']
              .toString()
              .toLowerCase()
              .contains(municipality.toLowerCase()))
          .toList();
    }

    if (type != null) {
      mockProviders = mockProviders
          .where(
              (p) => p['type'].toString().toLowerCase() == type.toLowerCase())
          .toList();
    }

    if (search != null) {
      mockProviders = mockProviders
          .where((p) =>
              p['name'].toString().toLowerCase().contains(search.toLowerCase()))
          .toList();
    }

    // Apply limit
    if (limit != null && mockProviders.length > limit) {
      mockProviders = mockProviders.sublist(0, limit);
    }

    return mockProviders;
  }

  /// Get single provider by ID (MOCK)
  static Future<Map<String, dynamic>> getProviderById(String id) async {
    // Return mock data for the requested provider
    final mockProviders = {
      '1': {
        'id': '1',
        'name': 'Isla Nabuad Seafood Restaurant',
        'type': 'Restaurant',
        'municipality': 'Jordan',
        'rating': 4.5,
        'reviews': 28,
        'description': 'Authentic Guimaras seafood restaurant',
        'location': 'Jordan, Guimaras',
        'contact': '+63 917 123 4567',
        'image': 'https://via.placeholder.com/300x200?text=Restaurant',
      },
      '2': {
        'id': '2',
        'name': 'Guimaras Calamansi Resort',
        'type': 'Resort',
        'municipality': 'Nueva Valencia',
        'rating': 4.8,
        'reviews': 45,
        'description': 'Luxury resort with calamansi gardens',
        'location': 'Nueva Valencia, Guimaras',
        'contact': '+63 917 234 5678',
        'image': 'https://via.placeholder.com/300x200?text=Resort',
      },
      '3': {
        'id': '3',
        'name': 'Local Crafts Center',
        'type': 'Shop',
        'municipality': 'Sibunag',
        'rating': 4.2,
        'reviews': 19,
        'description': 'Handmade crafts and souvenirs',
        'location': 'Sibunag, Guimaras',
        'contact': '+63 917 345 6789',
        'image': 'https://via.placeholder.com/300x200?text=Shop',
      },
      '4': {
        'id': '4',
        'name': 'Heritage Beach Resort',
        'type': 'Resort',
        'municipality': 'San Lorenzo',
        'rating': 4.6,
        'reviews': 52,
        'description': 'Beachfront resort with heritage tours',
        'location': 'San Lorenzo, Guimaras',
        'contact': '+63 917 456 7890',
        'image': 'https://via.placeholder.com/300x200?text=Beach',
      },
      '5': {
        'id': '5',
        'name': 'Buenavista Mango Farm',
        'type': 'Agritourism',
        'municipality': 'Buenavista',
        'rating': 4.3,
        'reviews': 31,
        'description': 'Fresh mango farm with tours',
        'location': 'Buenavista, Guimaras',
        'contact': '+63 917 567 8901',
        'image': 'https://via.placeholder.com/300x200?text=Farm',
      },
    };

    return mockProviders[id] ?? {};
  }

  /// Get providers by municipality (MOCK)
  static Future<List<dynamic>> getProvidersByMunicipality(
      String municipality) async {
    final allProviders = await getProviders();
    return allProviders
        .where((p) => p['municipality']
            .toString()
            .toLowerCase()
            .contains(municipality.toLowerCase()))
        .toList();
  }

  /// Get providers by type (MOCK)
  static Future<List<dynamic>> getProvidersByType(String type) async {
    final allProviders = await getProviders();
    return allProviders
        .where((p) => p['type'].toString().toLowerCase() == type.toLowerCase())
        .toList();
  }

  /// Create new provider/business
  static Future<Map<String, dynamic>> createProvider({
    required String name,
    required String type,
    required String location,
    required String municipality,
    String? description,
    String? contact,
    String? email,
    String? website,
  }) async {
    final body = {
      'name': name,
      'type': type,
      'location': location,
      'municipality': municipality,
      if (description != null) 'description': description,
      if (contact != null) 'contact': contact,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
    };

    final data = await _makeRequest('POST', '/businesses', body);
    return data['data'] ?? {};
  }

  // =============== REVIEWS ===============

  /// Get all reviews (MOCK)
  static Future<List<dynamic>> getReviews({String? businessId}) async {
    // Mock reviews data
    List<dynamic> mockReviews = [
      {
        'id': '1',
        'businessId': '1',
        'userId': 'user1',
        'userName': 'Maria Santos',
        'rating': 5,
        'title': 'Amazing Seafood!',
        'content':
            'The freshest seafood I\'ve ever tasted. The tuna belly was incredible!',
        'date': '2024-01-15',
        'helpful': 12,
        'sentiment': 'positive',
      },
      {
        'id': '2',
        'businessId': '1',
        'userId': 'user2',
        'userName': 'Juan dela Cruz',
        'rating': 4,
        'title': 'Great experience',
        'content':
            'Good food and service. A bit pricey but worth it for the quality.',
        'date': '2024-01-10',
        'helpful': 8,
        'sentiment': 'positive',
      },
      {
        'id': '3',
        'businessId': '2',
        'userId': 'user3',
        'userName': 'Ana Reyes',
        'rating': 5,
        'title': 'Perfect getaway',
        'content':
            'Beautiful resort with amazing calamansi gardens. Highly recommended!',
        'date': '2024-01-12',
        'helpful': 15,
        'sentiment': 'positive',
      },
    ];

    if (businessId != null) {
      mockReviews =
          mockReviews.where((r) => r['businessId'] == businessId).toList();
    }

    return mockReviews;
  }

  /// Get reviews for specific provider/business (MOCK)
  static Future<Map<String, dynamic>> getProviderReviews(
      String providerId) async {
    final reviews = await getReviews(businessId: providerId);
    return {
      'reviews': reviews,
      'stats': {
        'totalReviews': reviews.length,
        'averageRating': reviews.isNotEmpty
            ? reviews.map((r) => r['rating'] as int).reduce((a, b) => a + b) /
                reviews.length
            : 0.0,
        'positiveCount': reviews.where((r) => r['rating'] >= 4).length,
      },
    };
  }

  /// Get single review (MOCK)
  static Future<Map<String, dynamic>> getReviewById(String id) async {
    final reviews = await getReviews();
    return reviews.firstWhere(
      (r) => r['id'] == id,
      orElse: () => {},
    );
  }

  /// Submit a review (MOCK)
  static Future<Map<String, dynamic>> submitReview({
    required String businessId,
    required int rating,
    required String title,
    required String content,
    required String userId,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    final newReview = {
      'id': 'review_${DateTime.now().millisecondsSinceEpoch}',
      'businessId': businessId,
      'userId': userId,
      'userName': 'Current User',
      'rating': rating,
      'title': title,
      'content': content,
      'date': DateTime.now().toIso8601String().split('T')[0],
      'helpful': 0,
      'sentiment': rating >= 4 ? 'positive' : 'neutral',
    };

    print('✅ Review submitted (MOCK): $title');
    return newReview;
  }

  /// Mark review as helpful
  static Future<void> markReviewHelpful(String reviewId,
      {bool helpful = true}) async {
    await _makeRequest(
        'POST', '/reviews/$reviewId/helpful', {'helpful': helpful});
  }

  // =============== TOKEN MANAGEMENT ===============

  /// Set auth token
  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// Get auth token
  static Future<String?> getToken() async {
    if (_token != null) return _token;

    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  /// Clear auth token
  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get user role (MOCK)
  static Future<String?> getUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('user_role') ?? 'resident';
      return role;
    } catch (e) {
      return 'resident';
    }
  }

  /// Get user profile (MOCK)
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('user_name') ?? 'Test User';
      final email = prefs.getString('user_email') ?? 'test@example.com';
      final role = prefs.getString('user_role') ?? 'resident';
      return {
        'name': name,
        'email': email,
        'role': role,
        'id': 'mock_user_${email.hashCode}',
      };
    } catch (e) {
      return {'name': 'User', 'email': '', 'role': 'resident'};
    }
  }

  /// Get business data for business owner (MOCK)
  static Future<Map<String, dynamic>> getUserBusiness() async {
    try {
      return {
        'id': 'mock_business_001',
        'name': 'Sample Restaurant',
        'location': 'Jordan, Guimaras',
        'municipality': 'Jordan',
        'type': 'Restaurant',
        'rating': 4.5,
        'totalReviews': 42,
      };
    } catch (e) {
      return {'name': 'Business', 'location': '', 'id': ''};
    }
  }

  /// Get business analytics (MOCK)
  static Future<Map<String, dynamic>> getBusinessAnalytics(
      String businessId) async {
    try {
      return {
        'totalReviews': 42,
        'averageRating': 4.5,
        'positiveCount': 32,
        'negativeCount': 0,
      };
    } catch (e) {
      return {
        'totalReviews': 0,
        'averageRating': 0.0,
        'positiveCount': 0,
        'negativeCount': 0,
      };
    }
  }

  /// Get municipality stats for LGU (MOCK)
  static Future<Map<String, dynamic>> getMunicipalityStats(
      String municipality) async {
    try {
      // Mock data for different municipalities
      final mockStats = {
        'Jordan': {
          'totalBusinesses': 15,
          'totalReviews': 234,
          'averageRating': 4.3,
          'positiveSentiment': 78,
          'tourismScore': 4.6,
        },
        'Nueva Valencia': {
          'totalBusinesses': 12,
          'totalReviews': 189,
          'averageRating': 4.5,
          'positiveSentiment': 82,
          'tourismScore': 4.8,
        },
        'Sibunag': {
          'totalBusinesses': 8,
          'totalReviews': 145,
          'averageRating': 4.1,
          'positiveSentiment': 71,
          'tourismScore': 4.2,
        },
        'San Lorenzo': {
          'totalBusinesses': 10,
          'totalReviews': 167,
          'averageRating': 4.4,
          'positiveSentiment': 79,
          'tourismScore': 4.5,
        },
        'Buenavista': {
          'totalBusinesses': 9,
          'totalReviews': 123,
          'averageRating': 4.2,
          'positiveSentiment': 75,
          'tourismScore': 4.3,
        },
      };

      return mockStats[municipality] ??
          {
            'totalBusinesses': 0,
            'totalReviews': 0,
            'averageRating': 0.0,
            'positiveSentiment': 0,
            'tourismScore': 0.0,
          };
    } catch (e) {
      return {
        'totalBusinesses': 0,
        'totalReviews': 0,
        'averageRating': 0.0,
        'positiveSentiment': 0,
        'tourismScore': 0.0,
      };
    }
  }

  // =============== INTERNAL METHODS ===============

  /// Make HTTP request with auth header
  static Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint,
    dynamic body,
  ) async {
    try {
      final token = await getToken();
      final headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final url = Uri.parse('$baseUrl$endpoint');
      http.Response response;

      switch (method) {
        case 'GET':
          response = await http.get(url, headers: headers);
          break;
        case 'POST':
          response = await http.post(url,
              headers: headers, body: jsonEncode(body ?? {}));
          break;
        case 'PUT':
          response = await http.put(url,
              headers: headers, body: jsonEncode(body ?? {}));
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      return _handleResponse(response);
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  /// Handle API response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        final error = data['error'] ?? data['message'] ?? 'Unknown error';
        throw Exception(error);
      }
    } catch (e) {
      if (e.toString().contains('Exception')) rethrow;
      throw Exception('Failed to parse response: $e');
    }
  }

  /// Validate email format
  static bool _isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Generate authentication token
  static String _generateToken(String email) {
    return 'token_${email.hashCode}_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';
  }
}
