import 'package:material_ui/material_ui.dart';
import 'package:paperflip/paperflip.dart';

class PdfReaderView extends StatelessWidget {
  final String filePath;

  const PdfReaderView({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return PaperFlip.pdf(source: PdfDocumentRefFile(filePath));
  }
}
