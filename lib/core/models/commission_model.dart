class CommissionModel {
  final String commissionId;
  final String bookingId;
  final String agentId;
  final double commissionAmount;
  final String status;
  final DateTime? createdAt;

  const CommissionModel({
    required this.commissionId,
    required this.bookingId,
    required this.agentId,
    required this.commissionAmount,
    this.status = 'pending',
    this.createdAt,
  });

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      commissionId: json['commissionId'] as String? ?? '',
      bookingId: json['bookingId'] as String? ?? '',
      agentId: json['agentId'] as String? ?? '',
      commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'commissionId': commissionId,
      'bookingId': bookingId,
      'agentId': agentId,
      'commissionAmount': commissionAmount,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
