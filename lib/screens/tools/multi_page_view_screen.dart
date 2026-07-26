import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';

class MultiPageViewScreen extends StatefulWidget {
  const MultiPageViewScreen({super.key});
  @override
  State<MultiPageViewScreen> createState() => _MultiPageViewScreenState();
}

class _MultiPageViewScreenState extends State<MultiPageViewScreen> {
  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;
    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Multi-Page View')),
        body: const Center(child: Text('No document')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multi-Page View'),
      ),
      body: pdfrx.PdfViewer.file(doc.filePath),
    );
  }
}
