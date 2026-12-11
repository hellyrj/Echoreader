import 'package:flutter/foundation.dart';

import '../../domain/entities/book.dart';
import '../../application/use_cases/add_book.dart';
import '../../application/use_cases/delete_book.dart';
import '../../application/use_cases/get_all_books.dart';
import '../../application/use_cases/update_book.dart';

class LibraryController extends ChangeNotifier {
  final GetAllBooks _getAllBooks;
  final AddBook _addBook;
  final UpdateBook _updateBook;
  final DeleteBook _deleteBook;

  LibraryController({
    required this._getAllBooks,
    required this._addBook,
    required this._updateBook,
    required this._deleteBook,
  });
  // state managment
  List<Book> _books = [];

  List<Book> get books => List.unmodifiable(_books);

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Future<void> loadBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _books = await _getAllBooks();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBook(Book book) async {
    try {
      await _addBook(book);
      await loadBooks();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateBook(Book book) async {
    try {
      await _updateBook(book);
      await loadBooks();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteBook(int id) async {
    try {
      await _deleteBook(id);
      await loadBooks();
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }
}
