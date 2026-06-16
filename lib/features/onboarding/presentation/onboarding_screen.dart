import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_booking_app/core/constants/app_constants.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "bg_image": "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=2073&auto=format&fit=crop", // Beach/suitcase vibe
      "features": [
        {
          "icon": Icons.domain,
          "color": const Color(0xFF2563EB),
          "bg": const Color(0xFFEFF6FF),
          "title": "Hotel Booking",
          "desc": "Find and book the best hotels at amazing prices."
        },
        {
          "icon": Icons.directions_bus_filled,
          "color": const Color(0xFFEA580C),
          "bg": const Color(0xFFFFF7ED),
          "title": "Bus Booking",
          "desc": "Book bus tickets easily with top operators."
        },
        {
          "icon": Icons.local_taxi,
          "color": const Color(0xFF9333EA),
          "bg": const Color(0xFFFAF5FF),
          "title": "Taxi Booking",
          "desc": "Safe, reliable and affordable taxi services."
        },
        {
          "icon": Icons.park,
          "color": const Color(0xFF16A34A),
          "bg": const Color(0xFFF0FDF4),
          "title": "Holiday Packages",
          "desc": "Explore exciting packages for your perfect vacation."
        }
      ]
    },
    {
      "bg_image": "https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?q=80&w=2070&auto=format&fit=crop", // Mountains
      "features": [
        // Features can be repeated or changed for page 2, keeping same for demo matching the screen
        {
          "icon": Icons.domain,
          "color": const Color(0xFF2563EB),
          "bg": const Color(0xFFEFF6FF),
          "title": "Hotel Booking",
          "desc": "Find and book the best hotels at amazing prices."
        },
        {
          "icon": Icons.directions_bus_filled,
          "color": const Color(0xFFEA580C),
          "bg": const Color(0xFFFFF7ED),
          "title": "Bus Booking",
          "desc": "Book bus tickets easily with top operators."
        },
        {
          "icon": Icons.local_taxi,
          "color": const Color(0xFF9333EA),
          "bg": const Color(0xFFFAF5FF),
          "title": "Taxi Booking",
          "desc": "Safe, reliable and affordable taxi services."
        },
        {
          "icon": Icons.park,
          "color": const Color(0xFF16A34A),
          "bg": const Color(0xFFF0FDF4),
          "title": "Holiday Packages",
          "desc": "Explore exciting packages for your perfect vacation."
        }
      ]
    },
    {
      "bg_image": "https://images.unsplash.com/photo-1504150558240-1bdf2a080a5e?q=80&w=2070&auto=format&fit=crop", // City
      "features": [
        {
          "icon": Icons.domain,
          "color": const Color(0xFF2563EB),
          "bg": const Color(0xFFEFF6FF),
          "title": "Hotel Booking",
          "desc": "Find and book the best hotels at amazing prices."
        },
        {
          "icon": Icons.directions_bus_filled,
          "color": const Color(0xFFEA580C),
          "bg": const Color(0xFFFFF7ED),
          "title": "Bus Booking",
          "desc": "Book bus tickets easily with top operators."
        },
        {
          "icon": Icons.local_taxi,
          "color": const Color(0xFF9333EA),
          "bg": const Color(0xFFFAF5FF),
          "title": "Taxi Booking",
          "desc": "Safe, reliable and affordable taxi services."
        },
        {
          "icon": Icons.park,
          "color": const Color(0xFF16A34A),
          "bg": const Color(0xFFF0FDF4),
          "title": "Holiday Packages",
          "desc": "Explore exciting packages for your perfect vacation."
        }
      ]
    }
  ];

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingCompleteKey, true);
    if (mounted) {
      context.go(AppConstants.dashboardRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image Slider
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: _onboardingData[index]["bg_image"],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: AppColors.primaryDark),
                    errorWidget: (context, url, error) => Container(color: AppColors.primaryDark),
                  ),
                  // Dark gradient overlay for text readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                          Colors.black.withOpacity(0.4),
                        ],
                        stops: const [0.0, 0.4, 1.0],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Top Header Content (Fixed over the pager)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Airplane Logo Placeholder (Using Icon)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryLight, width: 2),
                        ),
                        child: const Icon(Icons.flight_takeoff, color: Colors.white, size: 32),
                      ),
                      
                      // Skip Button
                      OutlinedButton(
                        onPressed: _completeOnboarding,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white54, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Row(
                          children: [
                            Text("Skip", style: TextStyle(color: Colors.white, fontSize: 14)),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward_ios, color: Colors.white, size: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Title Text
                  Text(
                    "TRAVEL\nMANAGEMENT\nSYSTEM",
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Subtitle
                  Text(
                    "Your Journey, Our Priority",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Description
                  SizedBox(
                    width: size.width * 0.7,
                    child: Text(
                      "Explore the world with the best travel deals on hotels, buses, taxis and holiday packages.",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom White Sheet Content
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 32),
                  // Features Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        _onboardingData[_currentPage]["features"].length,
                        (index) {
                          var feature = _onboardingData[_currentPage]["features"][index];
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: feature["bg"],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(feature["icon"], color: feature["color"], size: 28),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    feature["title"],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF1E293B),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    feature["desc"],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingData.length,
                      (index) => _buildIndicator(index == _currentPage),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Next Button / Final Page Actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                    child: _currentPage == _onboardingData.length - 1
                        ? Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: () {
                                    context.push('/signup');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    "Create Free Account",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: OutlinedButton(
                                  onPressed: _completeOnboarding,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primary, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    "Get Started (Guest)",
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  context.push('/login');
                                },
                                child: const Text(
                                  "Already have an account? Login",
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Next",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  ),
);
}

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );
  }
}
