import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gap/gap.dart';
import '../../services/zip_compress_service.dart';

class ZipCompressScreen extends StatefulWidget {
  const ZipCompressScreen({super.key});

  @override
  State<ZipCompressScreen> createState() => _ZipCompressScreenState();
}

class _ZipCompressScreenState extends State<ZipCompressScreen> {
  final List<String> _selectedPaths = [];
  int _quality = 80;
  bool _processing = false;
  String? _lastOutputPath;

  int get _totalSize => _selectedPaths.fold(0, (sum, p) => sum + (File(p).lengthSync()));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ZIP & Share'),
        actions: [
          if (_lastOutputPath != null)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => Share.shareXFiles([XFile(_lastOutputPath!)]),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drop zone
            GestureDetector(
              onTap: _pickFiles,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.primary.withValues(alpha: 0.05),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.archive_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const Gap(12),
                    Text(
                      'Tap to select files',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      'PDFs, images, documents',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const Gap(20),

            // Selected files
            if (_selectedPaths.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selected (${_selectedPaths.length})',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    ZipCompressService.formatSize(_totalSize),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Gap(12),
              ...List.generate(_selectedPaths.length, (i) {
                final path = _selectedPaths[i];
                final name = path.split('/').last;
                final size = File(path).lengthSync();
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: _fileIcon(name),
                    title: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(ZipCompressService.formatSize(size)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _selectedPaths.removeAt(i)),
                    ),
                  ),
                );
              }),
              const Gap(20),

              // Quality slider
              Text('Compression', style: theme.textTheme.titleMedium),
              const Gap(8),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _quality.toDouble(),
                      min: 20,
                      max: 100,
                      divisions: 8,
                      label: '$_quality%',
                      onChanged: (v) => setState(() => _quality = v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '$_quality%',
                      textAlign: TextAlign.right,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Smaller file', style: theme.textTheme.bodySmall),
                  Text('Better quality', style: theme.textTheme.bodySmall),
                ],
              ),
              const Gap(24),

              // Output info
              if (_lastOutputPath != null) ...[
                Card(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle, color: Colors.green),
                    title: Text(
                      _lastOutputPath!.split('/').last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'Saved (${ZipCompressService.formatSize(File(_lastOutputPath!).lengthSync())})',
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () => Share.shareXFiles([XFile(_lastOutputPath!)]),
                      child: const Text('Share'),
                    ),
                  ),
                ),
                const Gap(16),
              ],

              // Compress button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _processing ? null : _compress,
                  icon: _processing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.archive),
                  label: Text(_processing ? 'Creating ZIP...' : 'Create ZIP'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fileIcon(String name) {
    final ext = name.split('.').last.toLowerCase();
    IconData icon;
    Color color;

    switch (ext) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.red;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        icon = Icons.image;
        color = Colors.blue;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description;
        color = Colors.blue.shade700;
        break;
      case 'xls':
      case 'xlsx':
        icon = Icons.table_chart;
        color = Colors.green;
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.grey;
    }

    return Icon(icon, color: color);
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );
    if (result != null) {
      final paths = result.files
          .where((f) => f.path != null)
          .map((f) => f.path!)
          .toList();
      setState(() => _selectedPaths.addAll(paths));
    }
  }

  Future<void> _compress() async {
    if (_selectedPaths.isEmpty) return;

    setState(() => _processing = true);
    try {
      final file = await ZipCompressService.zipFiles(
        _selectedPaths,
        quality: _quality,
      );
      if (mounted) {
        setState(() => _lastOutputPath = file.path);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Created → ${file.path.split('/').last}'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => Share.shareXFiles([XFile(file.path)]),
            ),
          ),
        );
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
