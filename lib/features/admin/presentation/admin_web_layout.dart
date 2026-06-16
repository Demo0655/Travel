import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';

class AdminWebLayout extends ConsumerStatefulWidget {
  final Widget child;

  const AdminWebLayout({Key? key, required this.child}) : super(key: key);

  @override
  ConsumerState<AdminWebLayout> createState() => _AdminWebLayoutState();
}

class _AdminWebLayoutState extends ConsumerState<AdminWebLayout> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboard', 'icon': Icons.dashboard, 'route': '/admin-dashboard'},
    {'title': 'Customers', 'icon': Icons.people, 'route': '/admin-customers'},
    {'title': 'Partners', 'icon': Icons.handshake, 'route': '/admin-partners'},
    {'title': 'Bookings', 'icon': Icons.book_online, 'route': '/admin-bookings'},
    {'title': 'Packages', 'icon': Icons.flight_takeoff, 'route': '/admin-packages'},
    {'title': 'Wallet', 'icon': Icons.account_balance_wallet, 'route': '/admin-wallet'},
    {'title': 'Commissions', 'icon': Icons.trending_up, 'route': '/admin-commissions'},
    {'title': 'Reports', 'icon': Icons.bar_chart, 'route': '/admin-reports'},
    {'title': 'Notifications', 'icon': Icons.notifications, 'route': '/notifications'},
    {'title': 'CMS', 'icon': Icons.settings_system_daydream, 'route': '/admin-cms'},
    {'title': 'Settings', 'icon': Icons.settings, 'route': '/settings'},
    {'title': 'Profile', 'icon': Icons.person, 'route': '/profile'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: const Color(0xFF0F172A),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.shield, color: Colors.purple, size: 28),
                      SizedBox(width: 12),
                      Text('Admin Portal', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      final item = _menuItems[index];
                      final isSelected = _selectedIndex == index;
                      return ListTile(
                        leading: Icon(item['icon'], color: isSelected ? Colors.purple : Colors.white70),
                        title: Text(item['title'], style: TextStyle(color: isSelected ? Colors.purple : Colors.white70)),
                        selected: isSelected,
                        selectedTileColor: Colors.purple.withValues(alpha: 0.1),
                        onTap: () {
                          setState(() => _selectedIndex = index);
                          if (item['route'] == '/admin-dashboard') {
                            context.go('/admin-dashboard');
                          }
                        },
                      );
                    },
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
                  onTap: () async {
                    await AuthService.signOut();
                    if (context.mounted) context.go('/web-portal');
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          
          // Main Content Area
          Expanded(
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
