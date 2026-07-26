import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/pptx_to_pdf_service.dart';

class PptxToPdfScreen extends StatefulWidget {
  const PptxToPdfScreen({super.key});
  @override
  State<PptxToPdfScreen> createState() => _PptxToPdfScreenState();
}

class _PptxToPdfScreenState extends State<PptxToPdfScreen> {
  bool _processing = false;
  String? _filePath;
  String? _fileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PPTX → PDF')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_filePath != null) ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.slideshow),
                  title: Text(_fileName ?? ''),
                  subtitle: const Text('.pptx'),
                ),
              ),
              const SizedBox(height: 24),
            ],
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.picture_as_pdf, size: 24),
                      SizedBox(width: 12),
                      Text('Convert to PDF'),
                    ]),
                    SizedBox(height: 8),
                    Text(
                      'Converts PowerPoint presentations (.pptx) to PDF by extracting text from each slide and rendering it onto PDF pages.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _processing ? null : _pickFile,
                    icon: const Icon(Icons.file_open),
                    label: const Text('Pick PPTX File'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        _processing || _filePath == null ? null : _convert,
                    icon: _processing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.picture_as_pdf),
                    label:
                        Text(_processing ? 'Converting...' : 'Convert to PDF'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pptx'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _filePath = result.files.single.path;
        _fileName = result.files.single.name;
      });
    }
  }

  Future<void> _convert() async {
    if (_filePath == null) return;
    setState(() => _processing = true);
    try {
      final file = await PptxToPdfService.convert(_filePath!);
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
