import '../entities/book.dart';

abstract interface class BookRepository {
  // Future<T> is a promise of a value that is not ready yet
  /*
     there are three state of future 
     1. uncompleted - still working
     2. completed with value - success, the result is ready 
     3. completed with error - something failed (file missing, no internet) 
     */
  Future<List<Book>> getAllBooks();

  Future<Book?> getBookById(int id);

  Future<Book> addBook(Book book);

  Future<void> updateBook(Book book);

  Future<void> deleteBook(int id);
}
