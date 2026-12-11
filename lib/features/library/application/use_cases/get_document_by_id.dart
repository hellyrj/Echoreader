import '../../domain/entities/book_document.dart';
import '../../domain/repositories/document_repository.dart';

class GetDocumentById {
  final DocumentRepository _repository;

  GetDocumentById(this._repository);

  Future<BookDocument?> call(int id) {
    if (id <= 0) {
      throw ArgumentError('Document ID must be a positive number.');
    }

    return _repository.getDocumentById(id);
  }
}
