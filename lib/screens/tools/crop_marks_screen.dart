import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class CropMarksScreen extends StatefulWidget {
  const CropMarksScreen({super.key});
  @override
  State<CropMarksScreen> createState() => _CropMarksScreenState();
}

class _CropMarksScreenState extends State<CropMarksScreen> {
  final _markLengthController = TextEditingController(text: '20');
  final _markOffsetController = TextEditingController(text: '10');
  bool _processing = false;

  @override
  void dispose() {
    _markLengthController.dispose();
    _markOffsetController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final markLength = double.tryParse(_markLengthController.text) ?? 20;
    final markOffset = double.tryParse(_markOffsetController.text) ?? 10;
    setState(() => _processing = true);
    try {
      await PdfService.addCropMarks(doc.filePath, markLength: markLength, markOffset: markOffset);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Crop marks added')));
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
      appBar: AppBar(title: const Text('Crop Marks')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _markLengthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Mark length', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _markOffsetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Mark offset', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.crop_free),
                label: Text(_processing ? 'Processing...' : 'Add Crop Marks'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
