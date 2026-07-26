import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/batch_rename_service.dart';

class BatchRenameScreen extends StatefulWidget {
  const BatchRenameScreen({super.key});
  @override
  State<BatchRenameScreen> createState() => _BatchRenameScreenState();
}

class _BatchRenameScreenState extends State<BatchRenameScreen> {
  bool _processing = false;
  String? _statusMsg;
  String? _errorMsg;
  final _patternController = TextEditingController(text: '{original}');
  final _prefixController = TextEditingController();
  final _suffixController = TextEditingController();
  final _startNumController = TextEditingController(text: '1');
  List<String> _files = [];

  @override
  void dispose() {
    _patternController.dispose();
    _prefixController.dispose();
    _suffixController.dispose();
    _startNumController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() => _files = result.files.map((f) => f.path!).toList());
    }
  }

  Future<void> _rename() async {
    if (_files.isEmpty) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final results = await BatchRenameService.rename(
        paths: _files,
        pattern: _patternController.text,
        prefix: _prefixController.text.isNotEmpty ? _prefixController.text : null,
        suffix: _suffixController.text.isNotEmpty ? _suffixController.text : null,
        startNumber: int.tryParse(_startNumController.text) ?? 1,
      );
      final succeeded = results.where((r) => r.success).length;
      if (!mounted) return;
      setState(() => _statusMsg = 'Renamed $succeeded of ${results.length} files');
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
      appBar: AppBar(title: const Text('Batch Rename')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ElevatedButton.icon(
            onPressed: _pickFiles,
            icon: const Icon(Icons.add),
            label: const Text('Pick PDF Files'),
          ),
          if (_files.isNotEmpty) ...[
            const Gap(12),
            Text('${_files.length} file(s) selected', style: theme.textTheme.bodySmall),
          ],
          const Gap(16),
          TextField(
            controller: _patternController,
            decoration: const InputDecoration(
              labelText: 'Pattern',
              hintText: '{original}, {prefix}, {suffix}, {n}, {date}',
              border: OutlineInputBorder(),
            ),
          ),
          const Gap(8),
          Text(
            'Tokens: {original} {prefix} {suffix} {n} {date}',
            style: theme.textTheme.bodySmall,
          ),
          const Gap(12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _prefixController,
                  decoration: const InputDecoration(
                    labelText: 'Prefix',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: TextField(
                  controller: _suffixController,
                  decoration: const InputDecoration(
                    labelText: 'Suffix',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const Gap(12),
          TextField(
            controller: _startNumController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Start Number',
              border: OutlineInputBorder(),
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
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing || _files.isEmpty ? null : _rename,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.badge),
              label: Text(_processing ? 'Renaming...' : 'Rename Files'),
            ),
          ),
        ],
      ),
    );
  }
}
