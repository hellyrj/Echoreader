import 'package:flutter_test/flutter_test.dart';

import 'package:echoreader_flutter/features/library/application/use_cases/add_document.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/document_repository.dart';

class FakeDocumentRepository implements DocumentRepository {
  BookDocument? addedDocument;

  @override
  Future<BookDocument> addDocument(BookDocument document) async {
    addedDocument = document;

    return BookDocument(
      id: 1,
      bookId: document.bookId,
      filePath: document.filePath,
      format: document.format,
      fileSize: document.fileSize,
      checksum: document.checksum,
      importedAt: document.importedAt,
    );
  }

  @override
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async => [];

  @override
  Future<BookDocument?> getDocumentById(int id) async => null;

  @override
  Future<void> deleteDocument(int id) async {}
}

void main() {
  late FakeDocumentRepository repository;
  late AddDocument addDocument;

  setUp(() {
    repository = FakeDocumentRepository();
    addDocument = AddDocument(repository);
  });

  BookDocument createDocument({
    int bookId = 1,
    String filePath = '/documents/test.epub',
    String format = 'EPUB',
    int fileSize = 2048,
  }) {
    return BookDocument(
      bookId: bookId,
      filePath: filePath,
      format: format,
      fileSize: fileSize,
      importedAt: DateTime(2026, 12, 8),
    );
  }

  test('adds a valid document', () async {
    final result = await addDocument(createDocument());

    expect(result.id, 1);
    expect(repository.addedDocument, isNotNull);
  });

  test('trims the file path', () async {
    await addDocument(createDocument(filePath: '  /documents/test.epub  '));

    expect(repository.addedDocument!.filePath, '/documents/test.epub');
  });

  test('normalizes format to uppercase', () async {
    await addDocument(createDocument(format: 'pdf'));

    expect(repository.addedDocument!.format, 'PDF');
  });

  test('rejects an invalid book ID', () async {
    await expectLater(
      addDocument(createDocument(bookId: 0)),
      throwsA(isA<ArgumentError>()),
    );

    expect(repository.addedDocument, isNull);
  });

  test('rejects an empty file path', () async {
    await expectLater(
      addDocument(createDocument(filePath: '   ')),
      throwsA(isA<ArgumentError>()),
    );

    expect(repository.addedDocument, isNull);
  });

  test('rejects an unsupported format', () async {
    await expectLater(
      addDocument(createDocument(format: 'DOCX')),
      throwsA(isA<ArgumentError>()),
    );

    expect(repository.addedDocument, isNull);
  });

  test('rejects a negative file size', () async {
    await expectLater(
      addDocument(createDocument(fileSize: -1)),
      throwsA(isA<ArgumentError>()),
    );

    expect(repository.addedDocument, isNull);
  });
}
