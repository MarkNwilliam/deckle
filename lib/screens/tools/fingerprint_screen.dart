import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_fingerprint_service.dart';

class FingerprintScreen extends StatefulWidget {
  const FingerprintScreen({super.key});
  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen> {
  bool _processing = false;
  String? _hash;
  String? _errorMsg;

  Future<void> _compute() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() { _processing = true; _errorMsg = null; });
    try {
      final result = await PdfFingerprintService.compute(doc.filePath);
      final content = await result.readAsString();
      // Extract hash from report
      final hashMatch = RegExp(r'SHA-256: (\w+)').firstMatch(content);
      if (mounted) {
        setState(() {
          _hash = hashMatch?.group(1) ?? content;
          _processing = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _errorMsg = 'Error: $e'; _processing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Fingerprint')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_hash != null) ...[
            const Gap(12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SHA-256 Hash', style: theme.textTheme.titleSmall),
                    const Gap(8),
                    SelectableText(
                      _hash!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'IBMPlexMono',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(12),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _hash!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Hash copied')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy Hash'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _compute,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.fingerprint),
              label: Text(_processing ? 'Computing...' : 'Compute Fingerprint'),
            ),
          ),
        ],
      ),
    );
  }
}
