import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  bool _processing = false;
  List<int> _results = [];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final query = _queryController.text.trim();
    if (query.isEmpty) return;
    setState(() => _processing = true);
    try {
      final results = await PdfService.searchText(doc.filePath, query);
      if (!mounted) return;
      setState(() => _results = results);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Text')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _queryController,
              decoration: const InputDecoration(labelText: 'Search query', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.search),
                label: Text(_processing ? 'Searching...' : 'Search'),
              ),
            ),
            if (_results.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Found on ${_results.length} page(s):', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _results.map((p) => Chip(label: Text('Page $p'))).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
