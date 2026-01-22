import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/business_list_screen.dart';
import 'screens/business_detail_screen.dart';
import 'screens/review_list_screen.dart';
import 'screens/submit_review_screen.dart';
import 'screens/analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  runApp(const InsightEngineUserApp());
}

class InsightEngineUserApp extends StatelessWidget {
  const InsightEngineUserApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Insight Engine - Guimaras',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      routerConfig: _router,
    );
  }
}

// GoRouter configuration
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/businesses',
      builder: (context, state) {
        final category = state.uri.queryParameters['category'];
        return BusinessListScreen(category: category);
      },
    ),
    GoRoute(
      path: '/business/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return BusinessDetailScreen(businessId: id);
      },
    ),
    GoRoute(
      path: '/reviews',
      builder: (context, state) {
        final businessId = state.uri.queryParameters['businessId'];
        return ReviewListScreen(businessId: businessId);
      },
    ),
    GoRoute(
      path: '/submit-review/:businessId',
      builder: (context, state) {
        final businessId = state.pathParameters['businessId']!;
        final businessName = state.uri.queryParameters['businessName'] ?? '';
        return SubmitReviewScreen(
          businessId: businessId,
          businessName: businessName,
        );
      },
    ),
    GoRoute(
      path: '/analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
  ],
);
