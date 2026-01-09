import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Theme
import 'theme/app_theme.dart';

// Providers
import 'providers/search_provider.dart';
import 'providers/admin_provider.dart';

// Screens
import 'screens/home_screen.dart';
import 'screens/search/lpg_search_screen.dart';
import 'screens/search/upi_search_screen.dart';
import 'screens/search/address_search_screen.dart';
import 'screens/search/employment_search_screen.dart';
import 'screens/search/prefill_search_screen.dart';
import 'screens/search/pan_mobile_search_screen.dart';
import 'screens/search/skip_tracing_search_screen.dart';
import 'screens/search/social_handles_search_screen.dart';
import 'screens/bulk_lookup_screen.dart';
import 'screens/admin/users_list_screen.dart';
import 'screens/admin/user_detail_screen.dart';

/// Flutter KYC Application - Main Entry Point
///
/// This application replicates the Flask-based Skip Tracing Portal
/// with a modern, professional UI design, integrating with the Go backend.
///
/// Features:
/// - 6 Search Features (LPG, UPI, Address, Employment, Prefill, PAN)
/// - Admin User Management with feature data CRUD
/// - Clean architecture with Provider state management
/// - Modern Material 3 design with gradient accents
///
/// API Integration:
/// - All API calls go directly to Go backend at localhost:8080
/// - No Flask proxy needed - Flutter connects to Go directly
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: 'KYCKART - Skip Tracing Portal',
        debugShowCheckedModeBanner: false,

        // Theme configuration
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

        // Initial route
        initialRoute: '/',

        // Route generator for dynamic routes (e.g., /admin/users/123)
        onGenerateRoute: (settings) {
          // Handle /admin/users/{id} route
          final uri = Uri.parse(settings.name ?? '');
          if (uri.pathSegments.length == 3 &&
              uri.pathSegments[0] == 'admin' &&
              uri.pathSegments[1] == 'users') {
            final userId = int.tryParse(uri.pathSegments[2]);
            if (userId != null) {
              return MaterialPageRoute(
                builder: (_) => UserDetailScreen(userId: userId),
                settings: settings,
              );
            }
          }

          // Fallback to named routes
          return null;
        },

        // Named routes
        routes: {
          '/': (context) => const HomeScreen(),

          // Search routes (Flask mobile_*.html equivalents)
          '/search/lpg': (context) => const LpgSearchScreen(),
          '/search/upi': (context) => const UpiSearchScreen(),
          '/search/address': (context) => const AddressSearchScreen(),
          '/search/employment': (context) => const EmploymentSearchScreen(),
          '/search/prefill': (context) => const PrefillSearchScreen(),
          '/search/pan': (context) => const PanMobileSearchScreen(),
          '/search/skip-tracing': (context) => const SkipTracingSearchScreen(),
          '/search/social-handles': (context) =>
              const SocialHandlesSearchScreen(),

          // Bulk processing
          '/bulk': (context) => const BulkLookupScreen(),

          // Admin routes (Flask admin_*.html equivalents)
          '/admin/users': (context) => const UsersListScreen(),
        },
      ),
    );
  }
}
