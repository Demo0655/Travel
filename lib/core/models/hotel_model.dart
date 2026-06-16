class HotelModel {
  final String hotelId;
  final String hotelName;
  final String city;
  final double price;
  final List<String> images;
  final String status;

  const HotelModel({
    required this.hotelId,
    required this.hotelName,
    required this.city,
    required this.price,
    this.images = const [],
    this.status = 'active',
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      hotelId: json['hotelId'] as String? ?? '',
      hotelName: json['hotelName'] as String? ?? '',
      city: json['city'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      images: (json['images'] as List?)?.map((e) => e as String).toList() ?? [],
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hotelId': hotelId,
      'hotelName': hotelName,
      'city': city,
      'price': price,
      'images': images,
      'status': status,
    };
  }
}
