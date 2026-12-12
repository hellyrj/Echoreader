import 'package:material_ui/material_ui.dart';

import '../features/reader/presentation/controllers/reader_controller.dart';
import '../features/library/presentation/controllers/library_controller.dart';
import '../features/library/presentation/controllers/document_controller.dart';
import '../features/library/presentation/screens/library_screen.dart';

class EchoReaderApp extends StatefulWidget {
  final LibraryController libraryController;
  final DocumentController documentController;
  final ReaderController readerController;

  const EchoReaderApp({
    super.key,
    required this.libraryController,
    required this.documentController,
    required this.readerController,
  });

  @override
  State<EchoReaderApp> createState() => _EchoReaderAppState();
}

class _EchoReaderAppState extends State<EchoReaderApp> {
  @override
  void dispose() {
    widget.libraryController.dispose();
    widget.documentController.dispose();
    widget.readerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Echoreader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE8A0BF)),
      ),
      home: LibraryScreen(
        controller: widget.libraryController,
        documentController: widget.documentController,
        readerController: widget.readerController,
      ),
    );
  }
}
