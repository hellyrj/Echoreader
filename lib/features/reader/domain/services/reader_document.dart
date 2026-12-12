import '../../../library/domain/entities/book_document.dart';
import 'reader_format.dart';

class ReaderDocument {
  final BookDocument document;
  final ReaderFormat format;

  const ReaderDocument({required this.document, required this.format});
}
