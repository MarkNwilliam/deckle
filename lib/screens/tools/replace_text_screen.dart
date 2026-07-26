import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class ReplaceTextScreen extends StatefulWidget {
  const ReplaceTextScreen({super.key});
  @override
  State<ReplaceTextScreen> createState() => _ReplaceTextScreenState();
}

class _ReplaceTextScreenState extends State<ReplaceTextScreen> {
  final _findController = TextEditingController();
  final _replaceController = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _findController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final find = _findController.text;
    final replaceWith = _replaceController.text;
    if (find.isEmpty) return;
    setState(() => _processing = true);
    try {
      await PdfService.replaceText(doc.filePath, find: find, replaceWith: replaceWith);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Text replaced')));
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
      appBar: AppBar(title: const Text('Replace Text')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _findController,
              decoration: const InputDecoration(labelText: 'Find text', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _replaceController,
              decoration: const InputDecoration(labelText: 'Replace with', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.find_replace),
                label: Text(_processing ? 'Processing...' : 'Replace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
