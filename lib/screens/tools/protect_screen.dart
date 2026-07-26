import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:provider/provider.dart';
import '../../providers/pdf_provider.dart';
import '../../services/pdf_service.dart';

class ProtectScreen extends StatefulWidget {
  const ProtectScreen({super.key});

  @override
  State<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends State<ProtectScreen> {
  final _userPasswordController = TextEditingController();
  final _ownerPasswordController = TextEditingController();
  PdfEncryptionAlgorithm _algorithm = PdfEncryptionAlgorithm.aesx256Bit;
  final Set<PdfPermissionsFlags> _permissions = {PdfPermissionsFlags.print};

  @override
  void dispose() {
    _userPasswordController.dispose();
    _ownerPasswordController.dispose();
    super.dispose();
  }

  Future<void> _protect() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;
    final userPw = _userPasswordController.text;
    final ownerPw = _ownerPasswordController.text;
    if (userPw.isEmpty && ownerPw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one password')),
      );
      return;
    }
    try {
      final result = await PdfService.protectPdf(
        doc.filePath,
        userPassword: userPw.isNotEmpty ? userPw : null,
        ownerPassword: ownerPw.isNotEmpty ? ownerPw : null,
        algorithm: _algorithm,
        permissions: _permissions.toList(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Protected: ${result.path.split('/').last}')),
      );
      Share.shareXFiles([XFile(result.path)]);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Protect PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Passwords', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _userPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'User Password',
                hintText: 'Required to open the file',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ownerPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Owner Password',
                hintText: 'Required to change permissions',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text('Encryption', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<PdfEncryptionAlgorithm>(
              initialValue: _algorithm,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: PdfEncryptionAlgorithm.rc4x40Bit,
                  child: Text('RC4 40-bit (Legacy)'),
                ),
                DropdownMenuItem(
                  value: PdfEncryptionAlgorithm.rc4x128Bit,
                  child: Text('RC4 128-bit'),
                ),
                DropdownMenuItem(
                  value: PdfEncryptionAlgorithm.aesx128Bit,
                  child: Text('AES 128-bit'),
                ),
                DropdownMenuItem(
                  value: PdfEncryptionAlgorithm.aesx256Bit,
                  child: Text('AES 256-bit (Recommended)'),
                ),
                DropdownMenuItem(
                  value: PdfEncryptionAlgorithm.aesx256BitRevision6,
                  child: Text('AES 256-bit Rev 6'),
                ),
              ],
              onChanged: (v) => setState(() => _algorithm = v ?? _algorithm),
            ),
            const SizedBox(height: 24),
            Text('Permissions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _permissionTile('Print', PdfPermissionsFlags.print),
            _permissionTile('Edit Content', PdfPermissionsFlags.editContent),
            _permissionTile('Copy Content', PdfPermissionsFlags.copyContent),
            _permissionTile('Edit Annotations', PdfPermissionsFlags.editAnnotations),
            _permissionTile('Fill Form Fields', PdfPermissionsFlags.fillFields),
            _permissionTile('Assemble Document', PdfPermissionsFlags.assembleDocument),
            _permissionTile('Full Quality Print', PdfPermissionsFlags.fullQualityPrint),
            _permissionTile('Accessibility Copy', PdfPermissionsFlags.accessibilityCopyContent),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _protect,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Protect PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissionTile(String label, PdfPermissionsFlags flag) {
    return SwitchListTile(
      title: Text(label),
      value: _permissions.contains(flag),
      onChanged: (v) {
        setState(() {
          if (v) {
            _permissions.add(flag);
          } else {
            _permissions.remove(flag);
          }
        });
      },
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}
