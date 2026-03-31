class PromoBanner {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;

  const PromoBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
    };
  }

  factory PromoBanner.fromMap(Map<String, dynamic> map, String docId) {
    return PromoBanner(
      id: docId,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
