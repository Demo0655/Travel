import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/providers/database_providers.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    final bookingsAsync = ref.watch(allBookingsProvider);
    final agentsAsync = ref.watch(agentsProvider);

    final users = usersAsync.value ?? [];
    final bookings = bookingsAsync.value ?? [];
    final agents = agentsAsync.value ?? [];

    final totalCustomers = users.where((u) => u.role == 'customer').length;
    final pendingBookings = bookings.where((b) => b.status == 'pending').length;

    // Calculate system revenue (sum of all booking amounts)
    final totalRevenue = bookings.fold<double>(0.0, (sum, b) => sum + b.amount);
    
    // Calculate total commissions paid (sum of all agent totalCommission)
    final totalCommissionPaid = agents.fold<double>(0.0, (sum, a) => sum + a.totalCommission);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light slate bg
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A), // Darker slate for admin
        elevation: 0,
        title: const Text('Admin Console', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.power_settings_new, color: Colors.white),
            onPressed: () async {
              await AuthService.signOut();
              if (context.mounted) context.go('/onboarding');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Revenue Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total System Revenue', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('₹ ${totalRevenue.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildMacroStat('Commission Paid', '₹ ${totalCommissionPaid.toStringAsFixed(2)}', Icons.payments, Colors.green),
                      const SizedBox(width: 16),
                      _buildMacroStat('Commission Pending', '₹ 0.00', Icons.pending, Colors.orange), // Requires commission model query for accuracy
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // Main Metrics Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('System Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    children: [
                      _buildGridStat('Total Agents', agents.length.toString(), Icons.support_agent, Colors.blue),
                      _buildGridStat('Total Customers', totalCustomers.toString(), Icons.people, Colors.purple),
                      _buildGridStat('Total Bookings', bookings.length.toString(), Icons.book_online, Colors.indigo),
                      _buildGridStat('Pending Bookings', pendingBookings.toString(), Icons.pending_actions, Colors.orange),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Management Panels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Management Modules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 16),
                  _buildManagementTile(context, 'Customer Management', 'View, Edit, Block users', Icons.people_outline, Colors.blue, '/customers'),
                  _buildManagementTile(context, 'Agent Management', 'Approve, Disable, Wallet adjustments', Icons.support_agent_outlined, Colors.purple, '/agents'),
                  _buildManagementTile(context, 'Booking Management', 'Filter by status, process refunds', Icons.book_online_outlined, Colors.indigo, '/bookings'),
                  _buildManagementTile(context, 'Wallet & Commission', 'Credit/Debit, Payouts, Setup %', Icons.account_balance_wallet_outlined, Colors.green, '/wallet'),
                  _buildManagementTile(context, 'Content Management System', 'Banners, Offers, Push Notifications', Icons.dashboard_customize_outlined, Colors.orange, '/notifications'),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: kIsWeb ? null : NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.book_online), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildMacroStat(String label, String amount, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            const SizedBox(height: 8),
            Text(amount, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildGridStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildManagementTile(BuildContext context, String title, String subtitle, IconData icon, Color color, String route) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF94A3B8)),
        onTap: () => context.push(route),
      ),
    );
  }
}
