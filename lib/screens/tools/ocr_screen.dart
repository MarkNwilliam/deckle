import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/ocr_service.dart';

class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  String _extractedText = '';
  bool _processing = false;
  bool _hasResult = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) await _runOcr(image.path);
  }

  Future<void> _scanDocument() async {
    try {
      final permission = await Permission.camera.request();
      if (!permission.isGranted) return;
      final images = await CunningDocumentScanner.getPictures(
        scannerSource: ScannerSource.camera,
      );
      if (images != null && images.isNotEmpty) {
        await _runOcr(images.first);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e')),
        );
      }
    }
  }

  Future<void> _runOcr(String imagePath) async {
    setState(() { _processing = true; _hasResult = false; });
    try {
      final text = await OcrService.fromImage(imagePath);
      if (mounted) {
        setState(() { _extractedText = text; _hasResult = true; _processing = false; });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _processing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OCR failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognition'),
        actions: [
          if (_hasResult)
            IconButton(
              icon: const Icon(Icons.copy_all_outlined),
              tooltip: 'Copy all text',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _extractedText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Text copied')),
                );
              },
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
                    onPressed: _processing ? null : _scanDocument,
                    icon: _processing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.document_scanner),
                    label: Text(_processing ? 'Processing...' : 'Scan Document'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _processing ? null : _pickImage,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pick Image'),
                  ),
                ),
              ],
            ),
            const Gap(20),
            if (_processing)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!_hasResult)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.text_snippet_outlined,
                        size: 64,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
                      ),
                      const Gap(16),
                      Text(
                        'No text extracted yet',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const Gap(4),
                      Text(
                        'Scan a document or pick an image to extract text',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: SelectableText(
                    _extractedText.isEmpty ? '(No text found)' : _extractedText,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
