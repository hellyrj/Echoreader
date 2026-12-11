import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class GetBookById {
  final BookRepository _repository;

  GetBookById(this._repository);

  Future<Book?> call(int id) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Must be positive.');
    }

    return _repository.getBookById(id);
  }
}
