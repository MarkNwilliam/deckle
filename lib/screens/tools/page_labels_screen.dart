import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/storage_service.dart';

class PageLabelsScreen extends StatefulWidget {
  const PageLabelsScreen({super.key});

  @override
  State<PageLabelsScreen> createState() => _PageLabelsScreenState();
}

class _PageLabelsScreenState extends State<PageLabelsScreen> {
  final Map<int, TextEditingController> _controllers = {};
  bool _processing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadLabels();
  }

  void _loadLabels() {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;

    final labels = StorageService.getPageLabels(doc.id);
    for (var i = 0; i < doc.pageCount; i++) {
      _controllers[i] = TextEditingController(
        text: labels[i + 1] ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Page Labels'),
        actions: [
          TextButton(
            onPressed: _processing ? null : _saveLabels,
            child: const Text('Save'),
          ),
        ],
      ),
      body: doc == null
          ? const Center(child: Text('No document open'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: doc.pageCount,
              itemBuilder: (context, index) {
                final controller = _controllers[index];
                if (controller == null) return const SizedBox();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                    title: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'Page ${index + 1} label',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _processing ? null : _applyLabels,
            icon: _processing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.label),
            label: Text(_processing ? 'Applying...' : 'Apply Labels to PDF'),
          ),
        ),
      ),
    );
  }

  Future<void> _saveLabels() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;

    final labels = <int, String>{};
    for (final entry in _controllers.entries) {
      final text = entry.value.text.trim();
      if (text.isNotEmpty) {
        labels[entry.key + 1] = text;
      }
    }
    await StorageService.setPageLabels(doc.id, labels);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Labels saved')),
      );
    }
  }

  Future<void> _applyLabels() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;

    setState(() => _processing = true);
    try {
      final labels = <int, String>{};
      for (final entry in _controllers.entries) {
        final text = entry.value.text.trim();
        if (text.isNotEmpty) {
          labels[entry.key + 1] = text;
        }
      }

      if (labels.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No labels to apply')),
          );
        }
        return;
      }

      final outputName = StorageService.generateOutputName(
        doc.fileName,
        'labeled',
      );
      final file = await PdfService.applyPageLabels(
        doc.filePath,
        labels: labels,
        outputName: outputName,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Created → ${file.path.split('/').last}')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }
}
