import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class WatermarkScreen extends StatefulWidget {
  const WatermarkScreen({super.key});

  @override
  State<WatermarkScreen> createState() => _WatermarkScreenState();
}

class _WatermarkScreenState extends State<WatermarkScreen> {
  final _controller = TextEditingController(text: 'CONFIDENTIAL');
  double _opacity = 0.3;
  double _fontSize = 60;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;

    return Scaffold(
      appBar: AppBar(title: const Text('Watermark')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Watermark text',
                hintText: 'e.g. CONFIDENTIAL, DRAFT',
              ),
            ),
            const SizedBox(height: 24),
            Text('Opacity: ${(_opacity * 100).round()}%'),
            Slider(
              value: _opacity,
              onChanged: (v) => setState(() => _opacity = v),
              min: 0.05,
              max: 0.8,
            ),
            const SizedBox(height: 16),
            Text('Font size: ${_fontSize.round()}'),
            Slider(
              value: _fontSize,
              onChanged: (v) => setState(() => _fontSize = v),
              min: 24,
              max: 120,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (doc == null || _controller.text.isEmpty) return;
                  try {
                    final result = await PdfService.addWatermark(
                      doc.filePath,
                      text: _controller.text,
                      fontSize: _fontSize,
                    );
                    if (context.mounted) {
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
                icon: const Icon(Icons.water_drop_outlined),
                label: const Text('Apply Watermark'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
