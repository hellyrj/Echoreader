import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:echoreader_flutter/core/database/app_database.dart';
import 'package:echoreader_flutter/features/library/data/repositories/document_repository_impl.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';

void main() {
  late Database database;
  late DocumentRepositoryImpl repository;
  late int bookId;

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

    repository = DocumentRepositoryImpl(database: database);

    final now = DateTime.now().toIso8601String();

    bookId = await database.insert('books', {
      'title': 'Test Book',
      'created_at': now,
      'updated_at': now,
    });
  });

  tearDown(() async {
    await database.close();
  });

  BookDocument createDocument({
    int? id,
    String filePath = '/documents/test.epub',
    String format = 'EPUB',
  }) {
    return BookDocument(
      id: id,
      bookId: bookId,
      filePath: filePath,
      format: format,
      fileSize: 2048,
      checksum: 'test-checksum',
      importedAt: DateTime(2026, 12, 8),
    );
  }

  group('DocumentRepositoryImpl', () {
    test('adds a document and returns its generated ID', () async {
      final document = await repository.addDocument(createDocument());

      expect(document.id, isNotNull);
      expect(document.bookId, bookId);
      expect(document.filePath, '/documents/test.epub');
      expect(document.format, 'EPUB');
    });

    test('retrieves documents belonging to a book', () async {
      await repository.addDocument(createDocument());

      await repository.addDocument(
        createDocument(filePath: '/documents/test.pdf', format: 'PDF'),
      );

      final documents = await repository.getDocumentsForBook(bookId);

      expect(documents, hasLength(2));
    });

    test('returns an empty list when a book has no documents', () async {
      final documents = await repository.getDocumentsForBook(bookId);

      expect(documents, isEmpty);
    });

    test('retrieves a document by ID', () async {
      final added = await repository.addDocument(createDocument());

      final document = await repository.getDocumentById(added.id!);

      expect(document, isNotNull);
      expect(document!.id, added.id);
      expect(document.filePath, added.filePath);
    });

    test('returns null for a missing document', () async {
      final document = await repository.getDocumentById(999);

      expect(document, isNull);
    });

    test('deletes a document', () async {
      final added = await repository.addDocument(createDocument());

      await repository.deleteDocument(added.id!);

      final document = await repository.getDocumentById(added.id!);

      expect(document, isNull);
    });

    test('rejects documents with an invalid book ID', () async {
      final document = BookDocument(
        bookId: 999,
        filePath: '/documents/invalid.epub',
        format: 'EPUB',
        fileSize: 1024,
        importedAt: DateTime.now(),
      );

      await expectLater(
        repository.addDocument(document),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('rejects duplicate file paths', () async {
      await repository.addDocument(createDocument());

      expect(
        () => repository.addDocument(createDocument()),
        throwsA(isA<DatabaseException>()),
      );
    });
  });
}
