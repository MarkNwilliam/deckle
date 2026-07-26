import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/audio_comment_service.dart';

class AudioCommentScreen extends StatefulWidget {
  const AudioCommentScreen({super.key});
  @override
  State<AudioCommentScreen> createState() => _AudioCommentScreenState();
}

class _AudioCommentScreenState extends State<AudioCommentScreen> {
  bool _processing = false;
  String? _outputPath;
  String? _statusMsg;
  String? _errorMsg;
  final List<_AudioEntry> _entries = [];

  Future<void> _addAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m4a', 'mp3', 'wav', 'aac'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _entries.add(_AudioEntry(
        path: result.files.first.path!,
        name: result.files.first.name,
      )));
    }
  }

  void _removeEntry(int index) {
    setState(() => _entries.removeAt(index));
  }

  Future<void> _create() async {
    if (_entries.isEmpty) return;
    setState(() { _processing = true; _errorMsg = null; _statusMsg = null; });
    try {
      final paths = _entries.map((e) => e.path).toList();
      final pages = _entries.map((e) => e.pageNumber).toList();
      final result = await AudioCommentService.create(
        audioPaths: paths,
        pageNumbers: pages,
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
      appBar: AppBar(title: const Text('Audio Comments')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ElevatedButton.icon(
            onPressed: _addAudio,
            icon: const Icon(Icons.mic),
            label: const Text('Add Audio File'),
          ),
          const Gap(12),
          for (var i = 0; i < _entries.length; i++)
            Card(
              child: ListTile(
                title: Text(_entries[i].name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Row(
                  children: [
                    const Text('Page: '),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        controller: TextEditingController(text: '${_entries[i].pageNumber}'),
                        onChanged: (v) => _entries[i].pageNumber = int.tryParse(v) ?? 1,
                        decoration: const InputDecoration(isDense: true),
                      ),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => _removeEntry(i),
                ),
              ),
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
              onPressed: _processing || _entries.isEmpty ? null : _create,
              icon: _processing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.mic),
              label: Text(_processing ? 'Creating...' : 'Create Audio Comments'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioEntry {
  final String path;
  final String name;
  int pageNumber = 1;
  _AudioEntry({required this.path, required this.name});
}
