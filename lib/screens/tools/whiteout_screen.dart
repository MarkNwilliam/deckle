import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class WhiteoutScreen extends StatefulWidget {
  const WhiteoutScreen({super.key});
  @override
  State<WhiteoutScreen> createState() => _WhiteoutScreenState();
}

class _WhiteoutScreenState extends State<WhiteoutScreen> {
  final _pageController = TextEditingController(text: '1');
  final _xController = TextEditingController(text: '0');
  final _yController = TextEditingController(text: '0');
  final _widthController = TextEditingController(text: '100');
  final _heightController = TextEditingController(text: '50');
  bool _processing = false;

  @override
  void dispose() {
    _pageController.dispose();
    _xController.dispose();
    _yController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    final x = double.tryParse(_xController.text) ?? 0;
    final y = double.tryParse(_yController.text) ?? 0;
    final w = double.tryParse(_widthController.text) ?? 100;
    final h = double.tryParse(_heightController.text) ?? 50;
    setState(() => _processing = true);
    try {
      await PdfService.whiteoutPage(doc.filePath, pageNumber: page, x: x, y: y, width: w, height: h);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Whiteout applied')),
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
      appBar: AppBar(title: const Text('Whiteout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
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
            const Gap(24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.brush),
                label: Text(_processing ? 'Applying...' : 'Apply Whiteout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
