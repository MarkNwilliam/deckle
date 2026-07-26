import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';

class EdgeDetectionScreen extends StatefulWidget {
  const EdgeDetectionScreen({super.key});
  @override
  State<EdgeDetectionScreen> createState() => _EdgeDetectionScreenState();
}

class _EdgeDetectionScreenState extends State<EdgeDetectionScreen> {
  bool _processing = false;
  String? _statusMsg;
  String? _errorMsg;

  Future<void> _scan() async {
    try {
      final permission = await Permission.camera.request();
      if (!permission.isGranted) {
        setState(() => _errorMsg = 'Camera permission denied');
        return;
      }
      setState(() { _processing = true; _errorMsg = null; });
      final images = await CunningDocumentScanner.getPictures(
        scannerSource: ScannerSource.camera,
      );
      if (images != null && images.isNotEmpty) {
        setState(() => _statusMsg = 'Scanned ${images.length} page(s) with auto edge detection');
      }
    } catch (e) {
      setState(() => _errorMsg = 'Scan failed: $e');
    }
    setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Scan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Auto Edge Detection', style: theme.textTheme.titleMedium),
                  const Gap(8),
                  Text(
                    'Uses AI-powered edge detection to automatically crop and straighten scanned documents.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_statusMsg != null) ...[
            const Gap(12),
            Text(_statusMsg!, style: TextStyle(color: theme.colorScheme.primary)),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _scan,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.crop_free_outlined),
              label: Text(_processing ? 'Scanning...' : 'Smart Scan'),
            ),
          ),
        ],
      ),
    );
  }
}
