import '../../domain/repositories/document_repository.dart';

class DeleteDocument {
  final DocumentRepository _repository;

  DeleteDocument(this._repository);

  Future<void> call(int id) {
    if (id <= 0) {
      throw ArgumentError('Document ID must be a positive number.');
    }

    return _repository.deleteDocument(id);
  }
}
