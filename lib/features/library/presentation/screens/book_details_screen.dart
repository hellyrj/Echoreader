import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../controllers/document_controller.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_document.dart';

import '../../../reader/presentation/controllers/reader_controller.dart';
import '../../../reader/presentation/screens/reader_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  final DocumentController documentController;
  final ReaderController readerController;

  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.documentController,
    required this.readerController,
  });

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _importDocument() async {
    try {
      final document = await widget.documentController.importDocument(
        widget.book.id!,
      );

      if (!mounted || document == null) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document imported successfully.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Import failed: $error')));
    }
  }

  Future<void> _loadDocuments() async {
    try {
      await widget.documentController.loadDocuments(widget.book.id!);
    } catch (_) {
      // The controller stores the error for the UI to display.
    }
  }

  void _openDocument(BookDocument document) {
    if (document.id == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReaderScreen(
          documentId: document.id!,
          readerController: widget.readerController,
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _buildDocumentsSection() {
    return AnimatedBuilder(
      animation: widget.documentController,
      builder: (context, child) {
        final controller = widget.documentController;

        if (controller.isLoading && controller.documents.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (controller.errorMessage != null) {
          return Center(
            child: Column(
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 8),
                Text(
                  'Could not load documents.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(controller.errorMessage!, textAlign: TextAlign.center),
                TextButton.icon(
                  onPressed: _loadDocuments,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (controller.documents.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.menu_book_outlined, size: 40),
                  SizedBox(height: 8),
                  Text('No documents added yet.'),
                ],
              ),
            ),
          );
        }

        return Column(
          children: controller.documents.map(_buildDocumentTile).toList(),
        );
      },
    );
  }

  Widget _buildDocumentTile(BookDocument document) {
    final fileName = document.filePath.split(Platform.pathSeparator).last;

    final isPdf = document.format == 'PDF';

    return Card(
      child: ListTile(
        onTap: () => _openDocument(document),
        leading: Icon(isPdf ? Icons.picture_as_pdf : Icons.menu_book, size: 32),
        title: Text(fileName, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${document.format} • ${_formatFileSize(document.fileSize)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 160,
                height: 220,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: book.coverPath != null
                    ? Image.file(File(book.coverPath!), fit: BoxFit.cover)
                    : const Icon(Icons.menu_book, size: 64),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              book.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (book.description != null && book.description!.trim().isNotEmpty)
              Text(
                book.description!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Documents',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                AnimatedBuilder(
                  animation: widget.documentController,
                  builder: (context, child) {
                    final isImporting = widget.documentController.isImporting;

                    return FilledButton.icon(
                      onPressed: isImporting ? null : _importDocument,
                      icon: isImporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add),
                      label: Text(isImporting ? 'Importing...' : 'Import'),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDocumentsSection(),
          ],
        ),
      ),
    );
  }
}
