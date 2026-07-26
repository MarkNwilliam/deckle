import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_to_txt_service.dart';

class PdfToTxtScreen extends StatefulWidget {
  const PdfToTxtScreen({super.key});
  @override
  State<PdfToTxtScreen> createState() => _PdfToTxtScreenState();
}

class _PdfToTxtScreenState extends State<PdfToTxtScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;

  Future<void> _extract() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final result = await PdfToTxtService.convert(doc.filePath);
      if (!mounted) return;
      setState(() { _outputPath = result.path; _statusMsg = 'Text extracted!'; });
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
      appBar: AppBar(title: const Text('PDF to TXT')),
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
          if (_outputPath != null) ...[
            const Gap(20),
            FilledButton.icon(
              onPressed: () => Share.shareXFiles([XFile(_outputPath!)]),
              icon: const Icon(Icons.share),
              label: const Text('Share Text File'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _extract,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.text_snippet),
              label: Text(_processing ? 'Extracting...' : 'Extract Text'),
            ),
          ),
        ],
      ),
    );
  }
}
