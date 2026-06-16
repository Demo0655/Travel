import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_booking_app/core/constants/app_constants.dart';
import 'package:travel_booking_app/features/splash/presentation/splash_screen.dart';
import 'package:travel_booking_app/features/web_portal/presentation/web_landing_page.dart';
import 'package:travel_booking_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:travel_booking_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:travel_booking_app/features/agent/presentation/agent_dashboard_screen.dart';
import 'package:travel_booking_app/features/agent/presentation/agent_web_layout.dart';
import 'package:travel_booking_app/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:travel_booking_app/features/admin/presentation/admin_web_layout.dart';
import 'package:travel_booking_app/features/super_admin/presentation/super_admin_dashboard_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/login_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/customer_login_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/partner_login_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/admin_login_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/signup_screen.dart';
import 'package:travel_booking_app/features/auth/presentation/otp_screen.dart';
import 'package:travel_booking_app/features/hotels/presentation/hotel_listing_screen.dart';
import 'package:travel_booking_app/features/hotels/presentation/hotel_details_screen.dart';
import 'package:travel_booking_app/features/bus/presentation/bus_booking_screen.dart';
import 'package:travel_booking_app/features/bus/presentation/seat_selection_screen.dart';
import 'package:travel_booking_app/features/taxi/presentation/taxi_booking_screen.dart';
import 'package:travel_booking_app/features/packages/presentation/holiday_packages_screen.dart';
import 'package:travel_booking_app/features/bookings/presentation/my_bookings_screen.dart';
import 'package:travel_booking_app/features/bookings/presentation/invoice_screen.dart';
import 'package:travel_booking_app/features/wallet/presentation/wallet_screen.dart';
import 'package:travel_booking_app/features/payment/presentation/payment_screen.dart';
import 'package:travel_booking_app/features/payment/presentation/booking_confirmed_screen.dart';
import 'package:travel_booking_app/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_booking_app/features/support/presentation/support_screen.dart';
import 'package:travel_booking_app/features/profile/presentation/profile_screen.dart';
import 'package:travel_booking_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:travel_booking_app/features/profile/presentation/add_address_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/core/providers/auth_provider.dart';

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(userRoleProvider, (_, __) => notifyListeners());
  }
}

final routerNotifierProvider = Provider((ref) => RouterNotifier(ref));

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    refreshListenable: notifier,
    initialLocation: kIsWeb ? '/web-portal' : AppConstants.splashRoute,
    redirect: (context, state) {
      final authAsyncValue = ref.read(authStateProvider);
      final currentPath = state.matchedLocation;

      // CRITICAL: While auth state is still loading, don't redirect at all.
      // This prevents logged-in users from being kicked to /web-portal on browser refresh.
      if (authAsyncValue.isLoading) return null;

      final isLoggedIn = authAsyncValue.value != null;
      final role = ref.read(userRoleProvider);

      // Guest restrictions on protected routes
      final isProtectedRoute = currentPath.startsWith('/bookings') ||
          currentPath.startsWith('/wallet') ||
          currentPath.startsWith('/profile') ||
          currentPath.startsWith('/agent') ||
          currentPath.startsWith('/admin') ||
          currentPath.startsWith('/super-admin') ||
          currentPath == '/invoice' ||
          currentPath == '/dashboard';

      final authPages = [
        '/login',
        '/customer-login',
        '/partner-login',
        '/admin-login',
        '/signup',
        '/otp'
      ];
      final isAuthPage = authPages.contains(currentPath);

      // Not logged in and trying to access a protected route
      if (!isLoggedIn && isProtectedRoute) {
        return '/web-portal';
      }

      // Logged in with a resolved role
      if (isLoggedIn && role != null) {
        // Redirect away from auth pages and the portal selector
        if (isAuthPage || currentPath == '/web-portal' || currentPath == '/') {
          if (role == 'customer') return '/dashboard';
          if (role == 'agent') return '/partner/dashboard';
          if (role == 'admin' || role == 'super_admin') return '/admin-dashboard';
        }

        // Prevent cross-role access
        if (role == 'customer') {
          if (currentPath.startsWith('/agent') ||
              currentPath.startsWith('/admin') ||
              currentPath.startsWith('/super-admin')) {
            return '/dashboard';
          }
        } else if (role == 'agent') {
          if (currentPath.startsWith('/admin') ||
              currentPath.startsWith('/super-admin') ||
              currentPath == '/dashboard') {
            return '/partner/dashboard';
          }
        } else if (role == 'admin') {
          if (currentPath.startsWith('/super-admin') ||
              currentPath == '/dashboard' ||
              currentPath.startsWith('/agent')) {
            return '/admin-dashboard';
          }
        } else if (role == 'super_admin') {
          if (currentPath == '/dashboard' || currentPath.startsWith('/agent')) {
            return '/admin-dashboard';
          }
        }
      }

      return null; // Allow navigation
    },
    routes: [
    GoRoute(
      path: AppConstants.splashRoute,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/web-portal',
        builder: (context, state) => const WebLandingPage(),
      ),
      GoRoute(
      path: AppConstants.onboardingRoute,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppConstants.dashboardRoute,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/partner/dashboard',
      builder: (context, state) => kIsWeb 
          ? const AgentWebLayout(child: AgentDashboardScreen()) 
          : const AgentDashboardScreen(),
    ),
    GoRoute(
      path: '/admin-dashboard',
      builder: (context, state) => kIsWeb 
          ? const AdminWebLayout(child: AdminDashboardScreen()) 
          : const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/super-admin-dashboard',
      builder: (context, state) => const SuperAdminDashboardScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/customer-login',
      builder: (context, state) => const CustomerLoginScreen(),
    ),
    GoRoute(
      path: '/partner-login',
      builder: (context, state) => const PartnerLoginScreen(),
    ),
    GoRoute(
      path: '/admin-login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) => const OtpScreen(),
    ),
    GoRoute(
      path: '/hotels',
      builder: (context, state) => const HotelListingScreen(),
    ),
    GoRoute(
      path: '/hotel-details',
      builder: (context, state) => HotelDetailsScreen(hotel: state.extra as Map<String, dynamic>?),
    ),
    GoRoute(
      path: '/bus',
      builder: (context, state) => const BusBookingScreen(),
    ),
    GoRoute(
      path: '/seat-selection',
      builder: (context, state) => SeatSelectionScreen(bus: state.extra as Map<String, dynamic>?),
    ),
    GoRoute(
      path: '/taxi',
      builder: (context, state) => const TaxiBookingScreen(),
    ),
    GoRoute(
      path: '/packages',
      builder: (context, state) => const HolidayPackagesScreen(),
    ),
    GoRoute(
      path: '/bookings',
      builder: (context, state) => const MyBookingsScreen(),
    ),
    GoRoute(
      path: '/invoice',
      builder: (context, state) => InvoiceScreen(booking: state.extra as Map<String, dynamic>?),
    ),
    GoRoute(
      path: '/wallet',
      builder: (context, state) => const WalletScreen(),
    ),
    GoRoute(
      path: '/payment',
      builder: (context, state) => const PaymentScreen(),
    ),
    GoRoute(
      path: '/booking-confirmed',
      builder: (context, state) => const BookingConfirmedScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/support',
      builder: (context, state) => const SupportScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/add-address',
      builder: (context, state) => const AddAddressScreen(),
    ),
  ],
);
});
