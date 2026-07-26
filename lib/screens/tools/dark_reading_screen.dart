import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/storage_service.dart';

class DarkReadingScreen extends StatefulWidget {
  const DarkReadingScreen({super.key});

  @override
  State<DarkReadingScreen> createState() => _DarkReadingScreenState();
}

class _DarkReadingScreenState extends State<DarkReadingScreen> {
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(title: const Text('Dark Reading Mode')),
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
                      Row(
                        children: [
                          Icon(Icons.dark_mode, size: 24),
                          SizedBox(width: 12),
                          Text('Night Reading'),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Creates a copy with inverted colors (black background, '
                        'white text) for comfortable reading in low-light conditions.',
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
                      : const Icon(Icons.dark_mode),
                  label: Text(_processing ? 'Converting...' : 'Create Dark Copy'),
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
        doc.fileName,
        'dark',
      );
      final file = await PdfService.createDarkReadingCopy(
        doc.filePath,
        outputName: outputName,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created → ${file.path.split('/').last}'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                final provider = context.read<PdfProvider>();
                await provider.openFile(file.path);
                if (mounted && provider.current != null) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Conversion failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }
}
