class SupportTicketModel {
  final String ticketId;
  final String customerUid;
  final String subject;
  final String message;
  final String status;
  final DateTime? createdAt;

  const SupportTicketModel({
    required this.ticketId,
    required this.customerUid,
    required this.subject,
    required this.message,
    this.status = 'open',
    this.createdAt,
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      ticketId: json['ticketId'] as String? ?? '',
      customerUid: json['customerUid'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'open',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ticketId': ticketId,
      'customerUid': customerUid,
      'subject': subject,
      'message': message,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
