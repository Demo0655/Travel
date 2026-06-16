import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/widgets/login_required_sheet.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BusBookingScreen extends StatefulWidget {
  const BusBookingScreen({Key? key}) : super(key: key);

  @override
  State<BusBookingScreen> createState() => _BusBookingScreenState();
}

class _BusBookingScreenState extends State<BusBookingScreen> {
  final List<Map<String, dynamic>> _buses = [
    {
      'operator': 'HRTC Volvo',
      'type': 'AC Sleeper',
      'departure': '17:00',
      'arrival': '05:00',
      'from': 'Delhi',
      'to': 'Manali',
      'duration': '12 hrs',
      'seats': '20 Seats Left',
      'price': '1,250',
      'rating': '4.2',
      'image': 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop',
    },
    {
      'operator': 'Semi Luxury',
      'type': 'Non-AC Seater',
      'departure': '20:00',
      'arrival': '09:00',
      'from': 'Delhi',
      'to': 'Manali',
      'duration': '13 hrs',
      'seats': '32 Seats Left',
      'price': '1,450',
      'rating': '4.3',
      'image': 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop',
    },
    {
      'operator': 'Himachal Travels',
      'type': 'AC Seater',
      'departure': '19:00',
      'arrival': '07:00',
      'from': 'Delhi',
      'to': 'Manali',
      'duration': '12 hrs',
      'seats': '38 Seats Left',
      'price': '1,300',
      'rating': '4.1',
      'image': 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop',
    },
    {
      'operator': 'Zingbus Plus',
      'type': 'AC Sleeper',
      'departure': '21:00',
      'arrival': '10:00',
      'from': 'Delhi',
      'to': 'Manali',
      'duration': '13 hrs',
      'seats': '28 Seats Left',
      'price': '1,600',
      'rating': '4.5',
      'image': 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Bus Booking', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Route Bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('From', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                                SizedBox(height: 2),
                                Text('Delhi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                            child: const Icon(Icons.swap_horiz, color: AppColors.primary, size: 20),
                          ),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('To', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                                SizedBox(height: 2),
                                Text('Manali', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 6),
                        const Text('10 Feb 2024', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        const Spacer(),
                        const Icon(Icons.people_outline, size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 6),
                        const Text('1 Passenger', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bus List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _buses.length,
              itemBuilder: (context, index) => _buildBusCard(context, _buses[index]),
            ),
          ),

          // Bottom Filter/Sort
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBottomAction(Icons.tune, 'Filters'),
                  Container(width: 1, height: 20, color: Colors.grey.shade300),
                  _buildBottomAction(Icons.sort, 'Sort'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusCard(BuildContext context, Map<String, dynamic> bus) {
    return GestureDetector(
      onTap: () {
        if (!AuthService.isLoggedIn) {
          LoginRequiredSheet.show(context);
          return;
        }
        context.push('/seat-selection', extra: bus);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bus['operator'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                      const SizedBox(height: 2),
                      Text(bus['type'], style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Text('₹ ${bus['price']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bus['departure'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                    Text(bus['from'], style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                  ],
                ),
                Column(
                  children: [
                    Text(bus['duration'], style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(width: 30, height: 1, color: Colors.grey.shade300),
                        const Icon(Icons.directions_bus, color: AppColors.primary, size: 16),
                        Container(width: 30, height: 1, color: Colors.grey.shade300),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(bus['arrival'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                    Text(bus['to'], style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.airline_seat_recline_normal_outlined, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(bus['seats'], style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                const Spacer(),
                const Icon(Icons.star, color: Colors.orange, size: 14),
                const SizedBox(width: 4),
                Text(bus['rating'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAction(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF64748B), size: 18),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
      ],
    );
  }
}
