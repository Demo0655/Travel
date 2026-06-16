class BookingModel {
  final String bookingId;
  final String customerUid;
  final String agentId;
  final String bookingType; // 'hotel', 'bus', 'taxi', 'package'
  final double amount;
  final double commission;
  final String status;
  final DateTime? createdAt;

  const BookingModel({
    required this.bookingId,
    required this.customerUid,
    required this.agentId,
    required this.bookingType,
    required this.amount,
    this.commission = 0.0,
    this.status = 'pending',
    this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: json['bookingId'] as String? ?? '',
      customerUid: json['customerUid'] as String? ?? '',
      agentId: json['agentId'] as String? ?? '',
      bookingType: json['bookingType'] as String? ?? 'hotel',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'customerUid': customerUid,
      'agentId': agentId,
      'bookingType': bookingType,
      'amount': amount,
      'commission': commission,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
