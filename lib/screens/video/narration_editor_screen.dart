import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/ocr_service.dart';
import '../../services/tts_service.dart';

class NarrationPage {
  final int pageNumber;
  String text;
  bool isExtracting;
  NarrationPage({
    required this.pageNumber,
    this.text = '',
    this.isExtracting = false,
  });
}

class NarrationEditorScreen extends StatefulWidget {
  final Map<int, String> initialTexts;
  const NarrationEditorScreen({super.key, this.initialTexts = const {}});

  @override
  State<NarrationEditorScreen> createState() => _NarrationEditorScreenState();
}

class _NarrationEditorScreenState extends State<NarrationEditorScreen> {
  late List<NarrationPage> _pages;
  bool _extractingAll = false;
  double _extractProgress = 0;

  @override
  void initState() {
    super.initState();
    final doc = context.read<PdfProvider>().current;
    final count = doc?.pageCount ?? 0;
    _pages = List.generate(count, (i) {
      return NarrationPage(
        pageNumber: i + 1,
        text: widget.initialTexts[i + 1] ?? '',
      );
    });
  }

  Future<void> _extractFromPage(int index) async {
    final page = _pages[index];
    setState(() => page.isExtracting = true);

    try {
      final doc = context.read<PdfProvider>().current;
      if (doc == null) return;

      final bytes = await File(doc.filePath).readAsBytes();
      final rasterizers = await Printing.raster(bytes, dpi: 150).toList();
      if (index >= rasterizers.length) return;

      final pngBytes = await rasterizers[index].toPng();
      final tmp = await getTemporaryDirectory();
      final imgFile = File('${tmp.path}/ocr_page_$index.png');
      await imgFile.writeAsBytes(pngBytes);

      final text = await OcrService.fromImage(imgFile.path);
      setState(() => page.text = text);
      await imgFile.delete();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OCR failed: $e')),
        );
      }
    } finally {
      setState(() => page.isExtracting = false);
    }
  }

  Future<void> _extractAll() async {
    setState(() {
      _extractingAll = true;
      _extractProgress = 0;
    });

    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;

    try {
      final bytes = await File(doc.filePath).readAsBytes();
      final rasterizers = await Printing.raster(bytes, dpi: 150).toList();
      final tmp = await getTemporaryDirectory();

      for (var i = 0; i < rasterizers.length; i++) {
        setState(() => _extractProgress = (i + 1) / rasterizers.length);

        final pngBytes = await rasterizers[i].toPng();
        final imgFile = File('${tmp.path}/ocr_all_$i.png');
        await imgFile.writeAsBytes(pngBytes);

        final text = await OcrService.fromImage(imgFile.path);
        setState(() => _pages[i].text = text);
        await imgFile.delete();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OCR failed: $e')),
        );
      }
    } finally {
      setState(() {
        _extractingAll = false;
        _extractProgress = 0;
      });
    }
  }

  Future<void> _previewTts(int index) async {
    final text = _pages[index].text.trim();
    if (text.isEmpty) return;
    await TtsService.stop();
    await TtsService.speak(text);
  }

  void _done() {
    final result = <int, String>{};
    for (final p in _pages) {
      if (p.text.trim().isNotEmpty) {
        result[p.pageNumber] = p.text.trim();
      }
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filledCount = _pages.where((p) => p.text.trim().isNotEmpty).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Narration ($filledCount/${_pages.length} pages)'),
        actions: [
          TextButton(onPressed: _done, child: const Text('Done')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _extractingAll ? null : _extractAll,
                    icon: _extractingAll
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_fix_high),
                    label: Text(_extractingAll
                        ? 'Extracting ${(_extractProgress * 100).round()}%...'
                        : 'Extract All Text (OCR)'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                final page = _pages[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: page.text.trim().isNotEmpty
                                    ? theme.colorScheme.primary.withValues(alpha: 0.15)
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${page.pageNumber}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: page.text.trim().isNotEmpty
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                            const Gap(8),
                            Expanded(
                              child: Text(
                                'Page ${page.pageNumber}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            if (page.isExtracting)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else ...[
                              IconButton(
                                icon: const Icon(Icons.auto_fix_high, size: 20),
                                tooltip: 'Extract text from page',
                                onPressed: () => _extractFromPage(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.volume_up_outlined, size: 20),
                                tooltip: 'Preview TTS',
                                onPressed: page.text.trim().isEmpty
                                    ? null
                                    : () => _previewTts(index),
                              ),
                            ],
                          ],
                        ),
                        const Gap(8),
                        TextField(
                          controller: TextEditingController(text: page.text),
                          onChanged: (v) => page.text = v,
                          maxLines: 4,
                          minLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Enter narration text for page ${page.pageNumber}...',
                            border: const OutlineInputBorder(),
                            contentPadding: const EdgeInsets.all(12),
                          ),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
