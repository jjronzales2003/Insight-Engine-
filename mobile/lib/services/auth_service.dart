import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Using mock authentication - no backend API required
  // Stores user data in SharedPreferences locally

  static String? _token;
  static Map<String, dynamic>? _currentUser;

  // =============== AUTHENTICATION ===============

  /// Register a new user (mock - local storage)
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      // Validate input
      if (fullName.isEmpty ||
          email.isEmpty ||
          password.isEmpty ||
          role.isEmpty) {
        throw Exception('All fields are required');
      }

      fullName = fullName.trim();
      email = email.trim().toLowerCase();

      // Validate email format
      if (!_isValidEmail(email)) {
        throw Exception('Invalid email format');
      }

      // Validate password
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }

      // Validate role
      final validRoles = ['resident', 'tourist', 'admin'];
      if (!validRoles.contains(role)) {
        throw Exception('Invalid role selected');
      }

      // Create mock user
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      final mockUser = {
        '_id': userId,
        'fullName': fullName,
        'email': email,
        'role': role,
      };

      // Generate mock token
      final mockToken = 'token_$userId';

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', mockToken);
      await prefs.setString('user_id', userId);
      await prefs.setString('user_name', fullName);
      await prefs.setString('user_email', email);
      await prefs.setString('user_role', role);
      await prefs.setString('user_password', password);

      await setToken(mockToken);
      _currentUser = mockUser;

      print('✅ Registration successful - User: $userId');
      return {
        'success': true,
        'user': mockUser,
        'token': mockToken,
      };
    } catch (e) {
      print('❌ Registration error: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Login user (mock - local storage)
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

      // Check for test admin account
      if (email == 'admin@insight.com' && password == 'admin123') {
        final userId = 'admin_user';
        final fullName = 'Admin Officer';
        final role = 'admin';
        final mockToken = 'token_admin_user';
        final mockUser = {
          '_id': userId,
          'fullName': fullName,
          'email': email,
          'role': role,
        };

        // Save admin session
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', mockToken);
        await prefs.setString('user_id', userId);
        await prefs.setString('user_name', fullName);
        await prefs.setString('user_email', email);
        await prefs.setString('user_role', role);
        await prefs.setString('user_password', password);

        await setToken(mockToken);
        _currentUser = mockUser;

        print('✅ Admin login successful - User: $userId');
        return {
          'success': true,
          'user': mockUser,
          'token': mockToken,
        };
      }

      // Check local storage for user
      final prefs = await SharedPreferences.getInstance();
      final storedEmail = prefs.getString('user_email');
      final storedPassword = prefs.getString('user_password');

      if (storedEmail == email && storedPassword == password) {
        // User found - restore from local storage
        final userId = prefs.getString('user_id') ??
            'user_${DateTime.now().millisecondsSinceEpoch}';
        final fullName = prefs.getString('user_name') ?? 'User';
        final role = prefs.getString('user_role') ?? 'resident';

        final mockToken = 'token_$userId';
        final mockUser = {
          '_id': userId,
          'fullName': fullName,
          'email': email,
          'role': role,
        };

        await setToken(mockToken);
        _currentUser = mockUser;

        print('✅ Login successful - User: $userId, Role: $role');
        return {
          'success': true,
          'user': mockUser,
          'token': mockToken,
        };
      }

      // User not found - for first-time login, create an account
      throw Exception('Invalid email or password. Please sign up first.');
    } catch (e) {
      print('❌ Login error: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      await clearToken();
      _currentUser = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      print('✅ Logout successful');
    } catch (e) {
      print('❌ Logout error: $e');
    }
  }

  /// Get current user
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      final userName = prefs.getString('user_name');
      final userEmail = prefs.getString('user_email');
      final userRole = prefs.getString('user_role');

      if (userId != null) {
        _currentUser = {
          '_id': userId,
          'fullName': userName,
          'email': userEmail,
          'role': userRole,
        };
        return _currentUser;
      }
      return null;
    } catch (e) {
      return null;
    }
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

  // =============== VALIDATION HELPERS ===============

  /// Validate email format
  static bool _isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  // =============== PROVIDERS/BUSINESSES (MOCK) ===============

  /// Get all providers/businesses (mock - using local data)
  static Future<List<dynamic>> getProviders({
    String? municipality,
    String? type,
  }) async {
    try {
      // Return mock data
      final mockProviders = [
        {
          '_id': '1',
          'name': 'Alubihod Cove Resort',
          'type': 'Resort',
          'municipality': 'Nueva Valencia',
        },
        {
          '_id': '2',
          'name': 'Raymen Beach Resort',
          'type': 'Beach Resort',
          'municipality': 'Guimaras',
        },
        {
          '_id': '3',
          'name': 'Tatlong Pulo Island',
          'type': 'Beach',
          'municipality': 'Sinapsapan',
        },
      ];

      List<dynamic> providers = mockProviders;

      if (municipality != null && municipality.isNotEmpty) {
        providers = providers
            .where((p) => p['municipality']
                .toString()
                .toLowerCase()
                .contains(municipality.toLowerCase()))
            .toList();
      }

      if (type != null && type.isNotEmpty) {
        providers = providers
            .where((p) =>
                p['type'].toString().toLowerCase().contains(type.toLowerCase()))
            .toList();
      }

      return providers;
    } catch (e) {
      print('❌ Get providers error: $e');
      return [];
    }
  }

  /// Get provider by ID (mock)
  static Future<Map<String, dynamic>?> getProviderById(String id) async {
    try {
      final mockProviders = {
        '1': {
          '_id': '1',
          'name': 'Alubihod Cove Resort',
          'type': 'Resort',
          'municipality': 'Nueva Valencia',
          'description': 'Beautiful beach resort in Guimaras',
        },
        '2': {
          '_id': '2',
          'name': 'Raymen Beach Resort',
          'type': 'Beach Resort',
          'municipality': 'Guimaras',
          'description': 'Scenic beach with water activities',
        },
      };

      return mockProviders[id];
    } catch (e) {
      print('❌ Get provider error: $e');
      return null;
    }
  }

  // =============== REVIEWS (MOCK) ===============

  /// Get reviews for a provider (mock)
  static Future<List<dynamic>> getReviews(String businessId) async {
    try {
      final mockReviews = [
        {
          '_id': 'r1',
          'businessId': businessId,
          'rating': 5,
          'title': 'Great experience!',
          'content': 'Amazing place, highly recommended',
          'author': 'John Doe',
        },
        {
          '_id': 'r2',
          'businessId': businessId,
          'rating': 4,
          'title': 'Good value',
          'content': 'Nice place, good for families',
          'author': 'Jane Smith',
        },
      ];

      return mockReviews;
    } catch (e) {
      print('❌ Get reviews error: $e');
      return [];
    }
  }

  /// Submit a review (mock)
  static Future<bool> submitReview({
    required String businessId,
    required int rating,
    required String title,
    required String content,
  }) async {
    try {
      final token = await getToken();
      if (token == null) throw Exception('Not authenticated');

      print('✅ Review submitted successfully (mock)');
      return true;
    } catch (e) {
      print('❌ Submit review error: $e');
      return false;
    }
  }

  // =============== ANALYTICS (MOCK) ===============

  /// Get user analytics (mock)
  static Future<Map<String, dynamic>?> getUserAnalytics() async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final mockAnalytics = {
        'reviewsPosted': 12,
        'businessesVisited': 8,
        'helpfulVotes': 45,
        'averageRating': 4.5,
      };

      return mockAnalytics;
    } catch (e) {
      print('❌ Get analytics error: $e');
      return null;
    }
  }
}
