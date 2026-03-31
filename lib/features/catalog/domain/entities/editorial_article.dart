class EditorialArticle {
  final String id;
  final String title;
  final String category;
  final String content;
  final String imageUrl;
  final DateTime date;
  final String author;

  const EditorialArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.imageUrl,
    required this.date,
    required this.author,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'content': content,
      'imageUrl': imageUrl,
      'date': date.toIso8601String(),
      'author': author,
    };
  }

  factory EditorialArticle.fromMap(Map<String, dynamic> map, String docId) {
    return EditorialArticle(
      id: docId,
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      date: map['date'] != null 
          ? DateTime.parse(map['date']) 
          : DateTime.now(),
      author: map['author'] ?? '',
    );
  }
}
