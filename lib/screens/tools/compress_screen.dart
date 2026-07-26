import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class CompressScreen extends StatefulWidget {
  const CompressScreen({super.key});
  @override
  State<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends State<CompressScreen> {
  bool _processing = false;

  Future<void> _compress() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() => _processing = true);
    try {
      final result = await PdfService.compressPdf(doc.filePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Compressed → ${result.path.split('/').last}')),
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
      appBar: AppBar(title: const Text('Compress PDF')),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: _processing ? null : _compress,
          icon: _processing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.compress),
          label: Text(_processing ? 'Compressing...' : 'Compress PDF'),
        ),
      ),
    );
  }
}
