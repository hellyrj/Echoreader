import 'package:flutter_test/flutter_test.dart';
import 'package:echoreader_flutter/features/library/application/services/book_import_service.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/book_repository.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/add_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/delete_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_all_books.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/update_book.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/library_controller.dart';

class FakeBookRepository implements BookRepository {
  final List<Book> _books = [];

  bool shouldThrow = false;

  @override
  Future<List<Book>> getAllBooks() async {
    if (shouldThrow) {
      throw Exception('Failed to load books');
    }

    return List.unmodifiable(_books);
  }

  @override
  Future<Book?> getBookById(int id) async {
    return _books.where((book) => book.id == id).firstOrNull;
  }

  @override
  Future<Book> addBook(Book book) async {
    if (shouldThrow) {
      throw Exception('Failed to add book');
    }

    final savedBook = Book(
      id: _books.length + 1,
      authorId: book.authorId,
      title: book.title,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
    );

    _books.add(savedBook);
    return savedBook;
  }

  @override
  Future<void> updateBook(Book book) async {
    if (shouldThrow) {
      throw Exception('Failed to update book');
    }

    final index = _books.indexWhere((item) => item.id == book.id);

    if (index == -1) {
      throw Exception('Book not found');
    }

    _books[index] = book;
  }

  @override
  Future<void> deleteBook(int id) async {
    if (shouldThrow) {
      throw Exception('Failed to delete book');
    }

    _books.removeWhere((book) => book.id == id);
  }
}

class FakeBookImportService implements BookImportService {
  @override
  Future<Book?> importBook() async {
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeBookRepository repository;
  late LibraryController controller;

  setUp(() {
    repository = FakeBookRepository();

    controller = LibraryController(
      getAllBooks: GetAllBooks(repository),
      addBook: AddBook(repository),
      updateBook: UpdateBook(repository),
      deleteBook: DeleteBook(repository),
      bookImportService: FakeBookImportService(),
    );
  });

  tearDown(() {
    controller.dispose();
  });

  test('loads books successfully', () async {
    final now = DateTime.now();

    await repository.addBook(
      Book(title: 'Clean Code', authorId: null, createdAt: now, updatedAt: now),
    );

    await controller.loadBooks();

    expect(controller.books.length, 1);
    expect(controller.books.first.title, 'Clean Code');
    expect(controller.isLoading, false);
    expect(controller.errorMessage, isNull);
  });

  test('adds a book and refreshes the library', () async {
    final now = DateTime.now();

    final book = Book(
      title: 'The Pragmatic Programmer',
      authorId: null,
      createdAt: now,
      updatedAt: now,
    );

    await controller.addBook(book);

    expect(controller.books.length, 1);
    expect(controller.books.first.title, 'The Pragmatic Programmer');
    expect(controller.books.first.id, isNotNull);
    expect(controller.isLoading, false);
    expect(controller.errorMessage, isNull);
  });

  test('updates a book and refreshes the library', () async {
    final now = DateTime.now();

    final savedBook = await repository.addBook(
      Book(title: 'Clean Code', authorId: null, createdAt: now, updatedAt: now),
    );

    final updatedBook = Book(
      id: savedBook.id,
      title: 'Clean Code: Updated Edition',
      authorId: null,
      createdAt: savedBook.createdAt,
      updatedAt: now.add(const Duration(minutes: 5)),
    );

    await controller.updateBook(updatedBook);

    expect(controller.books.length, 1);
    expect(controller.books.first.title, 'Clean Code: Updated Edition');
    expect(controller.books.first.id, savedBook.id);
    expect(controller.errorMessage, isNull);
  });

  test('deletes a book and refreshes the library', () async {
    final now = DateTime.now();

    final savedBook = await repository.addBook(
      Book(title: 'Clean Code', authorId: null, createdAt: now, updatedAt: now),
    );

    await controller.deleteBook(savedBook.id!);

    expect(controller.books, isEmpty);
    expect(controller.isLoading, false);
    expect(controller.errorMessage, isNull);
  });

  test('handles errors when loading books', () async {
    repository.shouldThrow = true;

    await expectLater(controller.loadBooks(), throwsException);

    expect(controller.isLoading, false);
    expect(controller.errorMessage, isNotNull);
    expect(controller.errorMessage, contains('Failed to load books'));
  });
}
