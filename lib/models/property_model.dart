class Property {
  final String imageUrl;
  final String categoryTitle;
  final String propertyName;
  final String buttonUrl;
  final int vr360Id;
  final String cityName;

  Property({
    required this.imageUrl,
    required this.categoryTitle,
    required this.propertyName,
    required this.buttonUrl,
    required this.vr360Id,
    required this.cityName,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      imageUrl: json['PropertyImageURL'] ?? '',
      categoryTitle: json['CategoryTitle'] ?? '',
      propertyName: json['PropertyName'] ?? '',
      buttonUrl: json['ButtonURL'] ?? '',
      vr360Id: json['VR360ID'] ?? 0,
      cityName: json['CityName'] ?? '',
    );
  }
}
