import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/widgets/login_required_sheet.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HolidayPackagesScreen extends StatefulWidget {
  const HolidayPackagesScreen({Key? key}) : super(key: key);

  @override
  State<HolidayPackagesScreen> createState() => _HolidayPackagesScreenState();
}

class _HolidayPackagesScreenState extends State<HolidayPackagesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedCategory = 0;
  final List<String> _categories = ['All', 'Honeymoon', 'Adventure'];

  final List<Map<String, dynamic>> _packages = [
    {
      'name': 'Goa',
      'duration': '3 Nights / 4 Days',
      'rating': '4.8',
      'reviews': '(311 reviews)',
      'price': '8,999',
      'image': 'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?q=80&w=1974&auto=format&fit=crop',
    },
    {
      'name': 'Manali',
      'duration': '4 Nights / 5 Days',
      'rating': '4.9',
      'reviews': '(528 reviews)',
      'price': '10,999',
      'image': 'https://images.unsplash.com/photo-1605649487212-4dcb1b6b18fa?q=80&w=2070&auto=format&fit=crop',
    },
    {
      'name': 'Kerala',
      'duration': '6 Nights / 7 Days',
      'rating': '4.7',
      'reviews': '(290 reviews)',
      'price': '12,999',
      'image': 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?q=80&w=2070&auto=format&fit=crop',
    },
    {
      'name': 'Thailand',
      'duration': '5 Nights / 6 Days',
      'rating': '4.9',
      'reviews': '(875 reviews)',
      'price': '29,999',
      'image': 'https://images.unsplash.com/photo-1506665531195-3566af2b4dfa?q=80&w=2070&auto=format&fit=crop',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text('Holiday Packages', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                      ],
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: const Color(0xFF64748B),
                    indicatorColor: AppColors.primary,
                    indicatorWeight: 2,
                    tabs: const [
                      Tab(text: 'Domestic'),
                      Tab(text: 'International'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Category chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: List.generate(_categories.length, (index) {
                final isSelected = _selectedCategory == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300),
                    ),
                    child: Text(
                      _categories[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Package List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _packages.length,
              itemBuilder: (context, index) => _buildPackageCard(_packages[index], context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageCard(Map<String, dynamic> pkg, BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                  child: CachedNetworkImage(
                    imageUrl: pkg['image'],
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '₹ ${pkg['price']} / person',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pkg['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 4),
                  Text(pkg['duration'], style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      Text(pkg['rating'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(width: 4),
                      Text(pkg['reviews'], style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Inclusions
                  const Text('Inclusions:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: ['Breakfast & Dinner', 'Sightseeing', 'Hotel (3 Star)', 'Airport Transfers', 'All Taxes'].map((inc) =>
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                        child: Text(inc, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                      )
                    ).toList(),
                  ),
                  const SizedBox(height: 12),
                  // Itinerary snippet
                  const Text('Itinerary:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 4),
                  const Text('Day 1: Arrival in Goa\nDay 2: Worth Goa Sightseeing', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.5)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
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
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Book Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
