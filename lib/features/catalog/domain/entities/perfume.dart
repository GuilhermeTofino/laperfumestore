class Perfume {
  final String id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> topNotes;
  final List<String> middleNotes;
  final List<String> baseNotes;
  final List<String> occasions;
  final List<String> vibes;

  const Perfume({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.topNotes,
    required this.middleNotes,
    required this.baseNotes,
    this.occasions = const [],
    this.vibes = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'topNotes': topNotes,
      'middleNotes': middleNotes,
      'baseNotes': baseNotes,
      'occasions': occasions,
      'vibes': vibes,
    };
  }

  factory Perfume.fromMap(Map<String, dynamic> map, String docId) {
    return Perfume(
      id: docId,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      topNotes: List<String>.from(map['topNotes'] ?? []),
      middleNotes: List<String>.from(map['middleNotes'] ?? []),
      baseNotes: List<String>.from(map['baseNotes'] ?? []),
      occasions: List<String>.from(map['occasions'] ?? []),
      vibes: List<String>.from(map['vibes'] ?? []),
    );
  }
}
