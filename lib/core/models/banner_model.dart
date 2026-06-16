class BannerModel {
  final String bannerId;
  final String title;
  final String imageUrl;
  final String status;

  const BannerModel({
    required this.bannerId,
    required this.title,
    required this.imageUrl,
    this.status = 'active',
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      bannerId: json['bannerId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bannerId': bannerId,
      'title': title,
      'imageUrl': imageUrl,
      'status': status,
    };
  }
}
