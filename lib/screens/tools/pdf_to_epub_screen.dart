import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_to_epub_service.dart';
import '../../services/storage_service.dart';

class PdfToEpubScreen extends StatefulWidget {
  const PdfToEpubScreen({super.key});
  @override
  State<PdfToEpubScreen> createState() => _PdfToEpubScreenState();
}

class _PdfToEpubScreenState extends State<PdfToEpubScreen> {
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(title: const Text('PDF → EPUB')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (doc != null) ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf),
                  title: Text(doc.fileName),
                  subtitle: Text('${doc.pageCount} pages'),
                ),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.menu_book, size: 24),
                        SizedBox(width: 12),
                        Text('Convert to EPUB'),
                      ]),
                      SizedBox(height: 8),
                      Text(
                        'Converts your PDF into a reflowable EPUB ebook (.epub) for Kindle, Kobo, and other e-readers. Text is extracted and reflowed for comfortable reading.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _processing ? null : () => _convert(doc),
                  icon: _processing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.menu_book),
                  label: Text(_processing ? 'Converting...' : 'Convert to EPUB'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _convert(dynamic doc) async {
    setState(() => _processing = true);
    try {
      final outputName = StorageService.generateOutputName(
        doc.fileName.replaceAll('.pdf', ''),
        'epub',
      );
      final file = await PdfToEpubService.convert(
        doc.filePath,
        outputName: outputName,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created → ${file.path.split('/').last}'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => Share.shareXFiles([XFile(file.path)]),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }
}
