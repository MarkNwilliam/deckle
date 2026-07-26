import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/scan_service.dart';
import '../../services/pdf_service.dart';
import 'package:provider/provider.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final List<String> _scannedImages = [];
  bool _scanning = false;

  Future<void> _scanCamera() async {
    setState(() => _scanning = true);
    try {
      final images = await ScanService.scanFromCamera();
      if (mounted) setState(() => _scannedImages.addAll(images));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e')),
        );
      }
    }
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _scanGallery() async {
    setState(() => _scanning = true);
    try {
      final images = await ScanService.scanFromGallery();
      if (mounted) setState(() => _scannedImages.addAll(images));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e')),
        );
      }
    }
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _saveAsPdf() async {
    if (_scannedImages.isEmpty) return;
    try {
      final result = await PdfService.createPdfFromImages(
        _scannedImages,
        outputName: 'scan_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved: ${result.path.split('/').last}')),
        );
        Share.shareXFiles([XFile(result.path)]);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _addToCurrentPdf() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _scannedImages.isEmpty) return;
    try {
      final result = await PdfService.createPdfFromImages(
        _scannedImages,
        outputName: 'scanned_added_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added to ${result.path.split('/').last}')),
        );
        Share.shareXFiles([XFile(result.path)]);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final doc = context.watch<PdfProvider>().current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Scanner'),
        actions: [
          if (_scannedImages.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _scannedImages.clear()),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _scanning ? null : _scanCamera,
                    icon: _scanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.camera_alt_outlined),
                    label: Text(_scanning ? 'Scanning...' : 'Camera'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _scanning ? null : _scanGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            const Gap(20),
            if (_scannedImages.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.document_scanner,
                        size: 64,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
                      ),
                      const Gap(16),
                      Text(
                        'No scans yet',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const Gap(4),
                      Text(
                        'Scan documents with camera or pick from gallery',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: _scannedImages.length,
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(
                              File(_scannedImages[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => setState(() => _scannedImages.removeAt(index)),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: theme.colorScheme.onError,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            if (_scannedImages.isNotEmpty) ...[
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveAsPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Save as PDF'),
                    ),
                  ),
                  if (doc != null) ...[
                    const Gap(12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _addToCurrentPdf,
                        icon: const Icon(Icons.add),
                        label: const Text('Add to PDF'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
