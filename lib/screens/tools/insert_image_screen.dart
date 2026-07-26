// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class InsertImageScreen extends StatefulWidget {
  const InsertImageScreen({super.key});

  @override
  State<InsertImageScreen> createState() => _InsertImageScreenState();
}

class _InsertImageScreenState extends State<InsertImageScreen> {
  String? _imagePath;
  int _pageNumber = 1;
  double _x = 100;
  double _y = 100;
  double _scale = 1.0;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _imagePath = image.path);
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _imagePath == null) return;
    try {
      final result = await PdfService.insertImage(
        doc.filePath,
        _imagePath!,
        pageNumber: _pageNumber,
        x: _x,
        y: _y,
        width: 200 * _scale,
        height: 200 * _scale,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved: ${result.path.split('/').last}')),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.read<PdfProvider>();
    final pageCount = provider.pages.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Insert Image')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _pageNumber.clamp(1, pageCount),
              decoration: const InputDecoration(
                labelText: 'Target page',
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                pageCount,
                (i) => DropdownMenuItem(value: i + 1, child: Text('Page ${i + 1}')),
              ),
              onChanged: (v) => setState(() => _pageNumber = v ?? 1),
            ),
            const Gap(16),
            if (_imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_imagePath!),
                  height: 150,
                  fit: BoxFit.contain,
                ),
              )
            else
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 48,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                        const Gap(8),
                        Text('Tap to pick image', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            const Gap(16),
            if (_imagePath != null) ...[
              Text('Position X: ${_x.round()}'),
              Slider(
                value: _x,
                onChanged: (v) => setState(() => _x = v),
                min: 0,
                max: 500,
              ),
              Text('Position Y: ${_y.round()}'),
              Slider(
                value: _y,
                onChanged: (v) => setState(() => _y = v),
                min: 0,
                max: 700,
              ),
              Text('Scale: ${_scale.toStringAsFixed(1)}x'),
              Slider(
                value: _scale,
                onChanged: (v) => setState(() => _scale = v),
                min: 0.2,
                max: 3.0,
              ),
            ],
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(_imagePath == null ? 'Pick Image' : 'Change Image'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _imagePath == null ? null : _apply,
                    icon: const Icon(Icons.check),
                    label: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
