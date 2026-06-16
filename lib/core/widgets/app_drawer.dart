import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_booking_app/features/profile/data/providers/customer_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = AuthService.isLoggedIn;
    final customerAsync = ref.watch(customerProvider);
    final customer = customerAsync.value;

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A2341), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: isLoggedIn
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: ClipOval(
                              child: customer?.profilePhoto != null && customer!.profilePhoto.isNotEmpty
                                  ? CachedNetworkImage(imageUrl: customer.profilePhoto, fit: BoxFit.cover)
                                  : Container(
                                      color: Colors.white.withOpacity(0.2),
                                      child: const Icon(Icons.person, color: Colors.white, size: 40),
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(color: Color(0xFF16A34A), shape: BoxShape.circle),
                              child: const Icon(Icons.check, color: Colors.white, size: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        customer?.fullName.isNotEmpty == true ? customer!.fullName : 'User',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customer?.email.isNotEmpty == true ? customer!.email : (customer?.mobileNumber ?? ''),
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      // Profile completion bar
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (customer?.profileCompletion ?? 0) / 100,
                                backgroundColor: Colors.white.withOpacity(0.2),
                                color: const Color(0xFF4ADE80),
                                minHeight: 5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('${customer?.profileCompletion ?? 0}%', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text('Profile Completion', style: TextStyle(color: Colors.white60, fontSize: 10)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_outline, color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 14),
                      const Text('Guest User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          context.push('/login');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Login / Sign Up', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 8),
                _buildItem(context, Icons.home_outlined, 'Home', () { Navigator.pop(context); }),
                _buildItem(context, Icons.domain, 'Hotel Booking', () { Navigator.pop(context); context.push('/hotels'); }),
                _buildItem(context, Icons.directions_bus_outlined, 'Bus Booking', () { Navigator.pop(context); context.push('/bus'); }),
                _buildItem(context, Icons.local_taxi_outlined, 'Taxi Booking', () { Navigator.pop(context); context.push('/taxi'); }),
                _buildItem(context, Icons.beach_access_outlined, 'Holiday Packages', () { Navigator.pop(context); context.push('/packages'); }),
                const Divider(color: Color(0xFFF1F5F9), indent: 16, endIndent: 16),
                if (isLoggedIn) ...[
                  _buildItem(context, Icons.work_outline, 'My Bookings', () { Navigator.pop(context); context.push('/bookings'); }),
                  _buildItem(context, Icons.account_balance_wallet_outlined, 'Wallet', () { Navigator.pop(context); context.push('/wallet'); }),
                  _buildItem(context, Icons.receipt_long_outlined, 'Invoices', () { Navigator.pop(context); context.push('/bookings'); }),
                  _buildItem(context, Icons.notifications_none, 'Notifications', () { Navigator.pop(context); context.push('/notifications'); }),
                  const Divider(color: Color(0xFFF1F5F9), indent: 16, endIndent: 16),
                ],
                _buildItem(context, Icons.local_offer_outlined, 'Offers', () { Navigator.pop(context); }),
                _buildItem(context, Icons.support_agent_outlined, 'Support Center', () { Navigator.pop(context); context.push('/support'); }),
                _buildItem(context, Icons.card_giftcard_outlined, 'Refer & Earn', () { Navigator.pop(context); }),
                _buildItem(context, Icons.info_outline, 'About Us', () { Navigator.pop(context); }),
                _buildItem(context, Icons.contact_phone_outlined, 'Contact Us', () { Navigator.pop(context); }),
                const Divider(color: Color(0xFFF1F5F9), indent: 16, endIndent: 16),
                _buildItem(context, Icons.privacy_tip_outlined, 'Privacy Policy', () { Navigator.pop(context); }),
                _buildItem(context, Icons.description_outlined, 'Terms & Conditions', () { Navigator.pop(context); }),
                _buildItem(context, Icons.settings_outlined, 'Settings', () { Navigator.pop(context); }),
                if (isLoggedIn)
                  _buildItem(context, Icons.power_settings_new, 'Logout', () async {
                    Navigator.pop(context);
                    showCupertinoDialog(
                      context: context,
                      builder: (_) => CupertinoAlertDialog(
                        title: const Text('Logout'),
                        content: const Text('Are you sure you want to logout?'),
                        actions: [
                          CupertinoDialogAction(
                            isDefaultAction: true,
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          CupertinoDialogAction(
                            isDestructiveAction: true,
                            onPressed: () async {
                              Navigator.pop(context);
                              await AuthService.signOut();
                              if (context.mounted) context.go('/web-portal');
                            },
                            child: const Text('Logout'),
                          ),
                        ],
                      ),
                    );
                  }, color: Colors.red),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color color = const Color(0xFF1E293B)}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color, size: 22),
      title: Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500)),
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
    );
  }
}
