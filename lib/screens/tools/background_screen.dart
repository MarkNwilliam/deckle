import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class BackgroundScreen extends StatefulWidget {
  const BackgroundScreen({super.key});
  @override
  State<BackgroundScreen> createState() => _BackgroundScreenState();
}

class _BackgroundScreenState extends State<BackgroundScreen> {
  final _pageController = TextEditingController(text: '1');
  String _colorName = 'White';
  bool _processing = false;

  static final _colors = <String, PdfColor>{
    'White': PdfColor(255, 255, 255),
    'Black': PdfColor(0, 0, 0),
    'Red': PdfColor(200, 50, 50),
    'Blue': PdfColor(0, 0, 255),
    'Green': PdfColor(0, 150, 0),
    'Yellow': PdfColor(255, 255, 0),
    'Grey': PdfColor(150, 150, 150),
  };

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    setState(() => _processing = true);
    try {
      await PdfService.setPageBackground(doc.filePath, pageNumber: page, color: _colors[_colorName]!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Background set')));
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
      appBar: AppBar(title: const Text('Background')),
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
            DropdownButtonFormField<String>(
              initialValue: _colorName,
              decoration: const InputDecoration(labelText: 'Color', border: OutlineInputBorder()),
              items: _colors.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _colorName = v ?? 'White'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.format_color_fill),
                label: Text(_processing ? 'Processing...' : 'Set Background'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
