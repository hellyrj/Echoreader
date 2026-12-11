import '../../domain/entities/book_document.dart';
import '../../domain/repositories/document_repository.dart';

class AddDocument {
  final DocumentRepository _repository;

  AddDocument(this._repository);

  Future<BookDocument> call(BookDocument document) async {
    if (document.bookId <= 0) {
      throw ArgumentError('Book ID must be a positive number.');
    }

    final filePath = document.filePath.trim();

    if (filePath.isEmpty) {
      throw ArgumentError('Document file path cannot be empty.');
    }

    final format = document.format.trim().toUpperCase();

    if (format != 'EPUB' && format != 'PDF') {
      throw ArgumentError('Document format must be EPUB or PDF.');
    }

    if (document.fileSize < 0) {
      throw ArgumentError('Document file size cannot be negative.');
    }

    final validatedDocument = BookDocument(
      bookId: document.bookId,
      filePath: filePath,
      format: format,
      fileSize: document.fileSize,
      checksum: document.checksum,
      importedAt: document.importedAt,
    );

    return _repository.addDocument(validatedDocument);
  }
}
