import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/excel_to_pdf_service.dart';

class ExcelToPdfScreen extends StatefulWidget {
  const ExcelToPdfScreen({super.key});
  @override
  State<ExcelToPdfScreen> createState() => _ExcelToPdfScreenState();
}

class _ExcelToPdfScreenState extends State<ExcelToPdfScreen> {
  bool _processing = false;
  String? _filePath;
  String? _fileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Excel → PDF')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_filePath != null) ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.table_chart),
                  title: Text(_fileName ?? ''),
                  subtitle: const Text('.xlsx'),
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
                      'Converts Excel spreadsheets (.xlsx) to PDF with tables preserved. Each sheet becomes a page in the PDF.',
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
                    label: const Text('Pick XLSX file'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _processing || _filePath == null
                        ? null
                        : _convert,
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
      allowedExtensions: ['xlsx'],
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
      final file = await ExcelToPdfService.convert(_filePath!);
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
