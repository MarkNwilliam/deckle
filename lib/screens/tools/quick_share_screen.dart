import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';

class QuickShareScreen extends StatelessWidget {
  const QuickShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<PdfProvider>().current;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Share')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (doc == null)
            const Center(child: Text('No document open'))
          else ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.description),
                title: Text(doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${doc.pageCount} pages'),
              ),
            ),
            const Gap(20),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share Sheet'),
              subtitle: const Text('Open system share dialog'),
              onTap: () => Share.shareXFiles([XFile(doc.filePath)]),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy File Path'),
              subtitle: Text(doc.filePath, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () {
                Clipboard.setData(ClipboardData(text: doc.filePath));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Path copied')),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: const Text('Open in Files App'),
              onTap: () => OpenFile.open(doc.filePath),
            ),
          ],
        ],
      ),
    );
  }
}
