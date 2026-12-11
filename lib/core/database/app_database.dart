/*
this file is responsible for 
  - opening the SQLite databse
  - Selection thr correct database factory for Android , ios , or linux
  - Creating the database tables
  - Enabling foreign-key inforcement 
  - Managing database versioning 

  we use two different databse factories because 
  1. Android and IOS use the normal sqlflite platform implementation 
  2. Linux uses sqflite_common_ffi, which communicate with SQLite through FFI
   */

import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._(); //prevents external construction

  //provides one shared database manager
  static final AppDatabase instance = AppDatabase._();

  static const String _databaseName = 'echoreader.db';
  static const int _databaseVersion = 1;

  Database? _database;
  // databse -> lazily opens the database when first requested
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    // configures the platform and openSQLite
    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    if (Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final Directory appDirectory = await getApplicationDocumentsDirectory();

    final String databasePath = join(
      appDirectory.path,
      'database',
      _databaseName,
    );

    await Directory(dirname(databasePath)).create(recursive: true);

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      //SQLite does not enable foriegn key automatically in every configuration. we explicitly enable it
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables,
    );
  }

  // Creates tables when the database is first created

  static Future<void> createTables(Database db, int version) async {
    // 1. Authors
    await db.execute('''
    CREATE TABLE authors (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL
        CHECK (length(trim(name)) > 0)
    )
  ''');

    // 2. Books
    await db.execute('''
    CREATE TABLE books (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      author_id INTEGER,
      title TEXT NOT NULL
        CHECK (length(trim(title)) > 0),
      description TEXT,
      cover_path TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,

      FOREIGN KEY (author_id)
        REFERENCES authors(id)
        ON DELETE RESTRICT
    )
  ''');

    // 3. Documents
    await db.execute('''
    CREATE TABLE documents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER NOT NULL,
      file_path TEXT NOT NULL UNIQUE,
      format TEXT NOT NULL
        CHECK (format IN ('EPUB', 'PDF')),
      file_size INTEGER NOT NULL
        CHECK (file_size >= 0),
      checksum TEXT,
      imported_at TEXT NOT NULL,

      FOREIGN KEY (book_id)
        REFERENCES books(id)
        ON DELETE CASCADE
    )
  ''');

    // 4. Reading progress
    await db.execute('''
    CREATE TABLE reading_progress (
      document_id INTEGER PRIMARY KEY,
      locator TEXT NOT NULL,
      progress REAL NOT NULL DEFAULT 0
        CHECK (progress >= 0 AND progress <= 100),
      updated_at TEXT NOT NULL,

      FOREIGN KEY (document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE
    )
  ''');

    // 5. Annotations
    await db.execute('''
    CREATE TABLE annotations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      document_id INTEGER NOT NULL,
      type TEXT NOT NULL
        CHECK (type IN ('highlight', 'note', 'bookmark')),
      start_locator TEXT NOT NULL,
      end_locator TEXT,
      selected_text TEXT,
      content TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,

      FOREIGN KEY (document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE
    )
  ''');

    // 6. Vocabulary words
    await db.execute('''
    CREATE TABLE vocabulary_words (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      word TEXT NOT NULL
        CHECK (length(trim(word)) > 0),
      normalized_word TEXT NOT NULL
        CHECK (length(trim(normalized_word)) > 0),
      definition TEXT,
      language TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,

      UNIQUE (normalized_word, language)
    )
  ''');

    // 7. Vocabulary occurrences
    await db.execute('''
    CREATE TABLE vocabulary_occurrences (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      word_id INTEGER NOT NULL,
      document_id INTEGER NOT NULL,
      locator TEXT NOT NULL,
      context TEXT,
      created_at TEXT NOT NULL,

      FOREIGN KEY (word_id)
        REFERENCES vocabulary_words(id)
        ON DELETE CASCADE,

      FOREIGN KEY (document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE,

      UNIQUE (word_id, document_id, locator)
    )
  ''');

    // Indexes for frequently used relationships.
    await db.execute('CREATE INDEX idx_books_author_id ON books(author_id)');

    await db.execute(
      'CREATE INDEX idx_documents_book_id ON documents(book_id)',
    );

    await db.execute(
      'CREATE INDEX idx_annotations_document_id '
      'ON annotations(document_id)',
    );

    await db.execute(
      'CREATE INDEX idx_occurrences_word_id '
      'ON vocabulary_occurrences(word_id)',
    );

    await db.execute(
      'CREATE INDEX idx_occurrences_document_id '
      'ON vocabulary_occurrences(document_id)',
    );
  }
}
