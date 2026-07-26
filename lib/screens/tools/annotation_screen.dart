import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

enum _AnnotationType { highlight, underline, strikethrough, note }

class AnnotationScreen extends StatefulWidget {
  const AnnotationScreen({super.key});
  @override
  State<AnnotationScreen> createState() => _AnnotationScreenState();
}

class _AnnotationScreenState extends State<AnnotationScreen> {
  _AnnotationType _type = _AnnotationType.highlight;
  final _pageController = TextEditingController(text: '1');
  final _xController = TextEditingController(text: '50');
  final _yController = TextEditingController(text: '50');
  final _widthController = TextEditingController(text: '200');
  final _heightController = TextEditingController(text: '20');
  final _noteController = TextEditingController(text: '');
  bool _processing = false;

  @override
  void dispose() {
    _pageController.dispose();
    _xController.dispose();
    _yController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    final x = double.tryParse(_xController.text) ?? 50;
    final y = double.tryParse(_yController.text) ?? 50;
    final w = double.tryParse(_widthController.text) ?? 200;
    final h = double.tryParse(_heightController.text) ?? 20;
    setState(() => _processing = true);
    try {
      switch (_type) {
        case _AnnotationType.highlight:
          await PdfService.addHighlight(doc.filePath, pageNumber: page, x: x, y: y, width: w, height: h);
          break;
        case _AnnotationType.underline:
          await PdfService.addUnderline(doc.filePath, pageNumber: page, x: x, y: y, width: w, height: h);
          break;
        case _AnnotationType.strikethrough:
          await PdfService.addStrikethrough(doc.filePath, pageNumber: page, x: x, y: y, width: w, height: h);
          break;
        case _AnnotationType.note:
          await PdfService.addStickyNote(doc.filePath, pageNumber: page, x: x, y: y, text: _noteController.text);
          break;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annotation applied')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Annotate PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Type'),
            const Gap(8),
            SegmentedButton<_AnnotationType>(
              segments: const [
                ButtonSegment(value: _AnnotationType.highlight, label: Text('Highlight')),
                ButtonSegment(value: _AnnotationType.underline, label: Text('Underline')),
                ButtonSegment(value: _AnnotationType.strikethrough, label: Text('Strike')),
                ButtonSegment(value: _AnnotationType.note, label: Text('Note')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const Gap(16),
            TextField(
              controller: _pageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Page number', border: OutlineInputBorder()),
            ),
            const Gap(12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _xController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'X', border: OutlineInputBorder()),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: TextField(
                    controller: _yController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Y', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const Gap(12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _widthController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Width', border: OutlineInputBorder()),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Height', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            if (_type == _AnnotationType.note) ...[
              const Gap(12),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note text', border: OutlineInputBorder()),
              ),
            ],
            const Gap(24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.highlight),
                label: Text(_processing ? 'Applying...' : 'Apply Annotation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
