import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_booking_app/core/constants/app_constants.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndRoute();
  }

  Future<void> _checkAuthAndRoute() async {
    // Small delay for branding visibility
    await Future.delayed(const Duration(milliseconds: 800));

    final User? user = FirebaseAuth.instance.currentUser;
    final prefs = await SharedPreferences.getInstance();
    final bool hasSeenOnboarding = prefs.getBool(AppConstants.onboardingCompleteKey) ?? false;

    if (!mounted) return;

    if (user != null) {
      // Fetch role from Firestore
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final role = doc.data()?['role'] as String? ?? 'customer';
          if (!mounted) return;
          
          if (role == 'admin' || role == 'super_admin') {
            context.go('/admin-dashboard');
          } else if (role == 'agent') {
            context.go('/partner/dashboard');
          } else {
            context.go(AppConstants.dashboardRoute);
          }
        } else {
          // Fallback if users doc doesn't exist
          context.go(AppConstants.dashboardRoute);
        }
      } catch (e) {
        debugPrint('Error resolving role: $e');
        if (mounted) context.go(AppConstants.dashboardRoute);
      }
    } else {
      // Guest flow
      if (kIsWeb) {
        // On web, always send guests to the portal selection page
        context.go('/web-portal');
      } else if (!hasSeenOnboarding) {
        context.go(AppConstants.onboardingRoute);
      } else {
        context.go(AppConstants.dashboardRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flight_takeoff, size: 64, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Travel Booking',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
