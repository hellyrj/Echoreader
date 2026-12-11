import 'package:flutter_test/flutter_test.dart';

import 'package:echoreader_flutter/features/library/application/use_cases/get_all_books.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_book_by_id.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/update_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/delete_book.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/book_repository.dart';

class FakeBookRepository implements BookRepository {
  final List<Book> books = [];
  int deleteCallCount = 0;
  Book? updatedBook;

  @override
  Future<List<Book>> getAllBooks() async => books;

  @override
  Future<Book?> getBookById(int id) async {
    try {
      return books.firstWhere((book) => book.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Book> addBook(Book book) async {
    final saved = Book(
      id: books.length + 1,
      authorId: book.authorId,
      title: book.title,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
    );

    books.add(saved);
    return saved;
  }

  @override
  Future<void> updateBook(Book book) async {
    updatedBook = book;

    final index = books.indexWhere((item) => item.id == book.id);

    if (index >= 0) {
      books[index] = book;
    }
  }

  @override
  Future<void> deleteBook(int id) async {
    deleteCallCount++;
    books.removeWhere((book) => book.id == id);
  }
}

void main() {
  late FakeBookRepository repository;

  setUp(() {
    repository = FakeBookRepository();
  });

  Book createBook({int? id, String title = 'The Hobbit'}) {
    final now = DateTime.utc(2026, 12, 8);

    return Book(id: id, title: title, createdAt: now, updatedAt: now);
  }

  group('GetAllBooks', () {
    test('returns all books from repository', () async {
      await repository.addBook(createBook());
      await repository.addBook(createBook(title: 'Dune'));

      final result = await GetAllBooks(repository)();

      expect(result.length, 2);
    });
  });

  group('GetBookById', () {
    test('returns book for valid ID', () async {
      await repository.addBook(createBook());

      final result = await GetBookById(repository)(1);

      expect(result?.title, 'The Hobbit');
    });

    test('rejects non-positive IDs', () async {
      expect(() => GetBookById(repository)(0), throwsArgumentError);
    });
  });

  group('UpdateBook', () {
    test('trims title and updates timestamp', () async {
      final book = createBook(id: 1, title: '  Revised Book  ');

      await UpdateBook(repository)(book);

      expect(repository.updatedBook?.title, 'Revised Book');
      expect(repository.updatedBook!.updatedAt.isAfter(book.updatedAt), isTrue);
    });

    test('rejects book without ID', () async {
      expect(() => UpdateBook(repository)(createBook()), throwsArgumentError);
    });

    test('rejects blank title', () async {
      expect(
        () => UpdateBook(repository)(createBook(id: 1, title: '   ')),
        throwsArgumentError,
      );
    });
  });

  group('DeleteBook', () {
    test('delegates deletion to repository', () async {
      await repository.addBook(createBook());

      await DeleteBook(repository)(1);

      expect(repository.deleteCallCount, 1);
      expect(repository.books, isEmpty);
    });

    test('rejects non-positive IDs', () async {
      expect(() => DeleteBook(repository)(-1), throwsArgumentError);

      expect(repository.deleteCallCount, 0);
    });
  });
}
