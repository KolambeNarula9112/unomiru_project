class Guest {
  final dynamic avgPropertyRating;
  final dynamic buttonTitle;
  final String buttonURL;
  final bool canView360;
  final dynamic categoryID;
  final String categoryTitle;
  final dynamic city;
  final dynamic country;
  final String createdDate;
  final bool isActive;
  final bool isDeleted;
  final bool isPermission;
  final dynamic modifiedDate;
  final dynamic partOfPackage;
  final dynamic propertyDescription;
  final String propertyImageURL;
  final String propertyName;
  final int sortOrder;
  final dynamic state;
  final dynamic subCategoryID;
  final int vr360ID;

  Guest({
    required this.avgPropertyRating,
    required this.buttonTitle,
    required this.buttonURL,
    required this.canView360,
    required this.categoryID,
    required this.categoryTitle,
    required this.city,
    required this.country,
    required this.createdDate,
    required this.isActive,
    required this.isDeleted,
    required this.isPermission,
    required this.modifiedDate,
    required this.partOfPackage,
    required this.propertyDescription,
    required this.propertyImageURL,
    required this.propertyName,
    required this.sortOrder,
    required this.state,
    required this.subCategoryID,
    required this.vr360ID,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      avgPropertyRating: json['AvgPropertyRating'],
      buttonTitle: json['ButtonTitle'],
      buttonURL: json['ButtonURL'],
      canView360: json['CanView360'],
      categoryID: json['CategoryID'],
      categoryTitle: json['CategoryTitle'],
      city: json['City'],
      country: json['Country'],
      createdDate: json['CreatedDate'],
      isActive: json['IsActive'],
      isDeleted: json['IsDeleted'],
      isPermission: json['IsPermission'],
      modifiedDate: json['ModifiedDate'],
      partOfPackage: json['PartofPackage'],
      propertyDescription: json['PropertyDescription'],
      propertyImageURL: json['PropertyImageURL'],
      propertyName: json['PropertyName'],
      sortOrder: json['SortOrder'],
      state: json['State'],
      subCategoryID: json['SubCategoryID'],
      vr360ID: json['VR360ID'],
    );
  }
}