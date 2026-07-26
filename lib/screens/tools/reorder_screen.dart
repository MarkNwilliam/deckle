import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class ReorderScreen extends StatefulWidget {
  const ReorderScreen({super.key});

  @override
  State<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends State<ReorderScreen> {
  List<Uint8List> _thumbnails = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadThumbnails();
  }

  Future<void> _loadThumbnails() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    try {
      final thumbs = await PdfService.renderThumbnails(doc.filePath);
      if (mounted) setState(() { _thumbnails = thumbs; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorder Pages'),
        actions: [
          TextButton(
            onPressed: () async {
              if (doc == null) return;
              try {
                final result = await provider.applyReorder(doc.filePath);
                if (result != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved: ${result.path.split('/').last}')),
                  );
                  Share.shareXFiles([XFile(result.path)]);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.pages.length,
              onReorder: provider.reorder,
              itemBuilder: (context, index) {
                final page = provider.pages[index];
                final hasThumb = index < _thumbnails.length;
                final theme = Theme.of(context);
                return Card(
                  key: ValueKey('page_$index'),
                  child: ListTile(
                    leading: hasThumb
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.memory(
                              _thumbnails[index],
                              width: 40,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            width: 40,
                            height: 56,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                    title: Text('Page ${page.index + 1}'),
                    trailing: const Icon(Icons.drag_handle),
                  ),
                );
              },
            ),
    );
  }
}
