class Book {
  final int? id;
  final int? authorId;
  final String title;
  final String? description;
  final String? coverPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Book({
    this.id,
    this.authorId,
    required this.title,
    this.description,
    this.coverPath,
    required this.createdAt,
    required this.updatedAt,
  });
}
//? this stand to show if an attribute is nullable or not
