import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../models/transition_style.dart';
import '../../services/storage_service.dart';
import '../../services/video_export_service.dart';
import 'narration_editor_screen.dart';

class VideoExportScreen extends StatefulWidget {
  const VideoExportScreen({super.key});

  @override
  State<VideoExportScreen> createState() => _VideoExportScreenState();
}

class _VideoExportScreenState extends State<VideoExportScreen> {
  String _aspectRatio = StorageService.defaultAspectRatio;
  bool _kenBurns = StorageService.kenBurnsEnabled;
  bool _enableNarration = false;
  double _secondsPerPage = 5.0;
  bool _exporting = false;
  double _progress = 0;
  String _progressMessage = '';

  TransitionStyle _transition = TransitionStyle.fade;
  double _transitionDuration = 0.8;
  Map<int, String> _narrationTexts = {};
  double _ttsRate = 0.5;

  int get _filledNarrationCount =>
      _narrationTexts.values.where((t) => t.trim().isNotEmpty).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final doc = context.watch<PdfProvider>().current;

    return Scaffold(
      appBar: AppBar(title: const Text('Export as Video')),
      body: doc == null
          ? const Center(child: Text('No document open'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Document info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.picture_as_pdf, color: theme.colorScheme.primary),
                          const Gap(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc.fileName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600)),
                                Text('${doc.pageCount} pages',
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Gap(24),

                  // Aspect ratio
                  Text('Aspect Ratio', style: theme.textTheme.titleMedium),
                  const Gap(8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: '9:16', label: Text('9:16')),
                      ButtonSegment(value: '1:1', label: Text('1:1')),
                      ButtonSegment(value: '16:9', label: Text('16:9')),
                    ],
                    selected: {_aspectRatio},
                    onSelectionChanged: _exporting
                        ? null
                        : (s) => setState(() => _aspectRatio = s.first),
                  ),
                  const Gap(24),

                  // Seconds per page
                  Text('Seconds per page: ${_secondsPerPage.round()}',
                      style: theme.textTheme.titleMedium),
                  Slider(
                    value: _secondsPerPage,
                    onChanged: _exporting
                        ? null
                        : (v) => setState(() => _secondsPerPage = v),
                    min: 2,
                    max: 15,
                    divisions: 13,
                  ),
                  const Gap(16),

                  // Ken Burns
                  SwitchListTile(
                    title: const Text('Ken Burns pan/zoom'),
                    subtitle: const Text('Subtle motion on each page'),
                    value: _kenBurns,
                    onChanged: _exporting ? null : (v) => setState(() => _kenBurns = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Gap(8),

                  // Transitions
                  Text('Scene Transition', style: theme.textTheme.titleMedium),
                  const Gap(8),
                  DropdownButtonFormField<TransitionStyle>(
                    initialValue: _transition,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: TransitionStyle.values
                        .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                        .toList(),
                    onChanged: _exporting
                        ? null
                        : (v) => setState(() => _transition = v ?? _transition),
                  ),
                  if (_transition.hasTransition) ...[
                    const Gap(8),
                    Text('Transition duration: ${_transitionDuration.toStringAsFixed(1)}s',
                        style: theme.textTheme.bodyMedium),
                    Slider(
                      value: _transitionDuration,
                      onChanged: _exporting
                          ? null
                          : (v) => setState(() => _transitionDuration = v),
                      min: 0.3,
                      max: 2.0,
                      divisions: 17,
                    ),
                  ],
                  const Gap(16),

                  // Narration
                  SwitchListTile(
                    title: const Text('Narration'),
                    subtitle: Text(
                      _enableNarration
                          ? '$_filledNarrationCount pages narrated'
                          : 'Read text aloud per page',
                    ),
                    value: _enableNarration,
                    onChanged: _exporting
                        ? null
                        : (v) => setState(() => _enableNarration = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_enableNarration) ...[
                    const Gap(8),
                    OutlinedButton.icon(
                      onPressed: _exporting ? null : _openNarrationEditor,
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Edit Narration Text'),
                    ),
                    const Gap(8),
                    Text('Speech rate: ${_ttsRate.toStringAsFixed(1)}x',
                        style: theme.textTheme.bodyMedium),
                    Slider(
                      value: _ttsRate,
                      onChanged: _exporting ? null : (v) => setState(() => _ttsRate = v),
                      min: 0.1,
                      max: 1.5,
                      divisions: 14,
                    ),
                  ],
                  const Gap(32),

                  // Progress
                  if (_exporting) ...[
                    LinearProgressIndicator(value: _progress),
                    const Gap(8),
                    Text(_progressMessage, style: theme.textTheme.bodySmall),
                    const Gap(16),
                  ],

                  // Export
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _exporting ? null : _export,
                      icon: _exporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.movie_creation_outlined),
                      label: Text(_exporting ? 'Exporting...' : 'Export Video'),
                    ),
                  ),
                  const Gap(12),
                  Text(
                    'Output: MP4 (H.264) · Saved to device',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _openNarrationEditor() async {
    final result = await Navigator.push<Map<int, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => NarrationEditorScreen(initialTexts: _narrationTexts),
      ),
    );
    if (result != null) {
      setState(() => _narrationTexts = result);
    }
  }

  Future<void> _export() async {
    final doc = context.read<PdfProvider>().current;
    if (doc == null) return;

    setState(() {
      _exporting = true;
      _progress = 0;
      _progressMessage = 'Starting...';
    });

    try {
      final result = await VideoExportService.exportPdfToVideo(
        doc.filePath,
        aspectRatio: _aspectRatio,
        secondsPerPage: _secondsPerPage,
        kenBurns: _kenBurns,
        transition: _transition,
        transitionDuration: _transitionDuration,
        narrationTexts: _enableNarration ? _narrationTexts : null,
        ttsRate: _ttsRate,
        onProgress: (progress, message) {
          if (mounted) {
            setState(() {
              _progress = progress;
              _progressMessage = message;
            });
          }
        },
      );

      if (!mounted) return;
      setState(() {
        _exporting = false;
        _progressMessage = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Video saved: ${result.path.split('/').last}'),
          action: SnackBarAction(
            label: 'Share',
            onPressed: () => Share.shareXFiles([XFile(result.path)]),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _progressMessage = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }
}
