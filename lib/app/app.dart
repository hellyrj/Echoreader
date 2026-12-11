import 'package:material_ui/material_ui.dart';

import '../features/library/presentation/controllers/library_controller.dart';
import '../features/library/presentation/screens/library_screen.dart';

class EchoReaderApp extends StatefulWidget {
  final LibraryController libraryController;

  const EchoReaderApp({super.key, required this.libraryController});

  @override
  State<EchoReaderApp> createState() => _EchoReaderAppState();
}

class _EchoReaderAppState extends State<EchoReaderApp> {
  @override
  void dispose() {
    widget.libraryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Echoreader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE8A0BF)),
      ),
      home: LibraryScreen(controller: widget.libraryController),
    );
  }
}
