class OpportunityModel {
  final int propertyID;
  final int? userID;
  final String? address;
  final String? companyName;
  final String createdAt;
  final String? designation;
  final String? latitude;
  final String? longitude;
  final String? mobileNumber;
  final String? pname;
  final String? propertyImageURL;
  final String? selfieWithPropertyURL;
  final String? visitingCardURL;
  final String? pemail;
  final bool wishlistStatus;
  final String? clickedAt;
  final double averageRating;

  OpportunityModel({
    required this.propertyID,
    required this.userID,
    this.address,
    this.companyName,
    required this.createdAt,
    this.designation,
    this.latitude,
    this.longitude,
    this.mobileNumber,
    this.pname,
    this.propertyImageURL,
    this.selfieWithPropertyURL,
    this.visitingCardURL,
    this.pemail,
    this.wishlistStatus = false,
    this.clickedAt,
    this.averageRating = 0.0,
  });

  factory OpportunityModel.fromJson(Map<String, dynamic> json) {
    return OpportunityModel(
      propertyID: json['PropertyID'],
      userID: json['UserID'],
      address: json['Address'],
      companyName: json['CompanyName'],
      createdAt: json['CreatedAt'],
      designation: json['Designation'],
      latitude: json['Latitude'],
      longitude: json['Longitude'],
      mobileNumber: json['MobileNumber'],
      pname: json['PName'],
      propertyImageURL: json['PropertyImageURL'] as String?,
      selfieWithPropertyURL: json['SelfieWithPropertyURL'] as String?,
      visitingCardURL: json['VisitingCardURL'] as String?,
      pemail: json['PEmail'],
      wishlistStatus: json['WishlistStatus'] ?? false,
      clickedAt: json['ClickDateTime'],
      averageRating: (json['AverageRating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
