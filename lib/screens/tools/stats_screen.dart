import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_stats_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _processing = false;
  PdfStatsResult? _stats;
  String? _errorMsg;

  Future<void> _analyze() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() { _processing = true; _errorMsg = null; });
    try {
      final result = await PdfStatsService.analyze(doc.filePath);
      if (mounted) setState(() { _stats = result; _processing = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _errorMsg = 'Error: $e'; _processing = false; });
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Document Statistics')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_processing) const LinearProgressIndicator(),
          if (_errorMsg != null) ...[
            const Gap(12),
            Text(_errorMsg!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          if (_stats != null) ...[
            _statRow('Pages', '${_stats!.pageCount}'),
            _statRow('Words', '${_stats!.wordCount}'),
            _statRow('Characters', '${_stats!.charCount}'),
            _statRow('File Size', _formatSize(_stats!.fileSizeBytes)),
            _statRow('Bookmarks', '${_stats!.bookmarkCount}'),
            _statRow('Has Forms', _stats!.hasForms ? 'Yes' : 'No'),
            if (_stats!.title.isNotEmpty) _statRow('Title', _stats!.title),
            if (_stats!.author.isNotEmpty) _statRow('Author', _stats!.author),
            if (_stats!.creator.isNotEmpty) _statRow('Creator', _stats!.creator),
            const Gap(20),
            FilledButton.icon(
              onPressed: () async {
                final doc = context.read<PdfProvider>().current;
                if (doc == null) return;
                final file = await PdfStatsService.report(doc.filePath);
                if (!mounted) return;
                Share.shareXFiles([XFile(file.path)]);
              },
              icon: const Icon(Icons.share),
              label: const Text('Share Full Report'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _analyze,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.analytics),
              label: Text(_processing ? 'Analyzing...' : 'Analyze Document'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
