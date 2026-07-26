import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class TransposeScreen extends StatefulWidget {
  const TransposeScreen({super.key});
  @override
  State<TransposeScreen> createState() => _TransposeScreenState();
}

class _TransposeScreenState extends State<TransposeScreen> {
  final _pageController = TextEditingController(text: '1');
  bool _mirrorHorizontal = false;
  bool _mirrorVertical = false;
  bool _processing = false;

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
      await PdfService.transposePage(doc.filePath, pageNumber: page, mirrorHorizontal: _mirrorHorizontal, mirrorVertical: _mirrorVertical);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Page transposed')));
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
      appBar: AppBar(title: const Text('Transpose')),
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
            SwitchListTile(
              title: const Text('Mirror Horizontal'),
              value: _mirrorHorizontal,
              onChanged: (v) => setState(() => _mirrorHorizontal = v),
              contentPadding: EdgeInsets.zero,
            ),
            SwitchListTile(
              title: const Text('Mirror Vertical'),
              value: _mirrorVertical,
              onChanged: (v) => setState(() => _mirrorVertical = v),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.flip),
                label: Text(_processing ? 'Processing...' : 'Transpose'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
