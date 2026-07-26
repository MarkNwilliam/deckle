import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_to_svg_service.dart';

class PdfToSvgScreen extends StatefulWidget {
  const PdfToSvgScreen({super.key});
  @override
  State<PdfToSvgScreen> createState() => _PdfToSvgScreenState();
}

class _PdfToSvgScreenState extends State<PdfToSvgScreen> {
  bool _processing = false;
  int _fileCount = 0;
  String? _statusMsg;
  String? _errorMsg;

  Future<void> _export() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final files = await PdfToSvgService.exportPages(doc.filePath);
      if (!mounted) return;
      setState(() {
        _fileCount = files.length;
        _statusMsg = 'Exported $_fileCount SVG files';
      });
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
      appBar: AppBar(title: const Text('PDF to SVG')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_statusMsg != null) ...[
            const Gap(12),
            Text(_statusMsg!, style: TextStyle(color: theme.colorScheme.primary)),
          ],
          if (_fileCount > 0) ...[
            const Gap(12),
            Text('$_fileCount SVG files exported', style: theme.textTheme.bodyMedium),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _export,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.image_outlined),
              label: Text(_processing ? 'Exporting...' : 'Export All Pages as SVG'),
            ),
          ),
        ],
      ),
    );
  }
}
