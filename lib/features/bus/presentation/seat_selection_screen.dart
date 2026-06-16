import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Map<String, dynamic>? bus;
  const SeatSelectionScreen({Key? key, this.bus}) : super(key: key);

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<String> _selectedSeats = {};
  final Set<String> _bookedSeats = {'1A', '2B', '3C', '5A', '6B', '4C', '11B', '12A', '18C'};
  final int _rows = 10;
  final List<String> _cols = ['A', 'B', 'C'];
  double _totalFare = 0;

  void _toggleSeat(String seatId) {
    setState(() {
      if (_selectedSeats.contains(seatId)) {
        _selectedSeats.remove(seatId);
      } else {
        _selectedSeats.add(seatId);
      }
      _totalFare = _selectedSeats.length * 1250;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bus = widget.bus ?? {'operator': 'HRTC Volvo', 'from': 'Delhi', 'to': 'Manali', 'departure': '12 Feb, 17:00'};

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.black),
                        ),
                        const SizedBox(width: 12),
                        const Text('Seat Selection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('${bus['operator']} · ${bus['from']} → ${bus['to']} · ${bus['departure']}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ),
          ),

          // Legend
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(Colors.grey.shade200, 'Available'),
                const SizedBox(width: 24),
                _buildLegend(AppColors.primary, 'Selected'),
                const SizedBox(width: 24),
                _buildLegend(const Color(0xFFEF4444), 'Booked'),
              ],
            ),
          ),

          // Seat Grid
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Steering icon
                    const Icon(Icons.airline_seat_recline_extra, color: Color(0xFF94A3B8), size: 32),
                    const SizedBox(height: 20),
                    // Seat rows
                    ...List.generate(_rows, (row) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text('${row + 1}', textAlign: TextAlign.center,
                                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                            ),
                            const SizedBox(width: 8),
                            ..._cols.map((col) {
                              final seatId = '${row + 1}$col';
                              final isBooked = _bookedSeats.contains(seatId);
                              final isSelected = _selectedSeats.contains(seatId);
                              return GestureDetector(
                                onTap: isBooked ? null : () => _toggleSeat(seatId),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isBooked
                                        ? const Color(0xFFEF4444)
                                        : isSelected
                                            ? AppColors.primary
                                            : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isBooked
                                          ? const Color(0xFFEF4444)
                                          : isSelected
                                              ? AppColors.primary
                                              : Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      seatId,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: (isBooked || isSelected) ? Colors.white : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Continue Bar
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedSeats.isEmpty ? 'No Seats Selected' : 'Seats: ${_selectedSeats.join(', ')}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total Fare: ₹ ${_totalFare.toInt()}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectedSeats.isEmpty ? null : () => context.push('/payment'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: const Text('Continue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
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

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(width: 16, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ],
    );
  }
}
