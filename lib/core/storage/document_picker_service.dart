import 'package:file_picker/file_picker.dart';

typedef DocumentFilePicker = Future<PlatformFile?> Function({
  required FileType type,
  required List<String> allowedExtensions,
});

class DocumentPickerService {
  final DocumentFilePicker _picker;

  DocumentPickerService({DocumentFilePicker? picker})
    : _picker = picker ?? _defaultPicker;

  static Future<PlatformFile?> _defaultPicker({
    required FileType type,
    required List<String> allowedExtensions,
  }) {
    return FilePicker.pickFile(
      type: type,
      allowedExtensions: allowedExtensions,
    );
  }

  Future<PlatformFile?> pickDocument() {
    return _picker(
      type: FileType.custom,
      allowedExtensions: const ['epub', 'pdf'],
    );
  }
}
