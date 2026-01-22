import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Screens - Clean Authentication System
import 'screens/login_screen_new.dart';
import 'screens/login_form_screen.dart';
import 'screens/signup_screen_clean.dart';
import 'screens/dashboard_screen_new.dart';
import 'screens/admin_dashboard_screen.dart';

// Services
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('⚠️ Firebase initialization error: $e');
  }

  runApp(const InsightEngineApp());
}

class InsightEngineApp extends StatelessWidget {
  const InsightEngineApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Insight Engine',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      ),
      routerConfig: _buildRouter(),
      debugShowCheckedModeBanner: false,
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) async {
        final isLoggedIn = await AuthService.isLoggedIn();
        final user = await AuthService.getCurrentUser();
        final userRole = user?['role'] as String?;

        // If not logged in, redirect to login
        if (!isLoggedIn) {
          if (state.matchedLocation == '/dashboard' ||
              state.matchedLocation == '/admin-dashboard') {
            return '/login';
          }
        }

        // If logged in, check if user is admin
        if (isLoggedIn) {
          // Admin users should go to admin dashboard
          if (userRole == 'admin' && state.matchedLocation == '/dashboard') {
            return '/admin-dashboard';
          }

          // Regular users should go to regular dashboard
          if (userRole != 'admin' &&
              state.matchedLocation == '/admin-dashboard') {
            return '/dashboard';
          }

          // Don't allow logged in users to access login/signup/login-form
          if (state.matchedLocation == '/login' ||
              state.matchedLocation == '/signup' ||
              state.matchedLocation == '/login-form') {
            return userRole == 'admin' ? '/admin-dashboard' : '/dashboard';
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/login-form',
          name: 'login-form',
          builder: (context, state) => const LoginFormScreen(),
        ),
        GoRoute(
          path: '/signup',
          name: 'signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/dashboard',
          name: 'dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/admin-dashboard',
          name: 'admin-dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
      ],
    );
  }
}
