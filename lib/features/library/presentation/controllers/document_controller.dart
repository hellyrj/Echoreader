import 'package:flutter/foundation.dart';

import '../../application/services/document_import_service.dart';
import '../../application/use_cases/get_documents_for_book.dart';
import '../../domain/entities/book_document.dart';

class DocumentController extends ChangeNotifier {
  final GetDocumentsForBook _getDocumentsForBook;
  final DocumentImportService _documentImportService;

  DocumentController({
    required this._getDocumentsForBook,
    required this._documentImportService,
  });

  List<BookDocument> _documents = [];

  List<BookDocument> get documents => List.unmodifiable(_documents);

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool _isImporting = false;

  bool get isImporting => _isImporting;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Future<void> loadDocuments(int bookId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _documents = await _getDocumentsForBook(bookId);
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<BookDocument?> importDocument(int bookId) async {
    _isImporting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final document = await _documentImportService.importDocument(
        bookId: bookId,
      );

      if (document != null) {
        await loadDocuments(bookId);
      }

      return document;
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isImporting = false;
      notifyListeners();
    }
  }
}
