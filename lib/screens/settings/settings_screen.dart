import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/storage_service.dart';
import '../tools/ocr_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Appearance
          _sectionHeader(context, 'Appearance'),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: themeProvider.isDark,
            onChanged: (_) => themeProvider.toggle(),
          ),

          const Divider(height: 1, indent: 16, endIndent: 16),

          // Video defaults
          _sectionHeader(context, 'Video Export'),
          ListTile(
            title: const Text('Default aspect ratio'),
            subtitle: Text(StorageService.defaultAspectRatio),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final ratio = await showDialog<String>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  title: const Text('Aspect Ratio'),
                  children: ['9:16', '1:1', '16:9']
                      .map((r) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, r),
                            child: Text(r),
                          ))
                      .toList(),
                ),
              );
              if (ratio != null) {
                StorageService.setDefaultAspectRatio(ratio);
                if (context.mounted) (context as Element).markNeedsBuild();
              }
            },
          ),
          SwitchListTile(
            title: const Text('Ken Burns effect'),
            subtitle: const Text('Pan/zoom animation on each page'),
            value: StorageService.kenBurnsEnabled,
            onChanged: (v) => StorageService.setKenBurns(v),
          ),

          const Divider(height: 1, indent: 16, endIndent: 16),

          // AI Add-ons
          _sectionHeader(context, 'AI Add-ons (Offline)'),
          _addonTile(
            context,
            title: 'OCR (Text Recognition)',
            subtitle: 'ML Kit · ~20MB · On-device',
            icon: Icons.document_scanner_outlined,
            status: 'Bundled',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OcrScreen()),
            ),
          ),
          _addonTile(
            context,
            title: 'AI Text Erase',
            subtitle: 'LaMa inpainting via ONNX · ~50MB',
            icon: Icons.auto_fix_high,
            status: 'Not loaded',
          ),
          _addonTile(
            context,
            title: 'Text-to-Speech',
            subtitle: 'Kokoro-82M (~90-600MB) or Piper (~75MB)',
            icon: Icons.record_voice_over,
            status: 'Not loaded',
          ),
          _addonTile(
            context,
            title: 'FFmpeg (Video Export)',
            subtitle: 'ffmpeg_kit_flutter_new · ~30MB',
            icon: Icons.movie_creation_outlined,
            status: 'Bundled',
          ),

          const Divider(height: 1, indent: 16, endIndent: 16),

          // About
          _sectionHeader(context, 'About'),
          ListTile(
            title: const Text('Deckle'),
            subtitle: const Text('v1.0.0 · A bookish PDF toolkit'),
          ),
          ListTile(
            title: const Text('Clear recent files'),
            onTap: () async {
              await StorageService.clearRecent();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recent files cleared')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.2,
            ),
      ),
    );
  }

  Widget _addonTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String status,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
