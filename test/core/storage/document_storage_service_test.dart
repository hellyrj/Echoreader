import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:echoreader_flutter/core/storage/document_storage_service.dart';

void main() {
  late DocumentStorageService storageService;
  late Directory temporaryDirectory;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'echoreader_storage_test_',
    );

    storageService = DocumentStorageService(
      directoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('rejects invalid book IDs', () async {
    expect(
      () => storageService.getDocumentsDirectory(0),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('copies a file into managed storage', () async {
    final sourceFile = File('${temporaryDirectory.path}/sample.epub');
    await sourceFile.writeAsString('sample epub content');

    final importedFile = await storageService.importFile(
      bookId: 1,
      sourcePath: sourceFile.path,
    );

    expect(await importedFile.exists(), isTrue);
    expect(await importedFile.readAsString(), 'sample epub content');
    expect(importedFile.path, contains('book_1'));
  });

  test('rejects a missing source file', () async {
    final missingFile = '${temporaryDirectory.path}/missing.pdf';

    expect(
      () => storageService.importFile(bookId: 1, sourcePath: missingFile),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('deletes a stored file', () async {
    final file = File('${temporaryDirectory.path}/stored.pdf');
    await file.writeAsString('sample');

    await storageService.deleteFile(file.path);

    expect(await file.exists(), isFalse);
  });

  test('fileExists returns correct results', () async {
    final file = File('${temporaryDirectory.path}/stored.epub');
    await file.writeAsString('sample');

    expect(await storageService.fileExists(file.path), isTrue);
    expect(
      await storageService.fileExists(
        '${temporaryDirectory.path}/missing.epub',
      ),
      isFalse,
    );
  });
}
