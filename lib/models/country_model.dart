class CountryModel {
  final String imageUrl;
  final String countryName;
  final List<PlaceModel> places;

  CountryModel({required this.imageUrl, required this.countryName, required this.places});
}

class PlaceModel {
  final String image;
  final String title;
  final String propertyType;
  final String asset360;

  PlaceModel({required this.image, required this.title, required this.propertyType, required this.asset360});
}
