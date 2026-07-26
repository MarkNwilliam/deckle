import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pdf_document.dart';

class StorageService {
  static const String _recentBox = 'deckle_recent';
  static const String _settingsBox = 'deckle_settings';
  static const String _favoritesBox = 'deckle_favorites';
  static const int _maxRecent = 30;

  static late Box<Map> _recent;
  static late Box _settings;
  static late Box<Map> _favorites;

  static Future<void> init() async {
    await Hive.initFlutter();
    _recent = await Hive.openBox<Map>(_recentBox);
    _settings = await Hive.openBox(_settingsBox);
    _favorites = await Hive.openBox<Map>(_favoritesBox);
  }

  /// Test-only init that uses Hive.init() instead of Hive.initFlutter().
  static Future<void> initForTest() async {
    _recent = await Hive.openBox<Map>(_recentBox);
    _settings = await Hive.openBox(_settingsBox);
    _favorites = await Hive.openBox<Map>(_favoritesBox);
  }

  // ── Recent files ──

  static List<DecklePdfDocument> getRecentFiles() {
    final files = _recent.values
        .map((m) => DecklePdfDocument.fromMap(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return files;
  }

  static Future<void> addRecent(DecklePdfDocument doc) async {
    final existing = getRecentFiles()
        .where((d) => d.filePath == doc.filePath)
        .toList();
    for (final e in existing) {
      await _recent.delete(e.id);
    }

    final current = getRecentFiles();
    if (current.length >= _maxRecent) {
      final toRemove = current.sublist(_maxRecent - 1);
      for (final r in toRemove) {
        await _recent.delete(r.id);
      }
    }

    await _recent.put(doc.id, doc.toMap());
  }

  static Future<void> updateLastModified(String id) async {
    final existing = _recent.get(id);
    if (existing != null) {
      final updated = Map<String, dynamic>.from(existing);
      updated['lastModifiedAt'] = DateTime.now().toIso8601String();
      await _recent.put(id, updated);
    }
  }

  static Future<void> removeRecent(String id) async {
    await _recent.delete(id);
  }

  static Future<void> clearRecent() async {
    await _recent.clear();
  }

  static Future<void> pruneDeleted() async {
    for (final entry in _recent.toMap().entries) {
      final doc =
          DecklePdfDocument.fromMap(Map<String, dynamic>.from(entry.value));
      if (!await File(doc.filePath).exists()) {
        await _recent.delete(entry.key);
      }
    }
  }

  // ── Favorites ──

  static List<DecklePdfDocument> getFavorites() {
    final favs = _favorites.values
        .map((m) => DecklePdfDocument.fromMap(Map<String, dynamic>.from(m)))
        .toList()
      ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return favs;
  }

  static Future<void> toggleFavorite(DecklePdfDocument doc) async {
    final isFav = _favorites.containsKey(doc.id);
    if (isFav) {
      await _favorites.delete(doc.id);
    } else {
      await _favorites.put(doc.id, doc.copyWith(isFavorite: true).toMap());
    }
  }

  static bool isFavorite(String id) {
    return _favorites.containsKey(id);
  }

  static Future<void> removeFavorite(String id) async {
    await _favorites.delete(id);
  }

  static Future<void> clearFavorites() async {
    await _favorites.clear();
  }

  // ── Page Labels ──

  static Map<int, String> getPageLabels(String docId) {
    final labels = _settings.get('pageLabels_$docId', defaultValue: {});
    return Map<int, String>.from(labels as Map? ?? {});
  }

  static Future<void> setPageLabels(
      String docId, Map<int, String> labels) async {
    await _settings.put('pageLabels_$docId', labels);
  }

  // ── Smart Naming ──

  static String generateOutputName(String baseName, String toolName) {
    final now = DateTime.now();
    final timestamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final cleanBase = baseName.replaceAll(RegExp(r'\.pdf$'), '');
    return '${cleanBase}_${toolName}_$timestamp.pdf';
  }

  static String generateBatchName(String toolName, int index) {
    return '${toolName}_${index.toString().padLeft(3, '0')}.pdf';
  }

  // ── Settings ──

  static bool get isDarkMode => _settings.get('darkMode', defaultValue: false);
  static Future<void> setDarkMode(bool v) => _settings.put('darkMode', v);

  static bool get kenBurnsEnabled =>
      _settings.get('kenBurns', defaultValue: true);
  static Future<void> setKenBurns(bool v) => _settings.put('kenBurns', v);

  static String get defaultAspectRatio =>
      _settings.get('aspectRatio', defaultValue: '9:16');
  static Future<void> setDefaultAspectRatio(String v) =>
      _settings.put('aspectRatio', v);

  static bool get darkReadingMode =>
      _settings.get('darkReadingMode', defaultValue: false);
  static Future<void> setDarkReadingMode(bool v) =>
      _settings.put('darkReadingMode', v);

  static bool get showPageLabels =>
      _settings.get('showPageLabels', defaultValue: false);
  static Future<void> setShowPageLabels(bool v) =>
      _settings.put('showPageLabels', v);

  static String get defaultExportFormat =>
      _settings.get('defaultExportFormat', defaultValue: 'json');
  static Future<void> setDefaultExportFormat(String v) =>
      _settings.put('defaultExportFormat', v);
}
