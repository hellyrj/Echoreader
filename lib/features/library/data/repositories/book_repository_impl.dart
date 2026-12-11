import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class BookRepositoryImpl implements BookRepository {
  final AppDatabase _appDatabase;
  final Database? _databaseOverride;

  BookRepositoryImpl({AppDatabase? appDatabase, Database? database})
    : _appDatabase = appDatabase ?? AppDatabase.instance,
      _databaseOverride = database;

  Future<Database> get _db async {
    return _databaseOverride ?? await _appDatabase.database;
  }

  @override
  Future<List<Book>> getAllBooks() async {
    final db = await _db;

    final rows = await db.query('books', orderBy: 'created_at DESC');

    return rows.map(_fromMap).toList();
  }

  @override
  Future<Book?> getBookById(int id) async {
    final db = await _db;

    final rows = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return _fromMap(rows.first);
  }

  @override
  Future<Book> addBook(Book book) async {
    final db = await _db;

    final id = await db.insert('books', _toMap(book));

    return Book(
      id: id,
      authorId: book.authorId,
      title: book.title,
      description: book.description,
      coverPath: book.coverPath,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
    );
  }

  @override
  Future<void> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('Cannot update a book without an ID.');
    }

    final db = await _db;

    final affectedRows = await db.update(
      'books',
      _toMap(book),
      where: 'id = ?',
      whereArgs: [book.id],
    );

    if (affectedRows == 0) {
      throw StateError('Book with ID ${book.id} was not found.');
    }
  }

  @override
  Future<void> deleteBook(int id) async {
    final db = await _db;

    await db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Book _fromMap(Map<String, Object?> map) {
    return Book(
      id: map['id'] as int,
      authorId: map['author_id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      coverPath: map['cover_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, Object?> _toMap(Book book) {
    return {
      'author_id': book.authorId,
      'title': book.title,
      'description': book.description,
      'cover_path': book.coverPath,
      'created_at': book.createdAt.toIso8601String(),
      'updated_at': book.updatedAt.toIso8601String(),
    };
  }
}
