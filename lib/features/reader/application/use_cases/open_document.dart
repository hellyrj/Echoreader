import '../../../library/application/use_cases/get_document_by_id.dart';
import '../../../../core/storage/document_storage_service.dart';
import '../../domain/services/reader_document.dart';
import '../../domain/services/reader_format.dart';

class OpenDocument {
  final GetDocumentById _getDocumentById;
  final DocumentStorageService _storageService;

  OpenDocument({required this._getDocumentById, required this._storageService});

  Future<ReaderDocument> call(int documentId) async {
    final document = await _getDocumentById(documentId);

    if (document == null) {
      throw Exception('Document not found.');
    }

    final exists = await _storageService.fileExists(document.filePath);

    if (!exists) {
      throw Exception('The document file could not be found.');
    }

    final format = ReaderFormat.fromString(document.format);

    if (format == null) {
      throw UnsupportedError('Unsupported document format: ${document.format}');
    }

    return ReaderDocument(document: document, format: format);
  }
}
