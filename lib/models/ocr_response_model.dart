class OCRResponseModel {
  final String? address;
  final String? name;
  final String? designation;
  final String? company;
  final String? phone;
  final String? email;

  OCRResponseModel({
    this.address,
    this.name,
    this.designation,
    this.company,
    this.phone,
    this.email,
  });

  factory OCRResponseModel.fromJson(Map<String, dynamic> json) {
    return OCRResponseModel(
      address: json['address'],
      name: json['name'],
      designation: json['designation'],
      company: json['company'],
      phone: json['phone'],
      email: json['email'],
    );
  }
}
