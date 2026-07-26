import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class StampScreen extends StatefulWidget {
  const StampScreen({super.key});
  @override
  State<StampScreen> createState() => _StampScreenState();
}

class _StampScreenState extends State<StampScreen> {
  final _pageController = TextEditingController(text: '1');
  final _textController = TextEditingController(text: 'CONFIDENTIAL');
  final _xController = TextEditingController(text: '0');
  final _yController = TextEditingController(text: '0');
  final _fontSizeController = TextEditingController(text: '48');
  final _angleController = TextEditingController(text: '45');
  String _colorName = 'Red';
  bool _processing = false;

  static final _colors = <String, PdfColor>{
    'Red': PdfColor(200, 50, 50),
    'Blue': PdfColor(0, 0, 255),
    'Green': PdfColor(0, 150, 0),
    'Black': PdfColor(0, 0, 0),
    'Grey': PdfColor(150, 150, 150),
  };

  @override
  void dispose() {
    _pageController.dispose();
    _textController.dispose();
    _xController.dispose();
    _yController.dispose();
    _fontSizeController.dispose();
    _angleController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    final x = double.tryParse(_xController.text) ?? 0;
    final y = double.tryParse(_yController.text) ?? 0;
    final fontSize = double.tryParse(_fontSizeController.text) ?? 48;
    final angle = double.tryParse(_angleController.text) ?? 45;
    setState(() => _processing = true);
    try {
      await PdfService.addRubberStamp(doc.filePath, pageNumber: page, text: _textController.text, x: x, y: y, fontSize: fontSize, angle: angle, color: _colors[_colorName]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stamp applied')));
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
      appBar: AppBar(title: const Text('Stamp')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _pageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Page number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              decoration: const InputDecoration(labelText: 'Stamp text', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _xController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'X', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _yController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Y', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fontSizeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Font size', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _angleController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Angle', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _colorName,
              decoration: const InputDecoration(labelText: 'Color', border: OutlineInputBorder()),
              items: _colors.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _colorName = v ?? 'Red'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.label),
                label: Text(_processing ? 'Processing...' : 'Apply Stamp'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
