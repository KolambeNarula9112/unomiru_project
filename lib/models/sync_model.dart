// Handle the offline data sync model
class SyncModel {
  final String visitngCardBase64;
  final String selfiePicBase64;
  final String properPicBase64;
  final DateTime clickedAt;

  SyncModel({
    required this.visitngCardBase64,
    required this.selfiePicBase64,
    required this.properPicBase64,
    required this.clickedAt,
  });

  factory SyncModel.fromJson(Map<String, dynamic> json) {
    return SyncModel(
      visitngCardBase64: json['visitngCardbase64'],
      selfiePicBase64: json['selfiePicbase64'],
      properPicBase64: json['properTypicbase64'],
      clickedAt: DateTime.parse(json['clickedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visitngCardbase64': visitngCardBase64,
      'selfiePicbase64': selfiePicBase64,
      'properTypicbase64': properPicBase64,
      'clickedAt': clickedAt.toIso8601String(),
    };
  }
}
