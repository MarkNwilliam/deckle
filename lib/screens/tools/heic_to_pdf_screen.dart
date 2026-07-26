import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/heic_to_pdf_service.dart';

class HeicToPdfScreen extends StatefulWidget {
  const HeicToPdfScreen({super.key});
  @override
  State<HeicToPdfScreen> createState() => _HeicToPdfScreenState();
}

class _HeicToPdfScreenState extends State<HeicToPdfScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  String? _selectedFile;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['heic', 'heif'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _selectedFile = result.files.first.path);
    }
  }

  Future<void> _convert() async {
    if (_selectedFile == null) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final result = await HeicToPdfService.convert(_selectedFile!);
      if (!mounted) return;
      setState(() { _outputPath = result.path; _statusMsg = 'Converted!'; });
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
      appBar: AppBar(title: const Text('HEIC to PDF')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ElevatedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Pick HEIC Image'),
          ),
          if (_selectedFile != null) ...[
            const Gap(12),
            Text(_selectedFile!.split('/').last, style: theme.textTheme.bodyMedium),
          ],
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
              onPressed: _processing || _selectedFile == null ? null : _convert,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_processing ? 'Converting...' : 'Convert to PDF'),
            ),
          ),
        ],
      ),
    );
  }
}
