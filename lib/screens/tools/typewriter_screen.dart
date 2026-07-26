import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../providers/pdf_provider.dart';

class TypewriterScreen extends StatefulWidget {
  const TypewriterScreen({super.key});
  @override
  State<TypewriterScreen> createState() => _TypewriterScreenState();
}

class _TypewriterScreenState extends State<TypewriterScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  final _textController = TextEditingController();
  final _xController = TextEditingController(text: '50');
  final _yController = TextEditingController(text: '50');
  double _fontSize = 14;

  @override
  void dispose() {
    _textController.dispose();
    _xController.dispose();
    _yController.dispose();
    super.dispose();
  }

  Future<void> _addText() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _textController.text.isEmpty) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final bytes = await File(doc.filePath).readAsBytes();
      final pdfDoc = PdfDocument(inputBytes: bytes);

      final font = PdfStandardFont(PdfFontFamily.helvetica, _fontSize);
      final x = double.tryParse(_xController.text) ?? 50;
      final y = double.tryParse(_yController.text) ?? 50;

      for (var i = 0; i < pdfDoc.pages.count; i++) {
        final page = pdfDoc.pages[i];
        page.graphics.drawString(
          _textController.text,
          font,
          bounds: Rect.fromLTWH(x, y, page.size.width - x - 40, _fontSize + 4),
        );
      }

      final newBytes = await pdfDoc.save();
      pdfDoc.dispose();

      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory(p.join(dir.path, 'deckle_output'));
      if (!await outDir.exists()) await outDir.create(recursive: true);
      final outFile = File(p.join(outDir.path, 'typewriter_${DateTime.now().millisecondsSinceEpoch}.pdf'));
      await outFile.writeAsBytes(newBytes, flush: true);

      if (mounted) {
        setState(() { _outputPath = outFile.path; _statusMsg = 'Text added to all pages!'; });
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = 'Error: $e');
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Typewriter')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _textController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Text to add',
              border: OutlineInputBorder(),
            ),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _xController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'X position',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: TextField(
                  controller: _yController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Y position',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          Text('Font Size: ${_fontSize.round()}', style: theme.textTheme.bodyMedium),
          Slider(
            value: _fontSize,
            min: 8,
            max: 72,
            divisions: 16,
            label: '${_fontSize.round()}pt',
            onChanged: (v) => setState(() => _fontSize = v),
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
              onPressed: _processing ? null : _addText,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.keyboard),
              label: Text(_processing ? 'Adding...' : 'Add Text to All Pages'),
            ),
          ),
        ],
      ),
    );
  }
}
