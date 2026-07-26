import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class SignatureScreen extends StatefulWidget {
  const SignatureScreen({super.key});
  @override
  State<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {
  String? _imagePath;
  int _pageNumber = 1;
  double _x = 100;
  double _y = 600;
  bool _processing = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _imagePath = image.path);
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _imagePath == null) return;
    setState(() => _processing = true);
    try {
      await PdfService.addDigitalSignature(
        doc.filePath,
        pageNumber: _pageNumber,
        imagePath: _imagePath!,
        x: _x,
        y: _y,
        width: 150,
        height: 50,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signature applied')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = context.read<PdfProvider>().pages.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Signature')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _imagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(_imagePath!), fit: BoxFit.contain),
                      )
                    : const Center(child: Text('Tap to pick signature image')),
              ),
            ),
            const Gap(16),
            DropdownButtonFormField<int>(
              initialValue: _pageNumber.clamp(1, pageCount),
              decoration: const InputDecoration(labelText: 'Page', border: OutlineInputBorder()),
              items: List.generate(pageCount, (i) => DropdownMenuItem(value: i + 1, child: Text('Page ${i + 1}'))),
              onChanged: (v) => setState(() => _pageNumber = v ?? 1),
            ),
            const Gap(12),
            Text('X: ${_x.round()}'),
            Slider(value: _x, onChanged: (v) => setState(() => _x = v), min: 0, max: 500),
            Text('Y: ${_y.round()}'),
            Slider(value: _y, onChanged: (v) => setState(() => _y = v), min: 0, max: 800),
            const Gap(16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing || _imagePath == null ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.draw),
                label: Text(_processing ? 'Applying...' : 'Apply Signature'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
