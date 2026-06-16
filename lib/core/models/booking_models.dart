import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for the /bookings collection
class BookingModel {
  final String bookingId;
  final String customerUid;
  final String customerName;
  final String customerMobile;
  final String agentId;
  final String bookingType; // hotel | bus | taxi | package
  final double amount;
  final double commission;
  final String status; // pending | confirmed | cancelled | completed
  final Map<String, dynamic> bookingDetails;
  final DateTime? createdAt;

  const BookingModel({
    required this.bookingId,
    required this.customerUid,
    this.customerName = '',
    this.customerMobile = '',
    this.agentId = '',
    required this.bookingType,
    required this.amount,
    this.commission = 0.0,
    this.status = 'pending',
    this.bookingDetails = const {},
    this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        bookingId: json['bookingId'] as String? ?? '',
        customerUid: json['customerUid'] as String? ?? '',
        customerName: json['customerName'] as String? ?? '',
        customerMobile: json['customerMobile'] as String? ?? '',
        agentId: json['agentId'] as String? ?? '',
        bookingType: json['bookingType'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
        status: json['status'] as String? ?? 'pending',
        bookingDetails: (json['bookingDetails'] as Map<String, dynamic>?) ?? {},
        createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'customerUid': customerUid,
        'customerName': customerName,
        'customerMobile': customerMobile,
        'agentId': agentId,
        'bookingType': bookingType,
        'amount': amount,
        'commission': commission,
        'status': status,
        'bookingDetails': bookingDetails,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Model for the /agents collection
class AgentModel {
  final String agentId;
  final String agencyName;
  final String agentName;
  final String email;
  final String mobile;
  final double walletBalance;
  final double totalCommission;
  final int totalBookings;
  final String status; // active | disabled

  const AgentModel({
    required this.agentId,
    this.agencyName = '',
    this.agentName = '',
    this.email = '',
    this.mobile = '',
    this.walletBalance = 0.0,
    this.totalCommission = 0.0,
    this.totalBookings = 0,
    this.status = 'active',
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) => AgentModel(
        agentId: json['agentId'] as String? ?? '',
        agencyName: json['agencyName'] as String? ?? '',
        agentName: json['agentName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0.0,
        totalCommission: (json['totalCommission'] as num?)?.toDouble() ?? 0.0,
        totalBookings: json['totalBookings'] as int? ?? 0,
        status: json['status'] as String? ?? 'active',
      );

  Map<String, dynamic> toJson() => {
        'agentId': agentId,
        'agencyName': agencyName,
        'agentName': agentName,
        'email': email,
        'mobile': mobile,
        'walletBalance': walletBalance,
        'totalCommission': totalCommission,
        'totalBookings': totalBookings,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Model for the /wallet_transactions collection
class WalletTransactionModel {
  final String transactionId;
  final String userId;
  final double amount;
  final String type; // credit | debit | refund
  final double openingBalance;
  final double closingBalance;
  final String description;
  final DateTime? createdAt;

  const WalletTransactionModel({
    required this.transactionId,
    required this.userId,
    required this.amount,
    required this.type,
    required this.openingBalance,
    required this.closingBalance,
    this.description = '',
    this.createdAt,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) =>
      WalletTransactionModel(
        transactionId: json['transactionId'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        type: json['type'] as String? ?? '',
        openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
        closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
        description: json['description'] as String? ?? '',
        createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toJson() => {
        'transactionId': transactionId,
        'userId': userId,
        'amount': amount,
        'type': type,
        'openingBalance': openingBalance,
        'closingBalance': closingBalance,
        'description': description,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Model for the /commissions collection
class CommissionModel {
  final String commissionId;
  final String bookingId;
  final String agentId;
  final double commissionAmount;
  final String status; // pending | paid

  const CommissionModel({
    required this.commissionId,
    required this.bookingId,
    required this.agentId,
    required this.commissionAmount,
    this.status = 'pending',
  });

  factory CommissionModel.fromJson(Map<String, dynamic> json) =>
      CommissionModel(
        commissionId: json['commissionId'] as String? ?? '',
        bookingId: json['bookingId'] as String? ?? '',
        agentId: json['agentId'] as String? ?? '',
        commissionAmount: (json['commissionAmount'] as num?)?.toDouble() ?? 0.0,
        status: json['status'] as String? ?? 'pending',
      );

  Map<String, dynamic> toJson() => {
        'commissionId': commissionId,
        'bookingId': bookingId,
        'agentId': agentId,
        'commissionAmount': commissionAmount,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Model for /leads collection (lead management)
class LeadModel {
  final String leadId;
  final String name;
  final String mobile;
  final String destination;
  final String assignedAgentId;
  final String status; // new | contacted | converted | lost

  const LeadModel({
    required this.leadId,
    required this.name,
    required this.mobile,
    this.destination = '',
    this.assignedAgentId = '',
    this.status = 'new',
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) => LeadModel(
        leadId: json['leadId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        destination: json['destination'] as String? ?? '',
        assignedAgentId: json['assignedAgentId'] as String? ?? '',
        status: json['status'] as String? ?? 'new',
      );

  Map<String, dynamic> toJson() => {
        'leadId': leadId,
        'name': name,
        'mobile': mobile,
        'destination': destination,
        'assignedAgentId': assignedAgentId,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Model for /tickets collection (support tickets)
class SupportTicketModel {
  final String ticketId;
  final String customerUid;
  final String subject;
  final String message;
  final String status; // open | in_progress | resolved | closed

  const SupportTicketModel({
    required this.ticketId,
    required this.customerUid,
    required this.subject,
    required this.message,
    this.status = 'open',
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) =>
      SupportTicketModel(
        ticketId: json['ticketId'] as String? ?? '',
        customerUid: json['customerUid'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        status: json['status'] as String? ?? 'open',
      );

  Map<String, dynamic> toJson() => {
        'ticketId': ticketId,
        'customerUid': customerUid,
        'subject': subject,
        'message': message,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
