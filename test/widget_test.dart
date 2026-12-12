import 'package:flutter_test/flutter_test.dart';
import 'package:echoreader_flutter/features/library/application/services/book_import_service.dart';
import 'package:echoreader_flutter/app/app.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/book_repository.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/document_repository.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/add_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/delete_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_all_books.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_documents_for_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/update_book.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/library_controller.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/document_controller.dart';
import 'package:echoreader_flutter/features/library/application/services/document_import_service.dart';

import 'dart:io';

import 'package:echoreader_flutter/core/storage/document_storage_service.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_document_by_id.dart';
import 'package:echoreader_flutter/features/reader/application/use_cases/open_document.dart';
import 'package:echoreader_flutter/features/reader/presentation/controllers/reader_controller.dart';

class FakeBookRepository implements BookRepository {
  @override
  Future<List<Book>> getAllBooks() async => [];

  @override
  Future<Book?> getBookById(int id) async => null;

  @override
  Future<Book> addBook(Book book) async => book;

  @override
  Future<void> updateBook(Book book) async {}

  @override
  Future<void> deleteBook(int id) async {}
}

class FakeDocumentImportService implements DocumentImportService {
  @override
  Future<BookDocument?> importDocument({required int bookId}) async {
    return null;
  }
}

class FakeDocumentRepository implements DocumentRepository {
  @override
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async => [];

  @override
  Future<BookDocument?> getDocumentById(int id) async => null;

  @override
  Future<BookDocument> addDocument(BookDocument document) async => document;

  @override
  Future<void> deleteDocument(int id) async {}
}

class FakeBookImportService implements BookImportService {
  @override
  Future<Book?> importBook() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Echoreader displays the empty library state', (
    WidgetTester tester,
  ) async {
    final bookRepository = FakeBookRepository();
    final documentRepository = FakeDocumentRepository();

    final libraryController = LibraryController(
      getAllBooks: GetAllBooks(bookRepository),
      addBook: AddBook(bookRepository),
      updateBook: UpdateBook(bookRepository),
      deleteBook: DeleteBook(bookRepository),
      bookImportService: FakeBookImportService(),
    );

    final documentController = DocumentController(
      getDocumentsForBook: GetDocumentsForBook(documentRepository),
      documentImportService: FakeDocumentImportService(),
    );

    final readerController = ReaderController(
      openDocument: OpenDocument(
        getDocumentById: GetDocumentById(documentRepository),
        storageService: DocumentStorageService(
          directoryProvider: () async => Directory.systemTemp,
        ),
      ),
    );

    await tester.pumpWidget(
      EchoReaderApp(
        libraryController: libraryController,
        documentController: documentController,
        readerController: readerController,
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Add your first book to start reading.'), findsOneWidget);
  });
}
