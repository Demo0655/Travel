class BusModel {
  final String busId;
  final String busName;
  final String route;
  final double price;
  final String status;

  const BusModel({
    required this.busId,
    required this.busName,
    required this.route,
    required this.price,
    this.status = 'active',
  });

  factory BusModel.fromJson(Map<String, dynamic> json) {
    return BusModel(
      busId: json['busId'] as String? ?? '',
      busName: json['busName'] as String? ?? '',
      route: json['route'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'busId': busId,
      'busName': busName,
      'route': route,
      'price': price,
      'status': status,
    };
  }
}
