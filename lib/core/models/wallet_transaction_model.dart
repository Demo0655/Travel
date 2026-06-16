class WalletTransactionModel {
  final String transactionId;
  final String userId;
  final double amount;
  final String type; // 'credit', 'debit'
  final double openingBalance;
  final double closingBalance;
  final DateTime? createdAt;

  const WalletTransactionModel({
    required this.transactionId,
    required this.userId,
    required this.amount,
    required this.type,
    required this.openingBalance,
    required this.closingBalance,
    this.createdAt,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      transactionId: json['transactionId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] as String? ?? 'debit',
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      closingBalance: (json['closingBalance'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'userId': userId,
      'amount': amount,
      'type': type,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
