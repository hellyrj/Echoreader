import 'package:flutter_test/flutter_test.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/document_repository.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_documents_for_book.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/document_controller.dart';
import 'package:echoreader_flutter/features/library/application/services/document_import_service.dart';

class FakeDocumentRepository implements DocumentRepository {
  List<BookDocument> documents = [];
  int? requestedBookId;
  bool shouldThrow = false;

  @override
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async {
    requestedBookId = bookId;

    if (shouldThrow) {
      throw Exception('Failed to load documents');
    }

    return documents;
  }

  @override
  Future<BookDocument?> getDocumentById(int id) async => null;

  @override
  Future<BookDocument> addDocument(BookDocument document) async => document;

  @override
  Future<void> deleteDocument(int id) async {}
}

void main() {
  late FakeDocumentRepository repository;
  late FakeDocumentImportService importService;
  late DocumentController controller;

  final testDocument = BookDocument(
    id: 1,
    bookId: 10,
    filePath: '/documents/book_10/sample.epub',
    format: 'EPUB',
    fileSize: 2048,
    importedAt: DateTime(2026, 12, 11),
  );

  setUp(() {
    repository = FakeDocumentRepository();
    importService = FakeDocumentImportService();
    controller = DocumentController(
      getDocumentsForBook: GetDocumentsForBook(repository),
      documentImportService: importService,
    );
  });

  tearDown(() {
    controller.dispose();
  });

  test('loads documents belonging to the requested book', () async {
    repository.documents = [testDocument];

    await controller.loadDocuments(10);

    expect(repository.requestedBookId, 10);
    expect(controller.documents, [testDocument]);
    expect(controller.isLoading, false);
    expect(controller.errorMessage, isNull);
  });

  test('returns an unmodifiable document list', () async {
    repository.documents = [testDocument];

    await controller.loadDocuments(10);

    expect(
      () => controller.documents.add(testDocument),
      throwsUnsupportedError,
    );
  });

  test('handles errors when loading documents', () async {
    repository.shouldThrow = true;

    await expectLater(controller.loadDocuments(10), throwsA(isA<Exception>()));

    expect(controller.errorMessage, contains('Failed to load documents'));
    expect(controller.isLoading, false);
  });
}

class FakeDocumentImportService implements DocumentImportService {
  BookDocument? documentToReturn;
  bool shouldThrow = false;
  int? requestedBookId;

  @override
  Future<BookDocument?> importDocument({required int bookId}) async {
    requestedBookId = bookId;

    if (shouldThrow) {
      throw Exception('Failed to import document');
    }

    return documentToReturn;
  }
}
