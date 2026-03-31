import '../../domain/entities/perfume.dart';

class PerfumeModel extends Perfume {
  const PerfumeModel({
    required super.id,
    required super.name,
    required super.brand,
    required super.description,
    required super.price,
    required super.imageUrl,
    required super.topNotes,
    required super.middleNotes,
    required super.baseNotes,
  });

  factory PerfumeModel.fromJson(Map<String, dynamic> json) {
    return PerfumeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String? ?? 'Desconhecida',
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      topNotes: List<String>.from(json['topNotes'] ?? []),
      middleNotes: List<String>.from(json['middleNotes'] ?? []),
      baseNotes: List<String>.from(json['baseNotes'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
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
    };
  }

  factory PerfumeModel.fromEntity(Perfume entity) {
    return PerfumeModel(
      id: entity.id,
      name: entity.name,
      brand: entity.brand,
      description: entity.description,
      price: entity.price,
      imageUrl: entity.imageUrl,
      topNotes: entity.topNotes,
      middleNotes: entity.middleNotes,
      baseNotes: entity.baseNotes,
    );
  }
}
