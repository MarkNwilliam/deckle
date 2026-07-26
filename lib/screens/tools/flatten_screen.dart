import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class FlattenScreen extends StatefulWidget {
  const FlattenScreen({super.key});
  @override
  State<FlattenScreen> createState() => _FlattenScreenState();
}

class _FlattenScreenState extends State<FlattenScreen> {
  bool _processing = false;

  Future<void> _flatten() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() => _processing = true);
    try {
      final result = await PdfService.flattenPdf(doc.filePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Flattened → ${result.path.split('/').last}')),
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
      appBar: AppBar(title: const Text('Flatten PDF')),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: _processing ? null : _flatten,
          icon: _processing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.layers_clear),
          label: Text(_processing ? 'Flattening...' : 'Flatten PDF'),
        ),
      ),
    );
  }
}
