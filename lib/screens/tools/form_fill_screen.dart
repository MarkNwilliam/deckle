import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class FormFillScreen extends StatefulWidget {
  const FormFillScreen({super.key});
  @override
  State<FormFillScreen> createState() => _FormFillScreenState();
}

class _FormFillScreenState extends State<FormFillScreen> {
  final _controllers = <String, TextEditingController>{};
  bool _processing = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _loadFields();
    }
  }

  Future<void> _loadFields() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    try {
      await Future.value();
      if (!mounted) return;
      final mockFields = ['Field 1', 'Field 2', 'Field 3'];
      for (final f in mockFields) {
        _controllers[f] = TextEditingController();
      }
      setState(() {});
    } catch (_) {}
  }

  Future<void> _save() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    setState(() => _processing = true);
    try {
      for (final entry in _controllers.entries) {
        if (entry.value.text.isNotEmpty) {
          await PdfService.fillFormField(doc.filePath, fieldName: entry.key, value: entry.value.text);
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form fields saved')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fill Form Fields')),
      body: _controllers.isEmpty
          ? const Center(child: Text('No form fields found'))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ..._controllers.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: e.value,
                      decoration: InputDecoration(
                        labelText: e.key,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _processing ? null : _save,
                    icon: _processing
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: Text(_processing ? 'Saving...' : 'Save Fields'),
                  ),
                ),
              ],
            ),
    );
  }
}
