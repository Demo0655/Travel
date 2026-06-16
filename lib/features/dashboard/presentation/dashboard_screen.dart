import 'package:flutter/material.dart';
import 'dart:ui' as dart_ui;
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/login_required_sheet.dart';
import 'package:travel_booking_app/core/widgets/app_drawer.dart';
import 'package:travel_booking_app/features/home/presentation/home_screen.dart';
import 'package:travel_booking_app/features/bookings/presentation/my_bookings_screen.dart';
import 'package:travel_booking_app/features/support/presentation/support_screen.dart';
import 'package:travel_booking_app/features/profile/presentation/profile_screen.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Offers', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: const Center(
        child: Text('Offers Screen Placeholder'),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _isLoggedIn = false;

  late List<Widget> _guestPages;
  late List<Widget> _loggedInPages;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = AuthService.isLoggedIn;
    _initPages();
    
    // Listen for auth changes to dynamically update dashboard
    AuthService.authStateChanges.listen((user) {
      if (mounted) {
        setState(() {
          _isLoggedIn = user != null;
          // Reset to home when auth state changes to prevent index out of bounds
          _currentIndex = 0;
        });
      }
    });
  }

  void _initPages() {
    _guestPages = [
      const HomeScreen(),
      const OffersScreen(),
      const SupportScreen(),
      // Profile is just a placeholder, as tapping it will show the bottom sheet
      const Scaffold(), 
    ];

    _loggedInPages = [
      const HomeScreen(),
      const MyBookingsScreen(),
      const OffersScreen(),
      const SupportScreen(),
      const ProfileScreen(),
    ];
  }

  void _onGuestItemTapped(int index) {
    if (index == 3) { // Profile tapped in Guest mode
      LoginRequiredSheet.show(context, message: 'Please login or create an account to view your profile.');
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  void _onLoggedInItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      body: IndexedStack(
        index: _currentIndex,
        children: _isLoggedIn ? _loggedInPages : _guestPages,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: dart_ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: _isLoggedIn ? _onLoggedInItemTapped : _onGuestItemTapped,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  selectedItemColor: AppColors.primary,
                  unselectedItemColor: Colors.grey.shade500,
                  selectedFontSize: 12,
                  unselectedFontSize: 11,
                  elevation: 0,
                  selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  items: _isLoggedIn
                      ? const [
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.home_filled, size: 26)),
                            label: 'Home',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.work_outline, size: 26)),
                            label: 'Bookings',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.local_offer_outlined, size: 26)),
                            label: 'Offers',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.support_agent_outlined, size: 26)),
                            label: 'Support',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.person_outline, size: 26)),
                            label: 'Profile',
                          ),
                        ]
                      : const [
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.home_filled, size: 26)),
                            label: 'Home',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.local_offer_outlined, size: 26)),
                            label: 'Offers',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.support_agent_outlined, size: 26)),
                            label: 'Support',
                          ),
                          BottomNavigationBarItem(
                            icon: Padding(padding: EdgeInsets.only(bottom: 6), child: Icon(Icons.person_outline, size: 26)),
                            label: 'Profile',
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
