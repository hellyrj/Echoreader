import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class AddBook {
  //dependency inversion
  final BookRepository _repository;

  AddBook(this._repository);

  Future<Book> call(Book book) async {
    final normalizedTitle = book.title.trim();

    if (normalizedTitle.isEmpty) {
      throw ArgumentError('Book title cannot be empty.');
    }

    final validatedBook = Book(
      authorId: book.authorId,
      title: normalizedTitle,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
    );

    return _repository.addBook(validatedBook);
  }
}
