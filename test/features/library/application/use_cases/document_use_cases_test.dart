import 'package:flutter_test/flutter_test.dart';

import 'package:echoreader_flutter/features/library/application/use_cases/get_documents_for_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_document_by_id.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/delete_document.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/document_repository.dart';

class FakeDocumentRepository implements DocumentRepository {
  final List<BookDocument> documents = [];
  int? deletedId;

  @override
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async {
    return documents.where((document) => document.bookId == bookId).toList();
  }

  @override
  Future<BookDocument?> getDocumentById(int id) async {
    for (final document in documents) {
      if (document.id == id) return document;
    }
    return null;
  }

  @override
  Future<BookDocument> addDocument(BookDocument document) async {
    documents.add(document);
    return document;
  }

  @override
  Future<void> deleteDocument(int id) async {
    deletedId = id;
  }
}

void main() {
  late FakeDocumentRepository repository;

  setUp(() {
    repository = FakeDocumentRepository();

    repository.documents.addAll([
      BookDocument(
        id: 1,
        bookId: 10,
        filePath: '/documents/book1.epub',
        format: 'EPUB',
        fileSize: 2048,
        importedAt: DateTime(2026, 12, 8),
      ),
      BookDocument(
        id: 2,
        bookId: 20,
        filePath: '/documents/book2.pdf',
        format: 'PDF',
        fileSize: 4096,
        importedAt: DateTime(2026, 12, 8),
      ),
    ]);
  });

  group('GetDocumentsForBook', () {
    late GetDocumentsForBook useCase;

    setUp(() {
      useCase = GetDocumentsForBook(repository);
    });

    test('returns documents belonging to a book', () async {
      final result = await useCase(10);

      expect(result.length, 1);
      expect(result.first.id, 1);
    });

    test('returns an empty list when no documents exist', () async {
      final result = await useCase(30);

      expect(result, isEmpty);
    });

    test('rejects an invalid book ID', () {
      expect(() => useCase(0), throwsA(isA<ArgumentError>()));
    });
  });

  group('GetDocumentById', () {
    late GetDocumentById useCase;

    setUp(() {
      useCase = GetDocumentById(repository);
    });

    test('returns a document by ID', () async {
      final result = await useCase(1);

      expect(result, isNotNull);
      expect(result!.filePath, '/documents/book1.epub');
    });

    test('returns null when document does not exist', () async {
      final result = await useCase(999);

      expect(result, isNull);
    });

    test('rejects an invalid document ID', () {
      expect(() => useCase(0), throwsA(isA<ArgumentError>()));
    });
  });

  group('DeleteDocument', () {
    late DeleteDocument useCase;

    setUp(() {
      useCase = DeleteDocument(repository);
    });

    test('delegates deletion to the repository', () async {
      await useCase(1);

      expect(repository.deletedId, 1);
    });

    test('rejects an invalid document ID', () {
      expect(() => useCase(0), throwsA(isA<ArgumentError>()));

      expect(repository.deletedId, isNull);
    });
  });
}
