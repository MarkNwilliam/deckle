import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class PageNumbersScreen extends StatefulWidget {
  const PageNumbersScreen({super.key});

  @override
  State<PageNumbersScreen> createState() => _PageNumbersScreenState();
}

class _PageNumbersScreenState extends State<PageNumbersScreen> {
  PageNumberPosition _position = PageNumberPosition.bottomCenter;

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;

    return Scaffold(
      appBar: AppBar(title: const Text('Page Numbers')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Position', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            RadioGroup<PageNumberPosition>(
              groupValue: _position,
              onChanged: (v) => setState(() => _position = v!),
              child: Column(
                children: PageNumberPosition.values.map(
                  (pos) => RadioListTile<PageNumberPosition>(
                    value: pos,
                    title: Text(_labelFor(pos)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ).toList(),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (doc == null) return;
                  try {
                    final result = await PdfService.addPageNumbers(
                      doc.filePath,
                      position: _position,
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
                icon: const Icon(Icons.numbers),
                label: const Text('Add Page Numbers'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _labelFor(PageNumberPosition pos) {
    switch (pos) {
      case PageNumberPosition.bottomCenter:
        return 'Bottom Center';
      case PageNumberPosition.bottomRight:
        return 'Bottom Right';
      case PageNumberPosition.bottomLeft:
        return 'Bottom Left';
      case PageNumberPosition.topCenter:
        return 'Top Center';
    }
  }
}
