import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class RemovePagesScreen extends StatefulWidget {
  const RemovePagesScreen({super.key});

  @override
  State<RemovePagesScreen> createState() => _RemovePagesScreenState();
}

class _RemovePagesScreenState extends State<RemovePagesScreen> {
  final Set<int> _selected = {};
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
    final theme = Theme.of(context);
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(
        title: Text('Remove Pages (${_selected.length} selected)'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              _selected.clear();
              for (var i = 0; i < provider.pages.length; i++) {
                _selected.add(i + 1);
              }
            }),
            child: const Text('All'),
          ),
          TextButton(
            onPressed: () => setState(() => _selected.clear()),
            child: const Text('None'),
          ),
          TextButton(
            onPressed: _selected.isEmpty
                ? null
                : () async {
                    if (doc == null) return;
                    try {
                      final result = await PdfService.deletePages(
                        doc.filePath,
                        pageNumbers: _selected.toList()..sort(),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Removed ${_selected.length} pages → ${result.path.split('/').last}')),
                        );
                        Share.shareXFiles([XFile(result.path)]);
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
            child: const Text('Delete'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.7,
              ),
              itemCount: provider.pages.length,
              itemBuilder: (context, index) {
                final pageNum = index + 1;
                final selected = _selected.contains(pageNum);
                final hasThumb = index < _thumbnails.length;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selected.remove(pageNum);
                      } else {
                        _selected.add(pageNum);
                      }
                    });
                  },
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          color: selected
                              ? theme.colorScheme.primary.withValues(alpha: 0.15)
                              : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: hasThumb
                                    ? Image.memory(
                                        _thumbnails[index],
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      )
                                    : Container(
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        child: Center(
                                          child: Text(
                                            '$pageNum',
                                            style: theme.textTheme.headlineMedium,
                                          ),
                                        ),
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  'Page $pageNum',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check,
                              color: theme.colorScheme.onPrimary,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
