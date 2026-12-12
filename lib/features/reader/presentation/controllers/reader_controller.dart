import 'package:flutter/foundation.dart';

import '../../application/use_cases/open_document.dart';
import '../../domain/services/reader_document.dart';

class ReaderController extends ChangeNotifier {
  final OpenDocument _openDocument;

  ReaderController({required this._openDocument});

  ReaderDocument? _readerDocument;
  ReaderDocument? get readerDocument => _readerDocument;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> open(int documentId) async {
    _isLoading = true;
    _errorMessage = null;
    _readerDocument = null;
    notifyListeners();

    try {
      _readerDocument = await _openDocument(documentId);
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void close() {
    _readerDocument = null;
    _errorMessage = null;
    notifyListeners();
  }
}
