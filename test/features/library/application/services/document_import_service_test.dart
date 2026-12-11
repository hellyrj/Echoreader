import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:echoreader_flutter/core/storage/document_picker_service.dart';
import 'package:echoreader_flutter/core/storage/document_storage_service.dart';
import 'package:echoreader_flutter/features/library/application/services/document_import_service.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/add_document.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book_document.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/document_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

base class FakePlatformFile extends PlatformFile {
  FakePlatformFile({required this.name, required String filePath})
    : uri = Uri.file(filePath);

  @override
  final String name;

  @override
  final Uri uri;

  @override
  XFile get xFile => XFile(uri.toFilePath());

  @override
  int? lengthSync() => 1024;

  @override
  Future<int?> length() async => 1024;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(0);

  @override
  Stream<Uint8List> readAsByteStream() => const Stream.empty();
}

class FakeDocumentRepository implements DocumentRepository {
  BookDocument? savedDocument;
  bool shouldFail = false;

  @override
  Future<BookDocument> addDocument(BookDocument document) async {
    if (shouldFail) {
      throw StateError('Database insertion failed.');
    }

    savedDocument = document;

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
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async {
    return [];
  }

  @override
  Future<BookDocument?> getDocumentById(int id) async {
    return null;
  }

  @override
  Future<void> deleteDocument(int id) async {}
}

void main() {
  group('DocumentImportService', () {
    late Directory temporaryDirectory;
    late File sourceFile;
    late FakeDocumentRepository repository;

    setUp(() async {
      temporaryDirectory = await Directory.systemTemp.createTemp(
        'echoreader_import_test_',
      );

      sourceFile = File('${temporaryDirectory.path}/sample.epub');
      await sourceFile.writeAsBytes([1, 2, 3, 4, 5]);

      repository = FakeDocumentRepository();
    });

    tearDown(() async {
      if (await temporaryDirectory.exists()) {
        await temporaryDirectory.delete(recursive: true);
      }
    });

    DocumentImportService createService({required PlatformFile? selectedFile}) {
      final pickerService = DocumentPickerService(
        picker:
            ({
              required FileType type,
              required List<String> allowedExtensions,
            }) async {
              expect(type, FileType.custom);
              expect(allowedExtensions, ['epub', 'pdf']);

              return selectedFile;
            },
      );

      final storageService = DocumentStorageService(
        directoryProvider: () async => temporaryDirectory,
      );

      return DocumentImportService(
        pickerService: pickerService,
        storageService: storageService,
        addDocument: AddDocument(repository),
      );
    }

    test('imports an EPUB and saves its metadata', () async {
      final selectedFile = FakePlatformFile(
        name: 'sample.epub',
        filePath: sourceFile.path,
      );

      final service = createService(selectedFile: selectedFile);

      final result = await service.importDocument(bookId: 5);

      expect(result, isNotNull);
      expect(result!.id, 1);
      expect(result.bookId, 5);
      expect(result.format, 'EPUB');
      expect(result.fileSize, 5);
      expect(repository.savedDocument, isNotNull);

      final storedFile = File(result.filePath);

      expect(await storedFile.exists(), isTrue);
      expect(await storedFile.length(), 5);
    });

    test('imports a PDF and saves its metadata', () async {
      final pdfFile = File('${temporaryDirectory.path}/sample.pdf');
      await pdfFile.writeAsBytes([10, 20, 30]);

      final selectedFile = FakePlatformFile(
        name: 'sample.pdf',
        filePath: pdfFile.path,
      );

      final service = createService(selectedFile: selectedFile);

      final result = await service.importDocument(bookId: 8);

      expect(result, isNotNull);
      expect(result!.format, 'PDF');
      expect(result.bookId, 8);
      expect(result.fileSize, 3);
      expect(await File(result.filePath).exists(), isTrue);
    });

    test('returns null when the user cancels selection', () async {
      final service = createService(selectedFile: null);

      final result = await service.importDocument(bookId: 5);

      expect(result, isNull);
      expect(repository.savedDocument, isNull);
    });

    test('rejects an invalid book ID', () async {
      final service = createService(selectedFile: null);

      await expectLater(service.importDocument(bookId: 0), throwsArgumentError);

      expect(repository.savedDocument, isNull);
    });

    test('rejects unsupported file extensions', () async {
      final selectedFile = FakePlatformFile(
        name: 'sample.txt',
        filePath: sourceFile.path,
      );

      final service = createService(selectedFile: selectedFile);

      await expectLater(service.importDocument(bookId: 5), throwsArgumentError);

      expect(repository.savedDocument, isNull);
    });

    test('rejects a missing source file', () async {
      final selectedFile = FakePlatformFile(
        name: 'missing.epub',
        filePath: '${temporaryDirectory.path}/missing.epub',
      );

      final service = createService(selectedFile: selectedFile);

      await expectLater(
        service.importDocument(bookId: 5),
        throwsA(isA<FileSystemException>()),
      );

      expect(repository.savedDocument, isNull);
    });

    test('deletes the copied file when database insertion fails', () async {
      repository.shouldFail = true;

      final selectedFile = FakePlatformFile(
        name: 'sample.epub',
        filePath: sourceFile.path,
      );

      final service = createService(selectedFile: selectedFile);

      await expectLater(
        service.importDocument(bookId: 7),
        throwsA(isA<StateError>()),
      );

      final bookDirectory = Directory(
        '${temporaryDirectory.path}/documents/book_7',
      );

      final remainingFiles = await bookDirectory.list().toList();

      expect(remainingFiles, isEmpty);
    });
  });
}
