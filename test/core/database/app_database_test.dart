import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:echoreader_flutter/core/database/app_database.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: AppDatabase.createTables,
        version: 1,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Echoreader database schema', () {
    test('creates all seven tables', () async {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master "
        "WHERE type = 'table' AND name NOT LIKE 'sqlite_%' "
        "ORDER BY name",
      );

      final tableNames = result.map((row) => row['name'] as String).toSet();

      expect(
        tableNames,
        containsAll({
          'authors',
          'books',
          'documents',
          'reading_progress',
          'annotations',
          'vocabulary_words',
          'vocabulary_occurrences',
        }),
      );

      expect(tableNames.length, 7);
    });

    test('enables foreign key enforcement', () async {
      final result = await db.rawQuery('PRAGMA foreign_keys');

      expect(result.first.values.first, 1);
    });

    test('prevents duplicate document file paths', () async {
      final authorId = await db.insert('authors', {'name': 'J. R. R. Tolkien'});

      final bookId = await db.insert('books', {
        'author_id': authorId,
        'title': 'The Hobbit',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      final document = {
        'book_id': bookId,
        'file_path': '/books/hobbit.epub',
        'format': 'EPUB',
        'file_size': 1000,
        'imported_at': '2026-12-07T10:00:00Z',
      };

      await db.insert('documents', document);

      expect(
        () => db.insert('documents', document),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('cascades book deletion to dependent records', () async {
      final authorId = await db.insert('authors', {'name': 'J. R. R. Tolkien'});

      final bookId = await db.insert('books', {
        'author_id': authorId,
        'title': 'The Hobbit',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      final documentId = await db.insert('documents', {
        'book_id': bookId,
        'file_path': '/books/hobbit.epub',
        'format': 'EPUB',
        'file_size': 1000,
        'imported_at': '2026-12-07T10:00:00Z',
      });

      await db.insert('reading_progress', {
        'document_id': documentId,
        'locator': '{"type":"epub","cfi":"sample"}',
        'progress': 25.0,
        'updated_at': '2026-12-07T10:00:00Z',
      });

      await db.delete('books', where: 'id = ?', whereArgs: [bookId]);

      final documents = await db.query('documents');
      final progress = await db.query('reading_progress');

      expect(documents, isEmpty);
      expect(progress, isEmpty);
    });

    test('rejects a document with an invalid book ID', () async {
      expect(
        () => db.insert('documents', {
          'book_id': 999,
          'file_path': '/books/invalid.epub',
          'format': 'EPUB',
          'file_size': 1000,
          'imported_at': '2026-12-07T10:00:00Z',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });
    test('rejects reading progress above 100 percent', () async {
      final authorId = await db.insert('authors', {'name': 'Test Author'});

      final bookId = await db.insert('books', {
        'author_id': authorId,
        'title': 'Test Book',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      final documentId = await db.insert('documents', {
        'book_id': bookId,
        'file_path': '/books/test.epub',
        'format': 'EPUB',
        'file_size': 1000,
        'imported_at': '2026-12-07T10:00:00Z',
      });

      expect(
        () => db.insert('reading_progress', {
          'document_id': documentId,
          'locator': '{"type":"epub","cfi":"sample"}',
          'progress': 120.0,
          'updated_at': '2026-12-07T10:00:00Z',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });
    test('rejects invalid annotation types', () async {
      final authorId = await db.insert('authors', {'name': 'Test Author'});

      final bookId = await db.insert('books', {
        'author_id': authorId,
        'title': 'Test Book',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      final documentId = await db.insert('documents', {
        'book_id': bookId,
        'file_path': '/books/annotation-test.epub',
        'format': 'EPUB',
        'file_size': 1000,
        'imported_at': '2026-12-07T10:00:00Z',
      });

      expect(
        () => db.insert('annotations', {
          'document_id': documentId,
          'type': 'comment',
          'start_locator': '{"cfi":"sample"}',
          'created_at': '2026-12-07T10:00:00Z',
          'updated_at': '2026-12-07T10:00:00Z',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('prevents duplicate vocabulary words in the same language', () async {
      await db.insert('vocabulary_words', {
        'word': 'Beautiful',
        'normalized_word': 'beautiful',
        'language': 'English',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      expect(
        () => db.insert('vocabulary_words', {
          'word': 'beautiful',
          'normalized_word': 'beautiful',
          'language': 'English',
          'created_at': '2026-12-07T10:00:00Z',
          'updated_at': '2026-12-07T10:00:00Z',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('cascades document deletion to vocabulary occurrences', () async {
      final authorId = await db.insert('authors', {'name': 'Test Author'});

      final bookId = await db.insert('books', {
        'author_id': authorId,
        'title': 'Test Book',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      final documentId = await db.insert('documents', {
        'book_id': bookId,
        'file_path': '/books/vocabulary-test.epub',
        'format': 'EPUB',
        'file_size': 1000,
        'imported_at': '2026-12-07T10:00:00Z',
      });

      final wordId = await db.insert('vocabulary_words', {
        'word': 'Architecture',
        'normalized_word': 'architecture',
        'language': 'English',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      await db.insert('vocabulary_occurrences', {
        'word_id': wordId,
        'document_id': documentId,
        'locator': '{"type":"epub","cfi":"sample"}',
        'context': 'Software architecture',
        'created_at': '2026-12-07T10:00:00Z',
      });

      await db.delete('documents', where: 'id = ?', whereArgs: [documentId]);

      final occurrences = await db.query('vocabulary_occurrences');

      expect(occurrences, isEmpty);

      // The shared vocabulary word itself should remain.
      final words = await db.query('vocabulary_words');

      expect(words.length, 1);
    });

    test('prevents deleting an author referenced by books', () async {
      final authorId = await db.insert('authors', {'name': 'J. R. R. Tolkien'});

      await db.insert('books', {
        'author_id': authorId,
        'title': 'The Hobbit',
        'created_at': '2026-12-07T10:00:00Z',
        'updated_at': '2026-12-07T10:00:00Z',
      });

      expect(
        () => db.delete('authors', where: 'id = ?', whereArgs: [authorId]),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
