import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_to_pptx_service.dart';
import '../../services/storage_service.dart';

class PdfToPptxScreen extends StatefulWidget {
  const PdfToPptxScreen({super.key});
  @override
  State<PdfToPptxScreen> createState() => _PdfToPptxScreenState();
}

class _PdfToPptxScreenState extends State<PdfToPptxScreen> {
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(title: const Text('PDF → PowerPoint')),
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
                        Icon(Icons.slideshow, size: 24),
                        SizedBox(width: 12),
                        Text('Convert to PowerPoint'),
                      ]),
                      SizedBox(height: 8),
                      Text(
                        'Creates a PowerPoint presentation (.pptx) with one slide per PDF page containing the extracted text content.',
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
                      : const Icon(Icons.slideshow),
                  label: Text(_processing ? 'Converting...' : 'Convert to PowerPoint'),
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
        'pptx',
      );
      final file = await PdfToPptxService.convert(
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
