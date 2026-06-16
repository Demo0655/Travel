class HolidayPackageModel {
  final String packageId;
  final String title;
  final String destination;
  final int days;
  final int nights;
  final double price;
  final List<String> images;
  final String status;

  const HolidayPackageModel({
    required this.packageId,
    required this.title,
    required this.destination,
    required this.days,
    required this.nights,
    required this.price,
    this.images = const [],
    this.status = 'active',
  });

  factory HolidayPackageModel.fromJson(Map<String, dynamic> json) {
    return HolidayPackageModel(
      packageId: json['packageId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      destination: json['destination'] as String? ?? '',
      days: json['days'] as int? ?? 0,
      nights: json['nights'] as int? ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      images: (json['images'] as List?)?.map((e) => e as String).toList() ?? [],
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageId': packageId,
      'title': title,
      'destination': destination,
      'days': days,
      'nights': nights,
      'price': price,
      'images': images,
      'status': status,
    };
  }
}
