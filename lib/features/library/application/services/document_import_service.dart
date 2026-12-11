import 'dart:io';

import '../../../../core/storage/document_picker_service.dart';
import '../../../../core/storage/document_storage_service.dart';
import '../../domain/entities/book_document.dart';
import '../use_cases/add_document.dart';

class DocumentImportService {
  final DocumentPickerService _pickerService;
  final DocumentStorageService _storageService;
  final AddDocument _addDocument;

  DocumentImportService({
    required this._pickerService,
    required this._storageService,
    required this._addDocument,
  });

  Future<BookDocument?> importDocument({required int bookId}) async {
    if (bookId <= 0) {
      throw ArgumentError('Book ID must be positive.');
    }

    final selectedFile = await _pickerService.pickDocument();

    if (selectedFile == null) {
      return null;
    }

    final sourcePath = selectedFile.path;

    if (sourcePath == null || sourcePath.isEmpty) {
      throw FileSystemException(
        'The selected document has no accessible local path.',
      );
    }

    final extension = selectedFile.name.split('.').last.toLowerCase();

    if (extension != 'epub' && extension != 'pdf') {
      throw ArgumentError('Only EPUB and PDF documents are supported.');
    }

    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      throw FileSystemException(
        'The selected document does not exist.',
        sourcePath,
      );
    }

    final fileSize = await sourceFile.length();

    final storedFile = await _storageService.importFile(
      bookId: bookId,
      sourcePath: sourcePath,
    );

    try {
      final document = BookDocument(
        bookId: bookId,
        filePath: storedFile.path,
        format: extension.toUpperCase(),
        fileSize: fileSize,
        importedAt: DateTime.now(),
      );

      return await _addDocument(document);
    } catch (_) {
      await _storageService.deleteFile(storedFile.path);
      rethrow;
    }
  }
}
