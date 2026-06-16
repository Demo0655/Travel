import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/models/booking_model.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/providers/database_providers.dart';
import 'package:fl_chart/fl_chart.dart';

class AgentDashboardScreen extends ConsumerStatefulWidget {
  const AgentDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends ConsumerState<AgentDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final agentAsync = ref.watch(currentAgentProvider);
    final customersAsync = ref.watch(agentCustomersProvider);
    final bookingsAsync = ref.watch(agentBookingsProvider);

    final agent = agentAsync.value;
    final customers = customersAsync.value ?? [];
    final bookings = bookingsAsync.value ?? [];

    final pendingBookings = bookings.where((b) => b.status == 'pending').length;
    final confirmedBookings = bookings.where((b) => b.status == 'confirmed').length;

    // Mobile specific layout
    if (!kIsWeb && MediaQuery.of(context).size.width < 800) {
      return _buildMobileLayout(agent, customers.length, bookings.length, pendingBookings, confirmedBookings, bookings);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light slate bg
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar
          _buildSidebar(),
          
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(agent?.agentName ?? 'Rohit Travel Agency'),
                  const SizedBox(height: 24),
                  _buildMacroStatsGrid(agent, bookings.length, customers.length),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildBookingOverviewChart()),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: _buildTopServicesChart()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: _buildRecentBookingsTable(bookings)),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: Column(
                        children: [
                          _buildMonthlyEarningOverview(),
                          const SizedBox(height: 24),
                          _buildCommissionBreakdown(),
                        ],
                      )),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 1, child: _buildQuickActions()),
                      const SizedBox(width: 24),
                      Expanded(flex: 1, child: _buildNotificationsPanel()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: const Color(0xFF1E293B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Partner Portal', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          _buildSidebarItem(Icons.dashboard, 'Dashboard', true),
          _buildSidebarItem(Icons.book_online, 'Bookings', false),
          _buildSidebarItem(Icons.account_balance_wallet, 'Finance', false),
          _buildSidebarItem(Icons.inventory, 'Inventory', false),
          _buildSidebarItem(Icons.build, 'Tools', false),
          _buildSidebarItem(Icons.support_agent, 'Support', false),
          _buildSidebarItem(Icons.person, 'Account', false),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: InkWell(
              onTap: () async {
                await AuthService.signOut();
                if (context.mounted) context.go('/web-portal');
              },
              child: const Row(
                children: [
                  Icon(Icons.logout, color: Colors.white70),
                  SizedBox(width: 16),
                  Text('Logout', style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String title, bool isSelected) {
    return Container(
      color: isSelected ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: isSelected ? Colors.white : Colors.white70),
          const SizedBox(width: 16),
          Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildHeader(String agentName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Welcome back,', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
            Text(agentName, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
        Row(
          children: [
            Container(
              width: 300,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Search bookings, customers...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
            const SizedBox(width: 16),
            const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, color: Colors.white),
            )
          ],
        )
      ],
    );
  }

  Widget _buildMacroStatsGrid(dynamic agent, int bookingsCount, int customersCount) {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Total Bookings', bookingsCount.toString(), Icons.book, Colors.blue, '+12% from last month')),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Total Customers', customersCount.toString(), Icons.people, Colors.green, '+5% from last month')),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Total Commission', '₹ ${agent?.totalCommission.toStringAsFixed(2) ?? '0.00'}', Icons.monetization_on, Colors.orange, '+8% from last month')),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Wallet Balance', '₹ ${agent?.walletBalance.toStringAsFixed(2) ?? '0.00'}', Icons.account_balance_wallet, Colors.purple, 'Available for withdrawal')),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Pending Payout', '₹ 0.00', Icons.pending_actions, Colors.red, 'Processing in 2 days')),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF64748B), fontSize: 14)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildBookingOverviewChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Booking Overview', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4), FlSpot(5, 6), FlSpot(6, 7),
                    ],
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopServicesChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Services', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 70,
                sections: [
                  PieChartSectionData(color: Colors.blue, value: 40, title: 'Flight', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.orange, value: 30, title: 'Hotel', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.green, value: 15, title: 'Bus', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.purple, value: 15, title: 'Package', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentBookingsTable(List<BookingModel> bookings) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Bookings', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(onPressed: () {}, child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 16),
          bookings.isEmpty
              ? const Padding(padding: EdgeInsets.all(20), child: Text('No recent bookings.'))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: bookings.length > 5 ? 5 : bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.withValues(alpha: 0.1),
                        child: const Icon(Icons.flight, color: Colors.blue),
                      ),
                      title: Text(booking.bookingId),
                      subtitle: Text('Client: ${booking.customerUid}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('₹ ${booking.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(booking.status, style: TextStyle(color: booking.status == 'confirmed' ? Colors.green : Colors.orange, fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildMonthlyEarningOverview() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monthly Earning Overview', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 8, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 10, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 14, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 15, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]),
                  BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 13, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionBreakdown() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Commission Breakdown', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildCommissionItem('Flight Bookings', '₹ 45,000', 45),
          const SizedBox(height: 12),
          _buildCommissionItem('Hotel Bookings', '₹ 32,000', 32),
          const SizedBox(height: 12),
          _buildCommissionItem('Holiday Packages', '₹ 28,000', 28),
          const SizedBox(height: 12),
          _buildCommissionItem('Bus/Cab Bookings', '₹ 15,000', 15),
        ],
      ),
    );
  }

  Widget _buildCommissionItem(String title, String amount, double percent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Color(0xFF64748B))),
            Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: percent / 100, backgroundColor: Colors.grey.shade200, color: AppColors.primary, minHeight: 6, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildQuickActionBtn('Book Flight', Icons.flight, Colors.blue),
              _buildQuickActionBtn('Book Hotel', Icons.hotel, Colors.orange),
              _buildQuickActionBtn('Send Quote', Icons.request_quote, Colors.green),
              _buildQuickActionBtn('Withdraw', Icons.account_balance, Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn(String title, IconData icon, Color color) {
    return InkWell(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Notifications', style: TextStyle(color: Color(0xFF1E293B), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.campaign, color: Colors.white)),
            title: const Text('New Holiday Packages Added'),
            subtitle: const Text('Check out the new Maldives packages.'),
            trailing: const Text('2h ago', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.check_circle, color: Colors.white)),
            title: const Text('Payout Processed'),
            subtitle: const Text('₹ 15,000 has been transferred to your bank.'),
            trailing: const Text('5h ago', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.warning, color: Colors.white)),
            title: const Text('Flight Price Alert'),
            subtitle: const Text('Prices for BOM-DEL dropped by 15%.'),
            trailing: const Text('1d ago', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // Mobile fallback
  Widget _buildMobileLayout(dynamic agent, int customers, int totalBookings, int pendingBookings, int confirmedBookings, List<BookingModel> bookings) {
    return Scaffold(
      appBar: AppBar(title: const Text('Partner Dashboard')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Welcome ${agent?.agentName ?? 'Partner'}!'),
              // Very basic mobile fallback...
              // In production we would build a full responsive layout
            ],
          ),
        ),
      ),
    );
  }
}
