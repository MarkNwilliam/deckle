import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class AnnotationExportScreen extends StatefulWidget {
  const AnnotationExportScreen({super.key});

  @override
  State<AnnotationExportScreen> createState() => _AnnotationExportScreenState();
}

class _AnnotationExportScreenState extends State<AnnotationExportScreen> {
  String _format = 'json';
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(title: const Text('Export Annotations')),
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
              Text('Export Format', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'json', label: Text('JSON')),
                  ButtonSegment(value: 'csv', label: Text('CSV')),
                ],
                selected: {_format},
                onSelectionChanged: (s) => setState(() => _format = s.first),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _processing ? null : () => _export(doc.filePath),
                  icon: _processing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download),
                  label: Text(_processing ? 'Exporting...' : 'Export Annotations'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _export(String path) async {
    setState(() => _processing = true);
    try {
      final file = await PdfService.exportAnnotationsToFile(
        path,
        format: _format,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported → ${file.path.split('/').last}')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }
}
