import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/glass_panel.dart';
import 'package:travel_booking_app/core/widgets/animations/hover_scale.dart';
import 'package:travel_booking_app/core/widgets/animations/fade_in_slide.dart';

class WebLandingPage extends StatelessWidget {
  const WebLandingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Image with Parallax-like positioning
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?q=80&w=2070&auto=format&fit=crop',
              fit: BoxFit.cover,
            ),
          ),
          // Dark Gradient Overlay for text readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          
          Column(
            children: [
              // Top Header Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.travel_explore, color: AppColors.primary, size: 36),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('Travel Management System', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                            Text('Explore the World, Manage with Ease', style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.headset_mic, color: AppColors.primary, size: 28),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('24/7 Support', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                            Text('We are here to help', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          ],
                        ),
                        const SizedBox(width: 32),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300, width: 1.5),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.language, size: 18, color: Color(0xFF1E293B)),
                              SizedBox(width: 8),
                              Text('English', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                              SizedBox(width: 4),
                              Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF1E293B)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Main Content Area
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 80),
                      // Hero Text
                      FadeInSlide(
                        duration: const Duration(milliseconds: 1000),
                        child: Column(
                          children: [
                            const Text('Welcome to', style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w400)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('Travel ', style: TextStyle(fontSize: 56, color: Colors.white, fontWeight: FontWeight.bold)),
                                Text('Management', style: TextStyle(fontSize: 56, color: Colors.lightBlueAccent.shade200, fontWeight: FontWeight.bold)),
                                const Text(' System', style: TextStyle(fontSize: 56, color: Colors.white, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 16),
                                const Icon(Icons.flight_takeoff, color: Colors.lightBlueAccent, size: 48),
                              ],
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Explore the world with ease and manage your travel business\nefficiently with our all-in-one solution.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18, color: Colors.white70, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Portal Cards Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FadeInSlide(
                            delay: const Duration(milliseconds: 200),
                            child: HoverScale(
                              child: _buildGlassPortalCard(
                                context,
                                title: 'Customer Portal',
                                description: 'Book hotels, buses, taxis, holiday packages and manage your bookings with ease.',
                                icon: Icons.person,
                                iconColor: Colors.blue.shade600,
                                buttonText: 'Login as Customer',
                                buttonColor: Colors.blue.shade600,
                                footerText: 'New here? Create Account',
                                route: '/customer-login',
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                          FadeInSlide(
                            delay: const Duration(milliseconds: 400),
                            child: HoverScale(
                              child: _buildGlassPortalCard(
                                context,
                                title: 'Partner Portal',
                                description: 'Manage your customers, bookings, earn commissions and grow your business.',
                                icon: Icons.handshake,
                                iconColor: Colors.orange.shade600,
                                buttonText: 'Login as Partner',
                                buttonColor: Colors.orange.shade600,
                                footerText: 'New Partner? Register Now',
                                route: '/partner-login',
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                          FadeInSlide(
                            delay: const Duration(milliseconds: 600),
                            child: HoverScale(
                              child: _buildGlassPortalCard(
                                context,
                                title: 'Admin Portal',
                                description: 'Manage users, bookings, reports and overall system operations with powerful tools.',
                                icon: Icons.admin_panel_settings,
                                iconColor: Colors.purple.shade600,
                                buttonText: 'Login as Admin',
                                buttonColor: Colors.purple.shade600,
                                footerText: 'Secure Admin Access Only',
                                route: '/admin-login',
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 100),
                      
                      // Bottom Features Banner
                      FadeInSlide(
                        delay: const Duration(milliseconds: 800),
                        child: GlassPanel(
                          opacity: 0.85,
                          blur: 20,
                          borderRadius: BorderRadius.circular(20),
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 40),
                          child: SizedBox(
                            width: 1100,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildFeatureItem(Icons.verified_user, Colors.blue, 'Secure & Reliable', 'Enterprise-grade security\nto protect your data\nand transactions.'),
                                _buildFeatureItem(Icons.local_offer, Colors.green, 'Best Travel Deals', 'Access the best offers\nand exclusive deals\nworldwide.'),
                                _buildFeatureItem(Icons.support_agent, Colors.orange, '24/7 Customer Support', 'Our support team is always\navailable to assist you\nanytime, anywhere.'),
                                _buildFeatureItem(Icons.trending_up, Colors.purple, 'Smart Management', 'Powerful tools and analytics\nto grow and manage your\nbusiness efficiently.'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassPortalCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required String buttonText,
    required Color buttonColor,
    required String footerText,
    required String route,
  }) {
    return GlassPanel(
      opacity: 0.75,
      blur: 20,
      padding: const EdgeInsets.all(40),
      child: SizedBox(
        width: 320,
        height: 380,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
            const SizedBox(height: 16),
            Expanded(
              child: Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Color(0xFF334155), height: 1.5, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  context.push(route);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                  elevation: 8,
                  shadowColor: buttonColor.withValues(alpha: 0.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(buttonText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(footerText, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, Color color, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
            const SizedBox(height: 6),
            Text(desc, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.5)),
          ],
        ),
      ],
    );
  }
}
