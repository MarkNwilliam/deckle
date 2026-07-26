import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class RotateScreen extends StatefulWidget {
  const RotateScreen({super.key});

  @override
  State<RotateScreen> createState() => _RotateScreenState();
}

class _RotateScreenState extends State<RotateScreen> {
  final Set<int> _selected = {};
  PdfPageRotateAngle _angle = PdfPageRotateAngle.rotateAngle90;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rotate Pages'),
        actions: [
          TextButton(
            onPressed: _selected.isEmpty
                ? null
                : () async {
                    if (doc == null) return;
                    try {
                      final result = await PdfService.rotatePages(
                        doc.filePath,
                        pageNumbers: _selected.toList(),
                        angle: _angle,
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
            child: const Text('Apply'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text('Rotation: ', style: theme.textTheme.bodyMedium),
                const Spacer(),
                SegmentedButton<PdfPageRotateAngle>(
                  segments: const [
                    ButtonSegment(
                        value: PdfPageRotateAngle.rotateAngle90,
                        label: Text('90°')),
                    ButtonSegment(
                        value: PdfPageRotateAngle.rotateAngle180,
                        label: Text('180°')),
                    ButtonSegment(
                        value: PdfPageRotateAngle.rotateAngle270,
                        label: Text('270°')),
                  ],
                  selected: {_angle},
                  onSelectionChanged: (s) => setState(() => _angle = s.first),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.pages.length,
              itemBuilder: (context, index) {
                final selected = _selected.contains(index + 1);
                return Card(
                  child: CheckboxListTile(
                    value: selected,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _selected.add(index + 1);
                        } else {
                          _selected.remove(index + 1);
                        }
                      });
                    },
                    title: Text('Page ${index + 1}'),
                    secondary: AnimatedRotation(
                      turns: _angle == PdfPageRotateAngle.rotateAngle90
                          ? 0.25
                          : _angle == PdfPageRotateAngle.rotateAngle180
                              ? 0.5
                              : 0.75,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.description_outlined,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
