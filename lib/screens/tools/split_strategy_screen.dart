import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class SplitStrategyScreen extends StatefulWidget {
  const SplitStrategyScreen({super.key});
  @override
  State<SplitStrategyScreen> createState() => _SplitStrategyScreenState();
}

class _SplitStrategyScreenState extends State<SplitStrategyScreen> {
  final _pagesPerSplitController = TextEditingController(text: '5');
  bool _processing = false;

  @override
  void dispose() {
    _pagesPerSplitController.dispose();
    super.dispose();
  }

  Future<void> _split() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final n = int.tryParse(_pagesPerSplitController.text) ?? 5;
    if (n < 1) return;
    setState(() => _processing = true);
    try {
      final results = await PdfService.splitByStrategy(doc.filePath, pagesPerSplit: n);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Split into ${results.length} files')),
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
      appBar: AppBar(title: const Text('Split Strategy')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Split every N pages'),
            const Gap(12),
            TextField(
              controller: _pagesPerSplitController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Pages per split',
                border: OutlineInputBorder(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _split,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.call_split),
                label: Text(_processing ? 'Splitting...' : 'Split PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
