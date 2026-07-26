import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';

class ThumbnailsScreen extends StatelessWidget {
  const ThumbnailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;
    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thumbnails')),
        body: const Center(child: Text('No document')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Page Thumbnails')),
      body: pdfrx.PdfViewer.file(doc.filePath),
    );
  }
}
