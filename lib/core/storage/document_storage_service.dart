import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DocumentStorageService {
  final Future<Directory> Function()? directoryProvider;

  DocumentStorageService({this.directoryProvider});

  Future<Directory> getDocumentsDirectory(int bookId) async {
    if (bookId <= 0) {
      throw ArgumentError('Book ID must be positive.');
    }

    final appDirectory =
        await (directoryProvider?.call() ?? getApplicationDocumentsDirectory());

    final documentsDirectory = Directory(
      path.join(appDirectory.path, 'documents', 'book_$bookId'),
    );

    if (!await documentsDirectory.exists()) {
      await documentsDirectory.create(recursive: true);
    }

    return documentsDirectory;
  }

  Future<File> importFile({
    required int bookId,
    required String sourcePath,
  }) async {
    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      throw FileSystemException(
        'The selected document does not exist.',
        sourcePath,
      );
    }

    final originalName = path.basename(sourcePath);
    final extension = path.extension(originalName);
    final nameWithoutExtension = path.basenameWithoutExtension(originalName);

    final destinationDirectory = await getDocumentsDirectory(bookId);
    final timestamp = DateTime.now().microsecondsSinceEpoch;

    final destinationPath = path.join(
      destinationDirectory.path,
      '${nameWithoutExtension}_$timestamp$extension',
    );

    return sourceFile.copy(destinationPath);
  }

  Future<void> deleteFile(String filePath) async {
    final file = File(filePath);

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> fileExists(String filePath) async {
    return File(filePath).exists();
  }
}
