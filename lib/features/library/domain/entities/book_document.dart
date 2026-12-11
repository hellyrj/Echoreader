class BookDocument {
  final int? id;
  final int bookId;
  final String filePath;
  final String format;
  final int fileSize;
  final String? checksum;
  final DateTime importedAt;

  const BookDocument({
    this.id,
    required this.bookId,
    required this.filePath,
    required this.format,
    required this.fileSize,
    this.checksum,
    required this.importedAt,
  });
}
