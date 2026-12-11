import '../entities/book_document.dart';

// deleting and editing are responsibilities of file system not database repositeries so they will be implemented in the data layer
abstract interface class DocumentRepository {
  Future<List<BookDocument>> getDocumentsForBook(int bookId);

  Future<BookDocument?> getDocumentById(int id);

  Future<BookDocument> addDocument(BookDocument document);

  Future<void> deleteDocument(int id);
}
