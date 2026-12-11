import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:echoreader_flutter/core/database/app_database.dart';
import 'package:echoreader_flutter/features/library/data/repositories/book_repository_impl.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';

void main() {
  late Database database;
  late BookRepositoryImpl repository;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: AppDatabase.createTables,
      ),
    );

    repository = BookRepositoryImpl(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  Book createBook({String title = 'The Hobbit', int? authorId}) {
    final now = DateTime.utc(2026, 12, 7);

    return Book(
      authorId: authorId,
      title: title,
      description: 'A fantasy novel',
      coverPath: '/covers/hobbit.jpg',
      createdAt: now,
      updatedAt: now,
    );
  }

  group('BookRepositoryImpl', () {
    test('adds a book and returns its generated ID', () async {
      final savedBook = await repository.addBook(createBook());

      expect(savedBook.id, isNotNull);
      expect(savedBook.title, 'The Hobbit');
    });

    test('retrieves all books', () async {
      await repository.addBook(createBook());
      await repository.addBook(createBook(title: 'Dune'));

      final books = await repository.getAllBooks();

      expect(books.length, 2);
      expect(
        books.map((book) => book.title),
        containsAll(['The Hobbit', 'Dune']),
      );
    });

    test('retrieves a book by ID', () async {
      final savedBook = await repository.addBook(createBook());

      final result = await repository.getBookById(savedBook.id!);

      expect(result, isNotNull);
      expect(result!.title, 'The Hobbit');
    });

    test('returns null for a nonexistent book', () async {
      final result = await repository.getBookById(999);

      expect(result, isNull);
    });

    test('updates book metadata', () async {
      final savedBook = await repository.addBook(createBook());

      final updatedBook = Book(
        id: savedBook.id,
        authorId: savedBook.authorId,
        title: 'The Hobbit - Revised',
        description: savedBook.description,
        coverPath: savedBook.coverPath,
        createdAt: savedBook.createdAt,
        updatedAt: DateTime.utc(2026, 12, 8),
      );

      await repository.updateBook(updatedBook);

      final result = await repository.getBookById(savedBook.id!);

      expect(result!.title, 'The Hobbit - Revised');
    });

    test('rejects updating a book without an ID', () async {
      expect(() => repository.updateBook(createBook()), throwsArgumentError);
    });

    test('deletes a book', () async {
      final savedBook = await repository.addBook(createBook());

      await repository.deleteBook(savedBook.id!);

      final result = await repository.getBookById(savedBook.id!);

      expect(result, isNull);
    });

    test('preserves nullable author and metadata', () async {
      final savedBook = await repository.addBook(
        Book(
          title: 'Unknown Author Book',
          createdAt: DateTime.utc(2026, 12, 7),
          updatedAt: DateTime.utc(2026, 12, 7),
        ),
      );

      final result = await repository.getBookById(savedBook.id!);

      expect(result!.authorId, isNull);
      expect(result.description, isNull);
      expect(result.coverPath, isNull);
    });
  });
}
