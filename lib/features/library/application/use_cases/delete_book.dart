import '../../domain/repositories/book_repository.dart';

class DeleteBook {
  final BookRepository _repository;

  DeleteBook(this._repository);

  Future<void> call(int id) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Must be positive.');
    }

    await _repository.deleteBook(id);
  }
}
