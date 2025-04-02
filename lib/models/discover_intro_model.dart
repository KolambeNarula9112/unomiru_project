class Tag {
  final int tagId;
  final String tagName;
  final String title;

  Tag({required this.tagId, required this.tagName, required this.title});

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      tagId: json['TagId'],
      tagName: json['TagName'],
      title: json['Title'],
    );
  }
}