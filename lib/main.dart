import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'views/pdf_editor_screen.dart';
import 'viewmodels/pdf_editor_viewmodel.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => PdfEditorViewModel())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "PDF Editor",
      debugShowCheckedModeBanner: false,
      home: const PdfEditorScreen(),
    );
  }
}
