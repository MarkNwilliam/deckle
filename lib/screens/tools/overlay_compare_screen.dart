import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/overlay_compare_service.dart';

class OverlayCompareScreen extends StatefulWidget {
  const OverlayCompareScreen({super.key});
  @override
  State<OverlayCompareScreen> createState() => _OverlayCompareScreenState();
}

class _OverlayCompareScreenState extends State<OverlayCompareScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  String? _path1;
  String? _path2;

  Future<void> _pick1() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null && result.files.isNotEmpty) setState(() => _path1 = result.files.first.path);
  }

  Future<void> _pick2() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null && result.files.isNotEmpty) setState(() => _path2 = result.files.first.path);
  }

  Future<void> _compare() async {
    if (_path1 == null || _path2 == null) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final result = await OverlayCompareService.overlay(_path1!, _path2!);
      if (!mounted) return;
      setState(() { _outputPath = result.path; _statusMsg = 'Comparison created!'; });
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
      appBar: AppBar(title: const Text('Overlay Compare')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ElevatedButton.icon(
            onPressed: _pick1,
            icon: const Icon(Icons.description),
            label: Text(_path1 != null ? 'Document A: ${_path1!.split('/').last}' : 'Pick Document A'),
          ),
          const Gap(12),
          ElevatedButton.icon(
            onPressed: _pick2,
            icon: const Icon(Icons.description_outlined),
            label: Text(_path2 != null ? 'Document B: ${_path2!.split('/').last}' : 'Pick Document B'),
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
              onPressed: _processing || _path1 == null || _path2 == null ? null : _compare,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.layers_outlined),
              label: Text(_processing ? 'Comparing...' : 'Compare Documents'),
            ),
          ),
        ],
      ),
    );
  }
}
