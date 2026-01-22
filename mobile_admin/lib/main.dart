import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Screens - Admin Only
import 'screens/admin_login_screen.dart';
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

  runApp(const InsightEngineAdminApp());
}

class InsightEngineAdminApp extends StatelessWidget {
  const InsightEngineAdminApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Insight Engine - Admin',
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
      initialLocation: '/admin-login',
      redirect: (context, state) async {
        final isLoggedIn = await AuthService.isLoggedIn();
        final user = await AuthService.getCurrentUser();
        final userRole = user?['role'] as String?;

        // Admin app only - check for admin login
        if (!isLoggedIn && state.matchedLocation != '/admin-login') {
          return '/admin-login';
        }

        // Only allow admin users
        if (isLoggedIn && userRole != 'admin') {
          await AuthService.logout();
          return '/admin-login';
        }

        // Don't allow logged in admins to see login screen
        if (isLoggedIn &&
            userRole == 'admin' &&
            state.matchedLocation == '/admin-login') {
          return '/admin-dashboard';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/admin-login',
          name: 'admin-login',
          builder: (context, state) => const AdminLoginScreen(),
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
