import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/pdf_service.dart';

class BatchScreen extends StatefulWidget {
  const BatchScreen({super.key});
  @override
  State<BatchScreen> createState() => _BatchScreenState();
}

class _BatchScreenState extends State<BatchScreen> {
  final _watermarkController = TextEditingController(text: 'CONFIDENTIAL');
  final List<String> _files = [];
  bool _processing = false;

  @override
  void dispose() {
    _watermarkController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result != null) {
      for (final f in result.files) {
        if (f.path != null && !_files.contains(f.path)) {
          setState(() => _files.add(f.path!));
        }
      }
    }
  }

  Future<void> _apply() async {
    if (_files.isEmpty) return;
    setState(() => _processing = true);
    try {
      final results = await PdfService.batchWatermark(
        _files,
        text: _watermarkController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Watermarked ${results.length} files')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Batch Watermark')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _watermarkController,
              decoration: const InputDecoration(
                labelText: 'Watermark text',
                border: OutlineInputBorder(),
              ),
            ),
            const Gap(16),
            Text('${_files.length} files selected'),
            const Gap(8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickFiles,
                icon: const Icon(Icons.file_open_outlined),
                label: const Text('Pick PDF Files'),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing || _files.isEmpty ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.water_drop_outlined),
                label: Text(_processing ? 'Processing...' : 'Apply to All'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
