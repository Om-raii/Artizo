import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'theme/app_theme.dart';

// Screen imports
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/profile_edit_screen.dart';
import 'screens/user_profile_screen.dart';
import 'screens/provider_dashboard_screen.dart';
import 'screens/service_management_screen.dart';
import 'screens/service_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/messaging_screen.dart';
import 'screens/ratings_screen.dart';
import 'screens/portfolio_screen.dart';
import 'screens/complaint_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/verify_otp_screen.dart';
import 'screens/reset_password_screen.dart';


import 'models/user_model.dart';
import 'models/service_model.dart';

void main() {
  runApp(const ProviderScope(child: ArtizoApp()));
}

class ArtizoApp extends StatelessWidget {
  const ArtizoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dummy data for routes that need parameters
    final dummyUser = UserModel(
      id: '0',
      name: 'Guest',
      email: 'guest@example.com',
      role: 'guest',
      availableRoles: ['guest'],
    );
    final dummyService = Service(
      id: '0',
      providerId: '0',
      providerName: 'Guest Provider',
      title: 'Demo Service',
      category: 'Other',
      description: 'Demo description',
      price: 0,
    );

    final GoRouter _router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
        GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
        GoRoute(path: '/admin-dashboard', builder: (context, state) => const AdminDashboardScreen()),
        GoRoute(path: '/profile-edit', builder: (context, state) => const ProfileEditScreen()),
        GoRoute(path: '/user-profile', builder: (context, state) => const UserProfileScreen()),
        GoRoute(path: '/provider-dashboard', builder: (context, state) => const ProviderDashboardScreen()),
        GoRoute(path: '/service-management', builder: (context, state) => const ServiceManagementScreen()),
        GoRoute(path: '/service-details', builder: (context, state) => const ServiceDetailsScreen()),
        GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
        GoRoute(
          path: '/verify-otp',
          builder: (context, state) => VerifyOtpScreen(email: state.extra as String? ?? ''),
        ),
        GoRoute(
          path: '/reset-password',
          builder: (context, state) => ResetPasswordScreen(email: state.extra as String? ?? ''),
        ),
        // Parameterised routes
        GoRoute(
          path: '/search',
          builder: (context, state) => SearchScreen(user: dummyUser),
        ),
        GoRoute(
          path: '/booking',
          builder: (context, state) => BookingScreen(
            service: state.extra as Service? ?? dummyService,
          ),
        ),
        GoRoute(path: '/messaging', builder: (context, state) => const MessagingScreen()),
        GoRoute(path: '/ratings', builder: (context, state) => const RatingsScreen()),
        GoRoute(path: '/portfolio', builder: (context, state) => const PortfolioScreen()),
        GoRoute(path: '/complaint', builder: (context, state) => const ComplaintScreen()),
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Artizo',
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
