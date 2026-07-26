import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/blank_pdf_service.dart';

class BlankPdfScreen extends StatefulWidget {
  const BlankPdfScreen({super.key});
  @override
  State<BlankPdfScreen> createState() => _BlankPdfScreenState();
}

class _BlankPdfScreenState extends State<BlankPdfScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  String _paperStyle = 'lined';
  int _pageCount = 1;
  final _widthController = TextEditingController(text: '595');
  final _heightController = TextEditingController(text: '842');

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final w = double.tryParse(_widthController.text) ?? 595;
      final h = double.tryParse(_heightController.text) ?? 842;
      final result = await BlankPdfService.create(
        paperStyle: _paperStyle,
        pageCount: _pageCount,
        width: w,
        height: h,
      );
      if (!mounted) return;
      setState(() { _outputPath = result.path; _statusMsg = 'Created!'; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Error: $e');
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Blank PDF')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _paperStyle,
            decoration: const InputDecoration(
              labelText: 'Paper Style',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'blank', child: Text('Blank')),
              DropdownMenuItem(value: 'lined', child: Text('Lined')),
              DropdownMenuItem(value: 'grid', child: Text('Grid')),
              DropdownMenuItem(value: 'dotted', child: Text('Dotted')),
              DropdownMenuItem(value: 'graph', child: Text('Graph')),
              DropdownMenuItem(value: 'ruled', child: Text('Ruled')),
            ],
            onChanged: (v) => setState(() => _paperStyle = v ?? 'lined'),
          ),
          const Gap(16),
          Text('Pages: $_pageCount', style: theme.textTheme.bodyMedium),
          Slider(
            value: _pageCount.toDouble(),
            min: 1,
            max: 50,
            divisions: 49,
            label: '$_pageCount pages',
            onChanged: (v) => setState(() => _pageCount = v.round()),
          ),
          const Gap(12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _widthController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Width (pt)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: TextField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Height (pt)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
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
          if (_outputPath != null) ...[
            const Gap(20),
            FilledButton.icon(
              onPressed: () => Share.shareXFiles([XFile(_outputPath!)]),
              icon: const Icon(Icons.share),
              label: const Text('Share'),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _create,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.note_add_outlined),
              label: Text(_processing ? 'Creating...' : 'Create PDF'),
            ),
          ),
        ],
      ),
    );
  }
}
