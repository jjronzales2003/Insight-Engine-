import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Login
  static Future<Map<String, dynamic>> login({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      // Query for user with matching username and email
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {
          'success': false,
          'message': 'User not found. Please check your username and email.',
        };
      }

      final userDoc = querySnapshot.docs.first;
      final userData = userDoc.data();

      // Check password (in production, use proper password hashing)
      if (userData['password'] != password) {
        return {
          'success': false,
          'message': 'Incorrect password. Please try again.',
        };
      }

      // Save user session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', userDoc.id);
      await prefs.setString('username', username);
      await prefs.setString('email', email);
      await prefs.setString('name', userData['name'] ?? '');
      await prefs.setBool('isLoggedIn', true);

      return {
        'success': true,
        'message': 'Login successful',
        'userId': userDoc.id,
        'userData': userData,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Signup
  static Future<Map<String, dynamic>> signup({
    required String name,
    required String username,
    required String phoneNumber,
    required String email,
    required String birthdate,
    required String address,
    required String gender,
    required String password,
  }) async {
    try {
      // Check if username already exists
      final usernameQuery = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (usernameQuery.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'Username already taken. Please choose another.',
        };
      }

      // Check if email already exists
      final emailQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (emailQuery.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'Email already registered. Please use another email.',
        };
      }

      // Create user document
      final userRef = await _firestore.collection('users').add({
        'name': name,
        'username': username,
        'phoneNumber': phoneNumber,
        'email': email,
        'birthdate': birthdate,
        'address': address,
        'gender': gender,
        'password': password, // In production, use proper password hashing
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Account created successfully',
        'userId': userRef.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('isLoggedIn') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get current user data
  static Future<Map<String, String?>> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'userId': prefs.getString('userId'),
        'username': prefs.getString('username'),
        'email': prefs.getString('email'),
        'name': prefs.getString('name'),
      };
    } catch (e) {
      return {};
    }
  }

  // Logout
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      print('Error during logout: $e');
    }
  }
}
