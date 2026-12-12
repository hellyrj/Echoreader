import 'package:material_ui/material_ui.dart';

import 'package:echoreader_flutter/app/app.dart';
import 'package:echoreader_flutter/app/app_dependencies.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/library_controller.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/document_controller.dart';

void main() {
  final dependencies = AppDependencies();

  final libraryController = LibraryController(
    getAllBooks: dependencies.getAllBooks,
    addBook: dependencies.addBook,
    updateBook: dependencies.updateBook,
    deleteBook: dependencies.deleteBook,
    bookImportService: dependencies.bookImportService,
  );

  final documentController = DocumentController(
    getDocumentsForBook: dependencies.getDocumentsForBook,
    documentImportService: dependencies.documentImportService,
  );

  final readerController = dependencies.readerController;

  runApp(
    EchoReaderApp(
      libraryController: libraryController,
      documentController: documentController,
      readerController: readerController,
    ),
  );
}
