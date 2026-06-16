class AdminModel {
  final String adminId;
  final String adminName;
  final String email;
  final String mobile;
  final String role;
  final String status;

  const AdminModel({
    required this.adminId,
    required this.adminName,
    required this.email,
    required this.mobile,
    this.role = 'admin',
    this.status = 'active',
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      adminId: json['adminId'] as String? ?? '',
      adminName: json['adminName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      role: json['role'] as String? ?? 'admin',
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adminId': adminId,
      'adminName': adminName,
      'email': email,
      'mobile': mobile,
      'role': role,
      'status': status,
    };
  }
}
