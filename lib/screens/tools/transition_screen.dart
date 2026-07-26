import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class TransitionScreen extends StatefulWidget {
  const TransitionScreen({super.key});
  @override
  State<TransitionScreen> createState() => _TransitionScreenState();
}

class _TransitionScreenState extends State<TransitionScreen> {
  final _pageController = TextEditingController(text: '1');
  final _durationController = TextEditingController(text: '1');
  String _effectType = 'Fade';
  bool _processing = false;

  static const _effects = [
    'Fade',
    'Split',
    'Blinds',
    'Box',
    'Wipe',
    'Dissolve',
    'Glitter',
    'Cover',
    'Uncover',
    'Push',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    setState(() => _processing = true);
    try {
      await PdfService.addPageTransitionEffect(doc.filePath, pageNumber: page, effectType: _effectType);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transition applied')));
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
      appBar: AppBar(title: const Text('Page Transition')),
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
              initialValue: _effectType,
              decoration: const InputDecoration(labelText: 'Effect type', border: OutlineInputBorder()),
              items: _effects.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _effectType = v ?? 'Fade'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (seconds)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.slideshow),
                label: Text(_processing ? 'Processing...' : 'Apply Transition'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
