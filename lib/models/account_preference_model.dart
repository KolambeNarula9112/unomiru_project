class AccountPreferenceModel {
  final String? email;
  final String? countryCode;
  final String? phoneNumber;

  AccountPreferenceModel({
    this.email,
    this.countryCode,
    this.phoneNumber,
  });

  factory AccountPreferenceModel.fromMap(Map<String, dynamic> map) {
    return AccountPreferenceModel(
      email: map['email'],
      countryCode: map['countryCode'],
      phoneNumber: map['phoneNumber'],
    );
  }
}
