import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class ResizeScreen extends StatefulWidget {
  const ResizeScreen({super.key});
  @override
  State<ResizeScreen> createState() => _ResizeScreenState();
}

class _ResizeScreenState extends State<ResizeScreen> {
  PdfPageSize _size = PdfPageSize.a4;
  bool _processing = false;

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() => _processing = true);
    try {
      final result = await PdfService.resizePage(doc.filePath, newSize: _size);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Resized → ${result.path.split('/').last}')),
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
      appBar: AppBar(title: const Text('Resize Pages')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Page Size'),
            const Gap(12),
            DropdownButtonFormField<PdfPageSize>(
              initialValue: _size,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: PdfPageSize.a3, child: Text('A3')),
                DropdownMenuItem(value: PdfPageSize.a4, child: Text('A4')),
                DropdownMenuItem(value: PdfPageSize.a5, child: Text('A5')),
                DropdownMenuItem(value: PdfPageSize.letter, child: Text('Letter')),
                DropdownMenuItem(value: PdfPageSize.legal, child: Text('Legal')),
              ],
              onChanged: (v) => setState(() => _size = v ?? _size),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.aspect_ratio),
                label: Text(_processing ? 'Resizing...' : 'Apply Resize'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
