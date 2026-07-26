import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class QrCodeScreen extends StatefulWidget {
  const QrCodeScreen({super.key});
  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> {
  final _dataController = TextEditingController();
  final _pageController = TextEditingController(text: '1');
  final _xController = TextEditingController(text: '100');
  final _yController = TextEditingController(text: '100');
  bool _processing = false;

  @override
  void dispose() {
    _dataController.dispose();
    _pageController.dispose();
    _xController.dispose();
    _yController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null || _dataController.text.isEmpty) return;
    final page = int.tryParse(_pageController.text) ?? 1;
    final x = double.tryParse(_xController.text) ?? 100;
    final y = double.tryParse(_yController.text) ?? 100;
    setState(() => _processing = true);
    try {
      await PdfService.insertQrCode(
        doc.filePath,
        pageNumber: page,
        data: _dataController.text,
        x: x,
        y: y,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR code inserted')),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Insert QR Code')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _dataController,
              decoration: const InputDecoration(
                labelText: 'Text or URL',
                border: OutlineInputBorder(),
              ),
            ),
            const Gap(12),
            TextField(
              controller: _pageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Page number',
                border: OutlineInputBorder(),
              ),
            ),
            const Gap(12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _xController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'X', border: OutlineInputBorder()),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: TextField(
                    controller: _yController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Y', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const Gap(24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _processing ? null : _apply,
                icon: _processing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.qr_code),
                label: Text(_processing ? 'Inserting...' : 'Insert QR Code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
