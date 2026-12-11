import '../../domain/entities/book_document.dart';
import '../../domain/repositories/document_repository.dart';

class GetDocumentsForBook {
  final DocumentRepository _repository;

  GetDocumentsForBook(this._repository);

  Future<List<BookDocument>> call(int bookId) {
    if (bookId <= 0) {
      throw ArgumentError('Book ID must be a positive number.');
    }

    return _repository.getDocumentsForBook(bookId);
  }
}
