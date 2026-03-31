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
  });
}
