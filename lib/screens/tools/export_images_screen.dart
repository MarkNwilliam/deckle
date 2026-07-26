import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class ExportImagesScreen extends StatefulWidget {
  const ExportImagesScreen({super.key});
  @override
  State<ExportImagesScreen> createState() => _ExportImagesScreenState();
}

class _ExportImagesScreenState extends State<ExportImagesScreen> {
  bool _processing = false;
  List<File> _exportedFiles = [];

  Future<void> _export() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() => _processing = true);
    try {
      final images = await PdfService.exportPageAsImage(doc.filePath);
      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory(p.join(dir.path, 'deckle_export'));
      if (!await outDir.exists()) await outDir.create(recursive: true);
      final files = <File>[];
      for (var i = 0; i < images.length; i++) {
        final file = File(p.join(outDir.path, 'page_${i + 1}.png'));
        await file.writeAsBytes(images[i]);
        files.add(file);
      }
      if (!mounted) return;
      setState(() => _exportedFiles = files);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported ${files.length} images')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  Future<void> _share() async {
    if (_exportedFiles.isEmpty) return;
    await Share.shareXFiles(_exportedFiles.map((f) => XFile(f.path)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export as Images'),
        actions: [
          if (_exportedFiles.isNotEmpty)
            IconButton(onPressed: _share, icon: const Icon(Icons.share)),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              onPressed: _processing ? null : _export,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.image),
              label: Text(_processing ? 'Exporting...' : 'Export Pages as PNG'),
            ),
            const Gap(16),
            if (_exportedFiles.isNotEmpty)
              Text('${_exportedFiles.length} images exported'),
          ],
        ),
      ),
    );
  }
}
