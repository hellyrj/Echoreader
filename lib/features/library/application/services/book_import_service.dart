import 'dart:io';

import 'package:path/path.dart' as path;

import '../../../../core/storage/document_picker_service.dart';
import '../../../../core/storage/document_storage_service.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_document.dart';
import '../use_cases/add_book.dart';
import '../use_cases/add_document.dart';
import '../use_cases/delete_book.dart';

class BookImportService {
  final DocumentPickerService _pickerService;
  final DocumentStorageService _storageService;
  final AddBook _addBook;
  final AddDocument _addDocument;
  final DeleteBook _deleteBook;

  BookImportService({
    required this._pickerService,
    required this._storageService,
    required this._addBook,
    required this._addDocument,
    required this._deleteBook,
  });

  Future<Book?> importBook() async {
    // 1. Ask the user to select a document.
    final selectedFile = await _pickerService.pickDocument();

    if (selectedFile == null) {
      return null;
    }

    // 2. Validate the selected file.
    final sourcePath = selectedFile.path;

    if (sourcePath == null || sourcePath.isEmpty) {
      throw FileSystemException(
        'The selected document has no accessible local path.',
      );
    }

    final extension = path.extension(selectedFile.name).toLowerCase();

    if (extension != '.epub' && extension != '.pdf') {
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

    // 3. Create a book using the filename as its initial title.
    final now = DateTime.now();

    final book = await _addBook(
      Book(
        title: path.basenameWithoutExtension(selectedFile.name),
        createdAt: now,
        updatedAt: now,
      ),
    );

    final bookId = book.id;

    if (bookId == null) {
      throw StateError('The created book has no database ID.');
    }

    String? storedFilePath;

    try {
      // 4. Copy the document into the book's storage directory.
      final storedFile = await _storageService.importFile(
        bookId: bookId,
        sourcePath: sourcePath,
      );

      storedFilePath = storedFile.path;

      // 5. Create the document database record.
      await _addDocument(
        BookDocument(
          bookId: bookId,
          filePath: storedFile.path,
          format: extension.substring(1).toUpperCase(),
          fileSize: fileSize,
          importedAt: DateTime.now(),
        ),
      );

      return book;
    } catch (_) {
      // 6. Roll back if importing fails.
      if (storedFilePath != null) {
        try {
          await _storageService.deleteFile(storedFilePath);
        } catch (_) {
          // Preserve the original import error.
        }
      }

      try {
        await _deleteBook(bookId);
      } catch (_) {
        // Preserve the original import error.
      }

      rethrow;
    }
  }
}
