import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/book_document.dart';
import '../../domain/repositories/document_repository.dart';

// database injection
// mapping
// file deletion
class DocumentRepositoryImpl implements DocumentRepository {
  final AppDatabase _appDatabase;
  final Database? _databaseOverride;

  DocumentRepositoryImpl({AppDatabase? appDatabase, Database? database})
    : _appDatabase = appDatabase ?? AppDatabase.instance,
      _databaseOverride = database;

  Future<Database> get _db async {
    return _databaseOverride ?? await _appDatabase.database;
  }

  @override
  Future<List<BookDocument>> getDocumentsForBook(int bookId) async {
    final db = await _db;

    final results = await db.query(
      'documents',
      where: 'book_id = ?',
      whereArgs: [bookId],
      orderBy: 'imported_at DESC',
    );

    return results.map(_fromMap).toList();
  }

  @override
  Future<BookDocument?> getDocumentById(int id) async {
    final db = await _db;

    final results = await db.query(
      'documents',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return _fromMap(results.first);
  }

  @override
  Future<BookDocument> addDocument(BookDocument document) async {
    final db = await _db;

    final id = await db.insert('documents', _toMap(document));

    return BookDocument(
      id: id,
      bookId: document.bookId,
      filePath: document.filePath,
      format: document.format,
      fileSize: document.fileSize,
      checksum: document.checksum,
      importedAt: document.importedAt,
    );
  }

  @override
  Future<void> deleteDocument(int id) async {
    final db = await _db;

    await db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  BookDocument _fromMap(Map<String, Object?> map) {
    return BookDocument(
      id: map['id'] as int,
      bookId: map['book_id'] as int,
      filePath: map['file_path'] as String,
      format: map['format'] as String,
      fileSize: map['file_size'] as int,
      checksum: map['checksum'] as String?,
      importedAt: DateTime.parse(map['imported_at'] as String),
    );
  }

  Map<String, Object?> _toMap(BookDocument document) {
    return {
      'book_id': document.bookId,
      'file_path': document.filePath,
      'format': document.format,
      'file_size': document.fileSize,
      'checksum': document.checksum,
      'imported_at': document.importedAt.toIso8601String(),
    };
  }
}
