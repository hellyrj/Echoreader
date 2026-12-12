import 'package:material_ui/material_ui.dart';

import '../../domain/services/reader_format.dart';
import '../controllers/reader_controller.dart';
import '../widgets/epub_reader_view.dart';
import '../widgets/pdf_reader_view.dart';

class ReaderScreen extends StatefulWidget {
  final int documentId;
  final ReaderController readerController;

  const ReaderScreen({
    super.key,
    required this.documentId,
    required this.readerController,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  @override
  void initState() {
    super.initState();
    _openDocument();
  }

  Future<void> _openDocument() async {
    try {
      await widget.readerController.open(widget.documentId);
    } catch (_) {
      // The controller stores the error message for the UI.
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.readerController,
      builder: (context, child) {
        final controller = widget.readerController;

        if (controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (controller.errorMessage != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Unable to open document')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(controller.errorMessage!),
              ),
            ),
          );
        }

        final readerDocument = controller.readerDocument;

        if (readerDocument == null) {
          return const Scaffold(
            body: Center(child: Text('No document selected.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(readerDocument.document.filePath.split('/').last),
          ),
          body: switch (readerDocument.format) {
            ReaderFormat.pdf => PdfReaderView(
              filePath: readerDocument.document.filePath,
            ),
            ReaderFormat.epub => EpubReaderView(
              filePath: readerDocument.document.filePath,
            ),
          },
        );
      },
    );
  }
}
