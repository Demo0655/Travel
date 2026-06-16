import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/widgets/login_required_sheet.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/features/profile/data/providers/customer_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerProvider);
    final customer = customerAsync.value;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Stack (Image + Welcome Text + Overlapping Search)
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Background Image
              Container(
                height: 320,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(
                      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=2073&auto=format&fit=crop',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.blue.shade900.withOpacity(0.5),
                        Colors.transparent,
                        Colors.teal.shade300.withOpacity(0.6),
                      ],
                    ),
                  ),
                ),
              ),

              // Safe Area Content (Top Bar + Welcome Text)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Custom Top App Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Menu Button
                          GestureDetector(
                            onTap: () => Scaffold.of(context).openDrawer(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.menu, color: AppColors.primary, size: 24),
                            ),
                          ),
                          
                          Row(
                            children: [
                              // Notification Bell
                              GestureDetector(
                                onTap: () {
                                  if (AuthService.isLoggedIn) {
                                    context.push('/notifications');
                                  } else {
                                    LoginRequiredSheet.show(context);
                                  }
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.notifications_none, color: AppColors.primary, size: 24),
                                    ),
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Text(
                                          '3',
                                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Profile Avatar
                              GestureDetector(
                                onTap: () {
                                  if (AuthService.isLoggedIn) {
                                    Scaffold.of(context).openDrawer();
                                  } else {
                                    LoginRequiredSheet.show(context);
                                  }
                                },
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: ClipOval(
                                    child: customer?.profilePhoto != null && customer!.profilePhoto.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: customer.profilePhoto,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: Colors.white.withOpacity(0.5),
                                            child: const Icon(Icons.person, color: AppColors.primary),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Welcome Text
                      Text(
                        AuthService.isLoggedIn ? 'Hi, ${customer?.fullName.isNotEmpty == true ? customer!.fullName : 'Traveler'}' : 'Welcome to',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Travel Management\nSystem',
                        style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Explore the world with the best\ntravel deals and offers',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),

              // Floating Search Bar
              Positioned(
                bottom: -25,
                left: 20,
                right: 20,
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => _SearchSheet(context: ctx),
                    );
                  },
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Search for hotels, buses, packages...',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.tune, color: Colors.grey, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 50),

          // Quick Action Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCategoryItem(context, Icons.domain, const Color(0xFF2563EB), const Color(0xFFEFF6FF), 'Hotels', '/hotels'),
                _buildCategoryItem(context, Icons.directions_bus_filled, const Color(0xFFEA580C), const Color(0xFFFFF7ED), 'Bus Booking', '/bus'),
                _buildCategoryItem(context, Icons.local_taxi, const Color(0xFF9333EA), const Color(0xFFFAF5FF), 'Taxi Booking', '/taxi'),
                _buildCategoryItem(context, Icons.park, const Color(0xFF16A34A), const Color(0xFFF0FDF4), 'Holiday Packages', '/packages', isTwoLines: true),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Special Offer Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)], // Purple to Indigo
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                      child: CachedNetworkImage(
                        imageUrl: 'https://images.unsplash.com/photo-1540541338287-41700207dee6?q=80&w=2070&auto=format&fit=crop',
                        width: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [const Color(0xFF8B5CF6), const Color(0xFF6366F1).withOpacity(0.8), Colors.transparent],
                        stops: const [0.4, 0.6, 1.0],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Special Offer', style: TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                        const SizedBox(height: 8),
                        const Text('Get 20% OFF', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('On your first hotel booking', style: TextStyle(color: Colors.white, fontSize: 12)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: GestureDetector(
                          onTap: () {
                            if (AuthService.isLoggedIn) {
                              context.push('/hotels');
                            } else {
                              LoginRequiredSheet.show(context);
                            }
                          },
                          child: const Text('Book Now', style: TextStyle(color: Color(0xFF6366F1), fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('20%\nOFF', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF6366F1), fontSize: 12, fontWeight: FontWeight.bold, height: 1.1)),
                    ),
                  )
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Popular Destinations Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Popular Destinations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                TextButton(
                  onPressed: () {
                    if (AuthService.isLoggedIn) {
                      context.push('/hotels');
                    } else {
                      LoginRequiredSheet.show(context);
                    }
                  },
                  child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                )
              ],
            ),
          ),

          // Popular Destinations List
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildDestinationCard('Goa', 'Beach Paradise', '4.8', 'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?q=80&w=1974&auto=format&fit=crop'),
                _buildDestinationCard('Manali', 'Snow Adventure', '4.7', 'https://images.unsplash.com/photo-1605649487212-4dcb1b6b18fa?q=80&w=2070&auto=format&fit=crop'),
                _buildDestinationCard('Udaipur', 'City of Lakes', '4.6', 'https://images.unsplash.com/photo-1615836245337-f5b9b230bc18?q=80&w=2070&auto=format&fit=crop'),
                _buildDestinationCard('Kerala', 'God\'s Own Country', '4.8', 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?q=80&w=2070&auto=format&fit=crop'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Top Offers Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Top Offers For You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                TextButton(
                  onPressed: () {
                    if (AuthService.isLoggedIn) {
                      context.push('/packages');
                    } else {
                      LoginRequiredSheet.show(context);
                    }
                  },
                  child: const Text('View All', style: TextStyle(color: AppColors.primary)),
                )
              ],
            ),
          ),

          // Top Offers List
          SizedBox(
            height: 140,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildMiniOfferCard('HOTEL OFFER', 'Up to 30% OFF', 'on Luxury Hotels', const Color(0xFFE0F2FE), const Color(0xFF0EA5E9), 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=2070&auto=format&fit=crop'),
                _buildMiniOfferCard('BUS OFFER', 'Flat 15% OFF', 'on Bus Bookings', const Color(0xFFFFF7ED), const Color(0xFFF97316), 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop'),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, IconData icon, Color color, Color bg, String title, String route, {bool isTwoLines = false}) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (AuthService.isLoggedIn) {
            context.push(route);
          } else {
            LoginRequiredSheet.show(context);
          }
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              isTwoLines ? title.replaceFirst(' ', '\n') : title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationCard(String title, String subtitle, String rating, String imageUrl) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: CachedNetworkImageProvider(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 10))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          Text(rating, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          const Icon(Icons.star, size: 10, color: Colors.orange),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniOfferCard(String badgeText, String title, String subtitle, Color bgColor, Color badgeColor, String imageUrl) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(badgeText, style: TextStyle(color: badgeColor, fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 8),
                  Text(title, style: const TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          )
        ],
      ),
    );
  }
}

/// Search bottom sheet opened from the home search bar
class _SearchSheet extends StatefulWidget {
  final BuildContext context;
  const _SearchSheet({required this.context});

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  final TextEditingController _ctrl = TextEditingController();

  final List<Map<String, dynamic>> _quickLinks = [
    {'label': 'Hotels', 'icon': Icons.hotel, 'color': Color(0xFF2563EB), 'route': '/hotels'},
    {'label': 'Bus Booking', 'icon': Icons.directions_bus, 'color': Color(0xFFEA580C), 'route': '/bus'},
    {'label': 'Taxi Booking', 'icon': Icons.local_taxi, 'color': Color(0xFF9333EA), 'route': '/taxi'},
    {'label': 'Holiday Packages', 'icon': Icons.park, 'color': Color(0xFF16A34A), 'route': '/packages'},
  ];

  @override
  Widget build(BuildContext outerCtx) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (ctx, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: TextField(
                  controller: _ctrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search hotels, buses, packages...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                  onSubmitted: (val) {
                    Navigator.pop(ctx);
                    outerCtx.push('/hotels');
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 12),
                child: Align(alignment: Alignment.centerLeft, child: Text('Quick Search', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)))),
              ),
              Expanded(
                child: GridView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2.5),
                  itemCount: _quickLinks.length,
                  itemBuilder: (_, i) {
                    final item = _quickLinks[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        outerCtx.push(item['route'] as String);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: (item['color'] as Color).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(item['icon'] as IconData, color: item['color'] as Color, size: 24),
                            const SizedBox(width: 12),
                            Expanded(child: Text(item['label'] as String, style: TextStyle(color: item['color'] as Color, fontWeight: FontWeight.bold, fontSize: 13))),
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
      },
    );
  }
}
