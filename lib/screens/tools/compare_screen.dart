import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});
  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  String? _secondPath;
  Map<String, int>? _result;
  bool _processing = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.first.path != null) {
      setState(() {
        _secondPath = result.files.first.path;
        _result = null;
      });
    }
  }

  Future<void> _compare() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _secondPath == null) return;
    setState(() => _processing = true);
    try {
      final result = await PdfService.comparePdfs(doc.filePath, _secondPath!);
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compare PDFs')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.file_open_outlined),
                label: Text(_secondPath == null ? 'Pick Second PDF' : 'Change PDF'),
              ),
            ),
            if (_secondPath != null) ...[
              const Gap(8),
              Text(
                _secondPath!.split('/').last,
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const Gap(24),
            if (_result != null) ...[
              Text('PDF A pages: ${_result!['pageCountA']}'),
              const Gap(4),
              Text('PDF B pages: ${_result!['pageCountB']}'),
              const Gap(4),
              Text('Difference: ${_result!['difference']}'),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing || _secondPath == null ? null : _compare,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.compare),
                label: Text(_processing ? 'Comparing...' : 'Compare'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
