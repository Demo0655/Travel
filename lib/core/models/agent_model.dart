class AgentModel {
  final String agentId;
  final String agentName;
  final String agencyName;
  final String email;
  final String mobile;
  final double walletBalance;
  final double totalCommission;
  final int totalBookings;
  final String status;
  final DateTime? createdAt;

  const AgentModel({
    required this.agentId,
    required this.agentName,
    required this.agencyName,
    required this.email,
    required this.mobile,
    this.walletBalance = 0.0,
    this.totalCommission = 0.0,
    this.totalBookings = 0,
    this.status = 'active',
    this.createdAt,
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) {
    return AgentModel(
      agentId: json['agentId'] as String? ?? '',
      agentName: json['agentName'] as String? ?? '',
      agencyName: json['agencyName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0.0,
      totalCommission: (json['totalCommission'] as num?)?.toDouble() ?? 0.0,
      totalBookings: json['totalBookings'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agentId': agentId,
      'agentName': agentName,
      'agencyName': agencyName,
      'email': email,
      'mobile': mobile,
      'walletBalance': walletBalance,
      'totalCommission': totalCommission,
      'totalBookings': totalBookings,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
