import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';
import 'package:travel_booking_app/core/widgets/login_required_sheet.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HotelDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? hotel;
  const HotelDetailsScreen({Key? key, this.hotel}) : super(key: key);

  @override
  State<HotelDetailsScreen> createState() => _HotelDetailsScreenState();
}

class _HotelDetailsScreenState extends State<HotelDetailsScreen> {
  String _selectedRoom = 'Deluxe Room';

  final List<Map<String, dynamic>> _rooms = [
    {'name': 'Deluxe Room', 'price': '5,054', 'tax': '+ taxes & fees'},
    {'name': 'Suite Room', 'price': '8,200', 'tax': '+ taxes & fees'},
  ];

  final List<Map<String, dynamic>> _amenities = [
    {'icon': Icons.wifi, 'label': 'Free WiFi'},
    {'icon': Icons.free_breakfast, 'label': 'Breakfast'},
    {'icon': Icons.local_parking, 'label': 'Parking'},
    {'icon': Icons.pool, 'label': 'Pool'},
  ];

  @override
  Widget build(BuildContext context) {
    final hotel = widget.hotel ?? {
      'name': 'Sea View Resort',
      'location': 'Calangute, Goa',
      'rating': '4.5',
      'reviews': '(729 reviews)',
      'price': '4,500',
      'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=2070&auto=format&fit=crop',
      'tag': 'Popular',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Image
                Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: hotel['image'],
                      height: 280,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (c, u) => Container(height: 280, color: const Color(0xFFF1F5F9)),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => context.pop(),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 18),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.favorite_border, color: Colors.red, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Content Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hotel['tag'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(hotel['tag'], style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      const SizedBox(height: 8),
                      Text(hotel['name'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: Color(0xFF94A3B8), size: 14),
                          const SizedBox(width: 4),
                          Text(hotel['location'], style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orange, size: 16),
                          const SizedBox(width: 4),
                          Text(hotel['rating'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(hotel['reviews'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Amenities
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _amenities.map((a) => _buildAmenity(a['icon'], a['label'])).toList(),
                      ),
                    ],
                  ),
                ),

                // About
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('About Property', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 10),
                        Text(
                          'Experience luxury and comfort at ${hotel['name']}. Nestled in the heart of ${hotel['location']}, this premium property offers world-class amenities, stunning views, and exceptional service. Read more...',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Select Room
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select Room', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 12),
                      ..._rooms.map((room) => _buildRoomCard(room)),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),

          // Bottom Book Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('₹ 9,000', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      Text('2 nights + 1 Room', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (!AuthService.isLoggedIn) {
                          LoginRequiredSheet.show(context);
                          return;
                        }
                        context.push('/payment');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Book Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenity(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildRoomCard(Map<String, dynamic> room) {
    final isSelected = _selectedRoom == room['name'];
    return GestureDetector(
      onTap: () => setState(() => _selectedRoom = room['name']),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200, width: isSelected ? 1.5 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isSelected ? AppColors.primary : const Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(room['tax'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
              ],
            ),
            Row(
              children: [
                Text('₹ ${room['price']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                  child: const Text('Select', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
