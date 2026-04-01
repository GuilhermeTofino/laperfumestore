class OlfativeNote {
  final String name;
  final String description;
  final String imageUrl;

  const OlfativeNote({
    required this.name,
    required this.description,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
    };
  }

  factory OlfativeNote.fromMap(Map<String, dynamic> map) {
    return OlfativeNote(
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}

