import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class UpdateBook {
  final BookRepository _repository;

  UpdateBook(this._repository);

  Future<void> call(Book book) async {
    if (book.id == null || book.id! <= 0) {
      throw ArgumentError('A valid book ID is required.');
    }

    final title = book.title.trim();

    if (title.isEmpty) {
      throw ArgumentError('Book title cannot be empty.');
    }

    final updatedBook = Book(
      id: book.id,
      authorId: book.authorId,
      title: title,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: DateTime.now(),
    );

    await _repository.updateBook(updatedBook);
  }
}
