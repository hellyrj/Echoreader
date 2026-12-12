import 'package:material_ui/material_ui.dart';

import '../controllers/document_controller.dart';
import 'book_details_screen.dart';
import '../../domain/entities/book.dart';
import 'add_book_screen.dart';
import '../widgets/book_card.dart';
import '../controllers/library_controller.dart';
import '../../../reader/presentation/controllers/reader_controller.dart';

class LibraryScreen extends StatefulWidget {
  final LibraryController controller;
  final DocumentController documentController;
  final ReaderController readerController;

  const LibraryScreen({
    super.key,
    required this.controller,
    required this.documentController,
    required this.readerController,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadBooks();
  }

  Widget _buildBody() {
    final controller = widget.controller;

    if (controller.isLoading && controller.books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && controller.books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(controller.errorMessage!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: controller.loadBooks,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (controller.books.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book_outlined, size: 64),
            SizedBox(height: 16),
            Text(
              'Your library is empty',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Add your first book to start reading.'),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: controller.books.length,
      itemBuilder: (context, index) {
        final book = controller.books[index];

        return BookCard(
          book: book,
          onTap: () => _openBookDetails(book),
          onEdit: () => _editBook(book),
          onDelete: () => _deleteBook(book),
        );
      },
    );
  }

  Future<void> _editBook(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddBookScreen(controller: widget.controller, initialBook: book),
      ),
    );
  }

  Future<void> _openBookDetails(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailsScreen(
          book: book,
          documentController: widget.documentController,
          readerController: widget.readerController,
        ),
      ),
    );
  }

  Future<void> _importBook() async {
    try {
      final imported = await widget.controller.importBook();

      if (!mounted || !imported) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book imported successfully.')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Failed to import book.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteBook(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Book?'),
          content: Text('Are you sure you want to delete "${book.title}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await widget.controller.deleteBook(book.id!);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Failed to delete book.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Library'),
            actions: [
              IconButton(
                tooltip: 'Add Book Manually',
                icon: const Icon(Icons.add),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddBookScreen(controller: widget.controller),
                    ),
                  );
                },
              ),
            ],
          ),
          body: _buildBody(),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: widget.controller.isImporting ? null : _importBook,
            icon: widget.controller.isImporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file),
            label: Text(
              widget.controller.isImporting ? 'Importing...' : 'Import Book',
            ),
          ),
        );
      },
    );
  }
}
