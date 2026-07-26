import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/pdf_portfolio_service.dart';

class PdfPortfolioScreen extends StatefulWidget {
  const PdfPortfolioScreen({super.key});
  @override
  State<PdfPortfolioScreen> createState() => _PdfPortfolioScreenState();
}

class _PdfPortfolioScreenState extends State<PdfPortfolioScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  final List<String> _files = [];
  final _titleController = TextEditingController(text: 'Document Portfolio');

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _addFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _files.addAll(result.files.map((f) => f.path!).toList());
      });
    }
  }

  void _removeFile(int index) {
    setState(() => _files.removeAt(index));
  }

  Future<void> _create() async {
    if (_files.isEmpty) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final result = await PdfPortfolioService.create(
        paths: _files,
        portfolioTitle: _titleController.text,
      );
      if (!mounted) return;
      setState(() { _outputPath = result.path; _statusMsg = 'Portfolio created!'; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Error: $e');
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Portfolio')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Portfolio Title',
              border: OutlineInputBorder(),
            ),
          ),
          const Gap(12),
          ElevatedButton.icon(
            onPressed: _addFiles,
            icon: const Icon(Icons.add),
            label: const Text('Add PDF Files'),
          ),
          const Gap(12),
          for (var i = 0; i < _files.length; i++)
            Card(
              child: ListTile(
                leading: const Icon(Icons.description),
                title: Text(_files[i].split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _removeFile(i),
                ),
              ),
            ),
          const Gap(20),
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_statusMsg != null) ...[
            const Gap(12),
            Text(_statusMsg!, style: TextStyle(color: theme.colorScheme.primary)),
          ],
          if (_outputPath != null) ...[
            const Gap(20),
            FilledButton.icon(
              onPressed: () => Share.shareXFiles([XFile(_outputPath!)]),
              icon: const Icon(Icons.share),
              label: const Text('Share'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing || _files.isEmpty ? null : _create,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.folder_special),
              label: Text(_processing ? 'Creating...' : 'Create Portfolio'),
            ),
          ),
        ],
      ),
    );
  }
}
