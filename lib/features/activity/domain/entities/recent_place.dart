class RecentPlace {
  const RecentPlace({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.cityId,
    required this.viewedAt,
  });

  final String id;
  final String type;
  final String title;
  final String subtitle;
  final String image;
  final String cityId;
  final DateTime viewedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'subtitle': subtitle,
    'image': image,
    'cityId': cityId,
    'viewedAt': viewedAt.toIso8601String(),
  };

  factory RecentPlace.fromJson(Map<String, Object?> json) => RecentPlace(
    id: json['id']! as String,
    type: json['type']! as String,
    title: json['title']! as String,
    subtitle: json['subtitle']! as String,
    image: json['image']! as String,
    cityId: json['cityId']! as String,
    viewedAt: DateTime.parse(json['viewedAt']! as String),
  );
}
