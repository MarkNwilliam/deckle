import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../providers/pdf_provider.dart';

class ReflowScreen extends StatefulWidget {
  const ReflowScreen({super.key});
  @override
  State<ReflowScreen> createState() => _ReflowScreenState();
}

class _ReflowScreenState extends State<ReflowScreen> {
  bool _processing = false;
  String _extractedText = '';
  String? _outputPath;
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Reader Reflow')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Extract text and create a clean reflowed PDF for comfortable reading.',
            style: theme.textTheme.bodyMedium,
          ),
          const Gap(20),
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_extractedText.isNotEmpty) ...[
            const Gap(12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: SelectableText(
                _extractedText.length > 2000
                    ? '${_extractedText.substring(0, 2000)}...'
                    : _extractedText,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          if (_outputPath != null) ...[
            const Gap(20),
            FilledButton.icon(
              onPressed: () => Share.shareXFiles([XFile(_outputPath!)]),
              icon: const Icon(Icons.share),
              label: const Text('Share Reflowed PDF'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _reflow,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.view_stream),
              label: Text(_processing ? 'Processing...' : 'Extract & Reflow'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _reflow() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() { _processing = true; _errorMsg = null; });
    try {
      final bytes = await File(doc.filePath).readAsBytes();
      final srcDoc = PdfDocument(inputBytes: bytes);
      final extractor = PdfTextExtractor(srcDoc);
      final buffer = StringBuffer();
      for (var i = 0; i < srcDoc.pages.count; i++) {
        buffer.writeln(extractor.extractText(startPageIndex: i, endPageIndex: i));
      }
      srcDoc.dispose();

      final text = buffer.toString();
      final newDoc = PdfDocument();
      newDoc.pages.removeAt(0);
      final font = PdfStandardFont(PdfFontFamily.helvetica, 12);
      final margin = 50.0;

      var page = newDoc.pages.add();
      var g = page.graphics;
      var y = margin;
      final lines = text.split('\n');

      for (final line in lines) {
        if (y > page.size.height - margin) {
          y = margin;
          page = newDoc.pages.add();
          g = page.graphics;
        }
        g.drawString(line.trim(), font,
            bounds: Rect.fromLTWH(margin, y, page.size.width - 2 * margin, 16));
        y += 16;
      }

      final newBytes = await newDoc.save();
      newDoc.dispose();

      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory(p.join(dir.path, 'deckle_output'));
      if (!await outDir.exists()) await outDir.create(recursive: true);
      final outFile = File(p.join(outDir.path, 'reflowed_${DateTime.now().millisecondsSinceEpoch}.pdf'));
      await outFile.writeAsBytes(newBytes, flush: true);

      if (mounted) {
        setState(() {
          _extractedText = text.length > 500 ? '${text.substring(0, 500)}...' : text;
          _outputPath = outFile.path;
          _processing = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _errorMsg = 'Error: $e'; _processing = false; });
    }
  }
}
