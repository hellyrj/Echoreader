import 'package:material_ui/material_ui.dart';
import 'package:paperflip/paperflip.dart';

class EpubReaderView extends StatelessWidget {
  final String filePath;

  const EpubReaderView({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return PaperFlip.epub(source: EpubSource.file(filePath));
  }
}
