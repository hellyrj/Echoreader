import 'package:material_ui/material_ui.dart';

import '../controllers/library_controller.dart';
import '../../domain/entities/book.dart';

class AddBookScreen extends StatefulWidget {
  final LibraryController controller;
  final Book? initialBook;

  const AddBookScreen({super.key, required this.controller, this.initialBook});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final book = widget.initialBook;

    if (book != null) {
      _titleController.text = book.title;
      _descriptionController.text = book.description ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final now = DateTime.now();
    final existingBook = widget.initialBook;

    final book = Book(
      id: existingBook?.id,
      authorId: existingBook?.authorId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      coverPath: existingBook?.coverPath,
      createdAt: existingBook?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (existingBook == null) {
        await widget.controller.addBook(book);
      } else {
        await widget.controller.updateBook(book);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ?? 'Failed to save book.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialBook == null ? 'Add Book' : 'Edit Book'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Book Information',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Book Title',
                  hintText: 'Enter the book title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a book title';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Write something about this book',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 24),

              FilledButton(
                onPressed: _saveBook,
                child: Text(
                  widget.initialBook == null ? 'Save Book' : 'Update Book',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
