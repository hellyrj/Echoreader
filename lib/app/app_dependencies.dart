import '../features/library/application/use_cases/add_book.dart';
import '../features/library/application/use_cases/delete_book.dart';
import '../features/library/application/use_cases/get_all_books.dart';
import '../features/library/application/use_cases/get_book_by_id.dart';
import '../features/library/application/use_cases/update_book.dart';
import '../features/library/data/repositories/book_repository_impl.dart';
import '../features/library/domain/repositories/book_repository.dart';
import '../features/library/data/repositories/document_repository_impl.dart';
import '../features/library/domain/repositories/document_repository.dart';
import '../features/library/application/use_cases/add_document.dart';
import '../features/library/application/use_cases/get_documents_for_book.dart';
import '../features/library/application/use_cases/get_document_by_id.dart';
import '../features/library/application/use_cases/delete_document.dart';
import '../core/storage/document_picker_service.dart';
import '../core/storage/document_storage_service.dart';
import '../features/library/application/services/document_import_service.dart';
import '../features/library/application/services/book_import_service.dart';
import '../features/reader/application/use_cases/open_document.dart';
import '../features/reader/presentation/controllers/reader_controller.dart';

class AppDependencies {
  late final BookRepository bookRepository;

  late final AddBook addBook;
  late final GetAllBooks getAllBooks;
  late final GetBookById getBookById;
  late final UpdateBook updateBook;
  late final DeleteBook deleteBook;
  late final DocumentRepository documentRepository;

  late final AddDocument addDocument;
  late final GetDocumentsForBook getDocumentsForBook;
  late final GetDocumentById getDocumentById;
  late final DeleteDocument deleteDocument;

  late final DocumentPickerService documentPickerService;
  late final DocumentStorageService documentStorageService;
  late final DocumentImportService documentImportService;
  late final BookImportService bookImportService;

  late final OpenDocument openDocument;
  late final ReaderController readerController;

  AppDependencies() {
    bookRepository = BookRepositoryImpl();

    addBook = AddBook(bookRepository);
    getAllBooks = GetAllBooks(bookRepository);
    getBookById = GetBookById(bookRepository);
    updateBook = UpdateBook(bookRepository);
    deleteBook = DeleteBook(bookRepository);

    documentRepository = DocumentRepositoryImpl();

    addDocument = AddDocument(documentRepository);
    getDocumentsForBook = GetDocumentsForBook(documentRepository);
    getDocumentById = GetDocumentById(documentRepository);
    deleteDocument = DeleteDocument(documentRepository);

    documentPickerService = DocumentPickerService();
    documentStorageService = DocumentStorageService();

    openDocument = OpenDocument(
      getDocumentById: getDocumentById,
      storageService: documentStorageService,
    );

    readerController = ReaderController(openDocument: openDocument);

    documentImportService = DocumentImportService(
      pickerService: documentPickerService,
      storageService: documentStorageService,
      addDocument: addDocument,
    );

    bookImportService = BookImportService(
      pickerService: documentPickerService,
      storageService: documentStorageService,
      addBook: addBook,
      addDocument: addDocument,
      deleteBook: deleteBook,
    );
  }
}
