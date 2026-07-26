import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class BatesScreen extends StatefulWidget {
  const BatesScreen({super.key});
  @override
  State<BatesScreen> createState() => _BatesScreenState();
}

class _BatesScreenState extends State<BatesScreen> {
  final _startController = TextEditingController(text: '1');
  final _incrementController = TextEditingController(text: '1');
  final _prefixController = TextEditingController();
  final _suffixController = TextEditingController();
  bool _processing = false;

  @override
  void dispose() {
    _startController.dispose();
    _incrementController.dispose();
    _prefixController.dispose();
    _suffixController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final start = int.tryParse(_startController.text) ?? 1;
    final increment = int.tryParse(_incrementController.text) ?? 1;
    setState(() => _processing = true);
    try {
      await PdfService.addBatesNumbering(doc.filePath, startNumber: start, increment: increment, prefix: _prefixController.text, suffix: _suffixController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bates numbers added')));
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
      appBar: AppBar(title: const Text('Bates Numbering')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _startController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Start number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _incrementController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Increment', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prefixController,
              decoration: const InputDecoration(labelText: 'Prefix', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _suffixController,
              decoration: const InputDecoration(labelText: 'Suffix', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.onetwothree),
                label: Text(_processing ? 'Processing...' : 'Add Bates Numbers'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
