import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  int _pageNumber = 1;
  double _left = 0;
  double _top = 0;
  double _right = 0;
  double _bottom = 0;

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;
    final pageCount = doc?.pageCount ?? 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Crop Page')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Page: ', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: 12),
                DropdownButton<int>(
                  value: _pageNumber,
                  items: List.generate(
                    pageCount,
                    (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                  ),
                  onChanged: (v) => setState(() => _pageNumber = v!),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSlider('Left', _left, (v) => setState(() => _left = v)),
            _buildSlider('Top', _top, (v) => setState(() => _top = v)),
            _buildSlider('Right', _right, (v) => setState(() => _right = v)),
            _buildSlider('Bottom', _bottom, (v) => setState(() => _bottom = v)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (doc == null) return;
                  try {
                    final result = await PdfService.cropPage(
                      doc.filePath,
                      pageNumber: _pageNumber,
                      left: _left,
                      top: _top,
                      right: _right,
                      bottom: _bottom,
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
                icon: const Icon(Icons.crop),
                label: const Text('Apply Crop'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${value.round()} pt'),
          Slider(
            value: value,
            onChanged: onChanged,
            min: 0,
            max: 200,
          ),
        ],
      ),
    );
  }
}
