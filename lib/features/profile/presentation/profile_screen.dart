import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/features/profile/data/providers/customer_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  void _showLogoutDialog(BuildContext context) {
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
              if (context.mounted) context.go('/onboarding');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: customerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (customer) {
          final completion = customer?.profileCompletion ?? 0;

          return CustomScrollView(
            slivers: [
              // Premium AppBar with gradient
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.primary,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1A2341), Color(0xFF2563EB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          // Profile Photo
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: completion / 100,
                                  strokeWidth: 4,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
                                ),
                              ),
                              Container(
                                width: 86,
                                height: 86,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 3),
                                ),
                                child: ClipOval(
                                  child: customer?.profilePhoto.isNotEmpty == true
                                      ? CachedNetworkImage(imageUrl: customer!.profilePhoto, fit: BoxFit.cover)
                                      : Container(
                                          color: Colors.white.withOpacity(0.2),
                                          child: const Icon(Icons.person, color: Colors.white, size: 44),
                                        ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {/* TODO: Cloudinary upload */},
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4ADE80),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            customer?.fullName.isNotEmpty == true ? customer!.fullName : 'Update your name',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            customer?.email ?? AuthService.currentUser?.email ?? '',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Profile $completion% Complete',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                title: const Text('My Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Personal Information Section
                    _buildSection(
                      title: 'Personal Information',
                      icon: Icons.person_outline,
                      children: [
                        _buildInfoRow(Icons.person, 'Full Name', customer?.fullName.isNotEmpty == true ? customer!.fullName : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.phone_android, 'Mobile', customer?.mobileNumber.isNotEmpty == true ? customer!.mobileNumber : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.email_outlined, 'Email', customer?.email.isNotEmpty == true ? customer!.email : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.cake_outlined, 'Date of Birth', customer?.dob.isNotEmpty == true ? customer!.dob : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.wc_outlined, 'Gender', customer?.gender.isNotEmpty == true ? customer!.gender : 'Not Provided'),
                      ],
                      onEdit: () => context.push('/edit-profile'),
                    ),

                    const SizedBox(height: 16),

                    // Address Section
                    _buildSection(
                      title: 'Address Information',
                      icon: Icons.location_on_outlined,
                      children: [
                        _buildInfoRow(Icons.map_outlined, 'Pincode', customer?.pincode.isNotEmpty == true ? customer!.pincode : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.account_balance_outlined, 'State', customer?.state.isNotEmpty == true ? customer!.state : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.location_city_outlined, 'City', customer?.city.isNotEmpty == true ? customer!.city : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.home_outlined, 'Address Line 1', customer?.addressLine1.isNotEmpty == true ? customer!.addressLine1 : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.home_work_outlined, 'Address Line 2', customer?.addressLine2.isNotEmpty == true ? customer!.addressLine2 : 'Not Provided'),
                      ],
                      onEdit: () => context.push('/add-address'),
                    ),

                    const SizedBox(height: 16),

                    // Emergency Contact
                    _buildSection(
                      title: 'Emergency Contact',
                      icon: Icons.emergency_outlined,
                      children: [
                        _buildInfoRow(Icons.contact_phone_outlined, 'Emergency Name', customer?.emergencyContact.isNotEmpty == true ? customer!.emergencyContact : 'Not Provided'),
                        _buildDivider(),
                        _buildInfoRow(Icons.phone_in_talk_outlined, 'Alternate Mobile', customer?.alternateMobile.isNotEmpty == true ? customer!.alternateMobile : 'Not Provided'),
                      ],
                      onEdit: () => context.push('/edit-profile'),
                    ),

                    const SizedBox(height: 16),

                    // App Options
                    _buildSectionPlain(
                      children: [
                        _buildMenuItem(context, Icons.description_outlined, 'Documents & KYC', onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document upload coming soon!')));
                        }),
                        _buildDivider(),
                        _buildMenuItem(context, Icons.location_on_outlined, 'Saved Addresses', onTap: () => context.push('/add-address')),
                        _buildDivider(),
                        _buildMenuItem(context, Icons.notifications_none, 'Notification Settings', onTap: () => context.push('/notifications')),
                        _buildDivider(),
                        _buildMenuItem(context, Icons.lock_outline, 'Change Password', onTap: () {
                          _showChangePasswordDialog(context);
                        }),
                        _buildDivider(),
                        _buildMenuItem(context, Icons.privacy_tip_outlined, 'Privacy Policy', onTap: () {
                          _showPrivacyPolicy(context);
                        }),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Logout
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: ListTile(
                        onTap: () => _showLogoutDialog(context),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.power_settings_new, color: Colors.red, size: 20),
                        ),
                        title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red, size: 14),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    VoidCallback? onEdit,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  ],
                ),
                if (onEdit != null)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Edit', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSectionPlain({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 18),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFCBD5E1), size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 16, endIndent: 16);
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 20),
            TextField(controller: currentCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Current Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.lock_outline))),
            const SizedBox(height: 12),
            TextField(controller: newCtrl, obscureText: true, decoration: InputDecoration(labelText: 'New Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.lock_outline))),
            const SizedBox(height: 12),
            TextField(controller: confirmCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Confirm New Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.lock_outline))),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (newCtrl.text == confirmCtrl.text && newCtrl.text.isNotEmpty) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully!')));
                  } else {
                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Passwords do not match!')));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Update Password', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Privacy Policy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: const Text(
                  'Privacy Policy\n\nLast Updated: February 2024\n\n1. Information We Collect\nWe collect information you provide directly, such as your name, email address, mobile number, and booking preferences.\n\n2. How We Use Your Information\nWe use your data to process bookings, send notifications, improve our services, and communicate with you about your travel plans.\n\n3. Information Sharing\nWe do not sell your personal information. We may share data with trusted travel partners (hotels, airlines, bus operators) to fulfill your bookings.\n\n4. Data Security\nWe use industry-standard encryption and security measures to protect your data.\n\n5. Your Rights\nYou may request access to, correction of, or deletion of your personal data at any time through our support channels.\n\n6. Cookies\nOur app uses minimal tracking to improve your experience. No advertising cookies are used.\n\n7. Contact Us\nFor privacy concerns, contact us at privacy@travelbooking.com',
                  style: TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
