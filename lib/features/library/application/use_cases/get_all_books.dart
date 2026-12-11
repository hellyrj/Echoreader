import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class GetAllBooks {
  final BookRepository _repository;

  GetAllBooks(this._repository);

  Future<List<Book>> call() {
    return _repository.getAllBooks();
  }
}
