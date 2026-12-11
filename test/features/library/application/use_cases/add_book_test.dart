import 'package:flutter_test/flutter_test.dart';

import 'package:echoreader_flutter/features/library/application/use_cases/add_book.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/book_repository.dart';

class FakeBookRepository implements BookRepository {
  Book? addedBook;
  int addBookCallCount = 0;

  @override
  Future<Book> addBook(Book book) async {
    addBookCallCount++;
    addedBook = book;

    return Book(
      id: 1,
      authorId: book.authorId,
      title: book.title,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
    );
  }

  @override
  Future<List<Book>> getAllBooks() async => [];

  @override
  Future<Book?> getBookById(int id) async => null;

  @override
  Future<void> updateBook(Book book) async {}

  @override
  Future<void> deleteBook(int id) async {}
}

void main() {
  late FakeBookRepository repository;
  late AddBook addBook;

  setUp(() {
    repository = FakeBookRepository();
    addBook = AddBook(repository);
  });

  Book createBook(String title) {
    final now = DateTime.utc(2026, 12, 8);

    return Book(title: title, createdAt: now, updatedAt: now);
  }

  group('AddBook', () {
    test('adds a valid book through the repository', () async {
      final result = await addBook(createBook('The Hobbit'));

      expect(repository.addBookCallCount, 1);
      expect(repository.addedBook!.title, 'The Hobbit');
      expect(result.id, 1);
    });

    test('trims whitespace from the title', () async {
      await addBook(createBook('  The Hobbit  '));

      expect(repository.addedBook!.title, 'The Hobbit');
    });

    test('rejects an empty title', () async {
      await expectLater(addBook(createBook('')), throwsArgumentError);

      expect(repository.addBookCallCount, 0);
    });

    test('rejects a title containing only whitespace', () async {
      await expectLater(addBook(createBook('   \t  ')), throwsArgumentError);

      expect(repository.addBookCallCount, 0);
    });

    test('returns the book persisted by the repository', () async {
      final result = await addBook(createBook('Dune'));

      expect(result.id, 1);
      expect(result.title, 'Dune');
    });
  });
}
