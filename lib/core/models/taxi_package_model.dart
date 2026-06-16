class TaxiPackageModel {
  final String taxiPackageId;
  final String vehicleType;
  final double price;
  final String status;

  const TaxiPackageModel({
    required this.taxiPackageId,
    required this.vehicleType,
    required this.price,
    this.status = 'active',
  });

  factory TaxiPackageModel.fromJson(Map<String, dynamic> json) {
    return TaxiPackageModel(
      taxiPackageId: json['taxiPackageId'] as String? ?? '',
      vehicleType: json['vehicleType'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxiPackageId': taxiPackageId,
      'vehicleType': vehicleType,
      'price': price,
      'status': status,
    };
  }
}
