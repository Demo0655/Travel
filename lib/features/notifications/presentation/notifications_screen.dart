import 'package:flutter/material.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<Map<String, dynamic>> _notifications;
  
  @override
  void initState() {
    super.initState();
    _notifications = [
      {
        'icon': Icons.check_circle_outline,
        'color': const Color(0xFF16A34A),
        'bgColor': const Color(0xFFDCFCE7),
        'title': 'Booking Confirmed',
        'subtitle': 'Your hotel booking has been confirmed.',
        'time': '08 Feb 2024, 10:15 PM',
        'isRead': false,
      },
      {
        'icon': Icons.local_offer_outlined,
        'color': const Color(0xFF9333EA),
        'bgColor': const Color(0xFFF3E8FF),
        'title': 'Offer Available',
        'subtitle': 'Get 20% off on your next hotel booking.',
        'time': '08 Feb 2024, 09:30 AM',
        'isRead': false,
      },
      {
        'icon': Icons.account_balance_wallet_outlined,
        'color': const Color(0xFF2563EB),
        'bgColor': const Color(0xFFEFF6FF),
        'title': 'Wallet Updated',
        'subtitle': '₹ 5,000 has been added to your wallet.',
        'time': '08 Feb 2024, 08:00 AM',
        'isRead': true,
      },
      {
        'icon': Icons.notifications_none,
        'color': const Color(0xFFEA580C),
        'bgColor': const Color(0xFFFFF7ED),
        'title': 'Trip Reminder',
        'subtitle': 'Your Goa trip is in 3 days. Enjoy!',
        'time': '07 Feb 2024, 09:00 AM',
        'isRead': true,
      },
      {
        'icon': Icons.thumb_up_alt_outlined,
        'color': const Color(0xFF16A34A),
        'bgColor': const Color(0xFFDCFCE7),
        'title': 'Thank You',
        'subtitle': 'Thank you for choosing our services.',
        'time': '06 Feb 2024, 07:45 PM',
        'isRead': true,
      },
    ];
  }

  int get _unreadCount => _notifications.where((n) => n['isRead'] == false).length;

  void _markAllRead() {
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications marked as read')));
  }

  void _markOneRead(int index) {
    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1E293B))),
                        if (_unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                            child: Text('$_unreadCount', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ]
                      ],
                    ),
                    TextButton(
                      onPressed: _markAllRead,
                      child: const Text('Mark all as read', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _notifications.isEmpty
                ? const Center(child: Text('No notifications', style: TextStyle(color: Color(0xFF94A3B8))))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final n = _notifications[index];
                      final bool isRead = n['isRead'] as bool;
                      return GestureDetector(
                        onTap: () => _markOneRead(index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isRead ? Colors.white : AppColors.primary.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16),
                            border: isRead ? null : Border.all(color: AppColors.primary.withOpacity(0.15)),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: n['bgColor'] as Color, borderRadius: BorderRadius.circular(12)),
                                child: Icon(n['icon'] as IconData, color: n['color'] as Color, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: Text(n['title'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: const Color(0xFF1E293B)))),
                                        if (!isRead)
                                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(n['subtitle'], style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.4)),
                                    const SizedBox(height: 6),
                                    Text(n['time'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
