import 'package:material_ui/material_ui.dart';

import 'package:echoreader_flutter/app/app.dart';
import 'package:echoreader_flutter/app/app_dependencies.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/library_controller.dart';

void main() {
  final dependencies = AppDependencies();

  final libraryController = LibraryController(
    getAllBooks: dependencies.getAllBooks,
    addBook: dependencies.addBook,
    updateBook: dependencies.updateBook,
    deleteBook: dependencies.deleteBook,
  );

  runApp(EchoReaderApp(libraryController: libraryController));
}
