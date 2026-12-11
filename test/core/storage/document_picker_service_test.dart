import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:echoreader_flutter/core/storage/document_picker_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';

base class FakePlatformFile extends PlatformFile {
  FakePlatformFile({required this.name, required String filePath})
    : uri = Uri.file(filePath);

  @override
  final String name;

  @override
  final Uri uri;

  @override
  XFile get xFile => XFile(uri.toFilePath());

  @override
  int? lengthSync() => 1024;

  @override
  Future<int?> length() async => 1024;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(0);

  @override
  Stream<Uint8List> readAsByteStream() => const Stream.empty();
}

void main() {
  group('DocumentPickerService', () {
    test('requests EPUB and PDF files', () async {
      FileType? receivedType;
      List<String>? receivedExtensions;

      final expectedFile = FakePlatformFile(
        name: 'sample.epub',
        filePath: '/tmp/sample.epub',
      );

      final service = DocumentPickerService(
        picker:
            ({
              required FileType type,
              required List<String> allowedExtensions,
            }) async {
              receivedType = type;
              receivedExtensions = allowedExtensions;
              return expectedFile;
            },
      );

      final result = await service.pickDocument();

      expect(result, expectedFile);
      expect(receivedType, FileType.custom);
      expect(receivedExtensions, ['epub', 'pdf']);
    });

    test('returns null when the user cancels selection', () async {
      final service = DocumentPickerService(
        picker:
            ({
              required FileType type,
              required List<String> allowedExtensions,
            }) async {
              return null;
            },
      );

      final result = await service.pickDocument();

      expect(result, isNull);
    });
  });
}
