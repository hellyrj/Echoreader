import 'package:flutter_test/flutter_test.dart';

import 'package:echoreader_flutter/app/app.dart';
import 'package:echoreader_flutter/features/library/domain/entities/book.dart';
import 'package:echoreader_flutter/features/library/domain/repositories/book_repository.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/add_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/delete_book.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/get_all_books.dart';
import 'package:echoreader_flutter/features/library/application/use_cases/update_book.dart';
import 'package:echoreader_flutter/features/library/presentation/controllers/library_controller.dart';

class FakeBookRepository implements BookRepository {
  @override
  Future<List<Book>> getAllBooks() async => [];

  @override
  Future<Book?> getBookById(int id) async => null;

  @override
  Future<Book> addBook(Book book) async => book;

  @override
  Future<void> updateBook(Book book) async {}

  @override
  Future<void> deleteBook(int id) async {}
}

void main() {
  testWidgets('Echoreader displays the empty library state', (
    WidgetTester tester,
  ) async {
    final repository = FakeBookRepository();

    final controller = LibraryController(
      getAllBooks: GetAllBooks(repository),
      addBook: AddBook(repository),
      updateBook: UpdateBook(repository),
      deleteBook: DeleteBook(repository),
    );

    await tester.pumpWidget(EchoReaderApp(libraryController: controller));

    // Allow the asynchronous loading operation to complete.
    await tester.pump();
    await tester.pump();

    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('Your library is empty'), findsOneWidget);
    expect(find.text('Add your first book to start reading.'), findsOneWidget);
  });
}
