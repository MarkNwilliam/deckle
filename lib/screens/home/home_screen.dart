import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/pdf_provider.dart';
import '../../services/storage_service.dart';
import '../../services/pdf_service.dart';
import '../../models/pdf_document.dart';
import '../../widgets/deckle_card.dart';
import '../editor/editor_screen.dart';
import '../settings/settings_screen.dart';
import '../tools/image_to_pdf_screen.dart';
import '../tools/scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<DecklePdfDocument> _recent = [];
  List<DecklePdfDocument> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await StorageService.pruneDeleted();
    setState(() {
      _recent = StorageService.getRecentFiles();
      _favorites = StorageService.getFavorites();
    });
  }

  Future<void> _toggleFavorite(DecklePdfDocument doc) async {
    await StorageService.toggleFavorite(doc);
    _loadData();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      _openFile(result.files.single.path!);
    }
  }

  Future<void> _openFile(String path) async {
    final provider = context.read<PdfProvider>();
    await provider.openFile(path);
    if (mounted && provider.current != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EditorScreen()),
      ).then((_) => _loadData());
    }
  }

  Future<void> _merge() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result != null && result.files.length >= 2) {
      final paths = result.files.map((f) => f.path!).where((p) => p.isNotEmpty).toList();
      if (paths.length >= 2) {
        try {
          final output = await PdfService.merge(paths);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Merged → ${output.path.split('/').last}')),
            );
            _openFile(output.path);
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Merge failed: $e')),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Deckle'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            sliver: SliverList.list(
              children: [
                // Quick actions
                Text('Tools', style: theme.textTheme.titleMedium),
                const Gap(12),
                Row(
                  children: [
                    Expanded(
                      child: DeckleActionCard(
                        icon: Icons.file_open_outlined,
                        label: 'Open',
                        onTap: _pickFile,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: DeckleActionCard(
                        icon: Icons.merge_type,
                        label: 'Merge',
                        onTap: _merge,
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                Row(
                  children: [
                    Expanded(
                      child: DeckleActionCard(
                        icon: Icons.photo_library_outlined,
                        label: 'Images→PDF',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ImageToPdfScreen()),
                        ),
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: DeckleActionCard(
                        icon: Icons.document_scanner,
                        label: 'Scan',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ScanScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(32),

                // Favorites
                if (_favorites.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Favorites', style: theme.textTheme.titleMedium),
                      TextButton(
                        onPressed: () async {
                          await StorageService.clearFavorites();
                          _loadData();
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const Gap(12),
                  ...List.generate(_favorites.length, (i) {
                    final doc = _favorites[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DeckleRecentTile(
                        document: doc,
                        onTap: () => _openFile(doc.filePath),
                        onDelete: () async {
                          await StorageService.removeFavorite(doc.id);
                          _loadData();
                        },
                        onShare: () {
                          Share.shareXFiles([XFile(doc.filePath)]);
                        },
                      ),
                    );
                  }),
                  const Gap(32),
                ],

                // Recent files
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent', style: theme.textTheme.titleMedium),
                    if (_recent.isNotEmpty)
                      TextButton(
                        onPressed: () async {
                          await StorageService.clearRecent();
                          _loadData();
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                const Gap(12),

                if (_recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
                          ),
                          const Gap(12),
                          Text(
                            'No recent files',
                            style: theme.textTheme.bodySmall,
                          ),
                          const Gap(4),
                          Text(
                            'Open a PDF to get started',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...List.generate(_recent.length, (i) {
                    final doc = _recent[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DeckleRecentTile(
                        document: doc,
                        onTap: () => _openFile(doc.filePath),
                        onDelete: () async {
                          await StorageService.removeRecent(doc.id);
                          _loadData();
                        },
                        onShare: () {
                          Share.shareXFiles([XFile(doc.filePath)]);
                        },
                        onToggleFavorite: () => _toggleFavorite(doc),
                        isFavorite: StorageService.isFavorite(doc.id),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
