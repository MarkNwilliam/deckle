import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/pdf_document.dart';
import '../services/pdf_service.dart';
import '../services/storage_service.dart';

class PdfProvider extends ChangeNotifier {
  DecklePdfDocument? _current;
  List<PdfPageInfo> _pages = [];
  bool _loading = false;
  String? _error;

  DecklePdfDocument? get current => _current;
  List<PdfPageInfo> get pages => _pages;
  bool get loading => _loading;
  String? get error => _error;
  List<PdfPageInfo> get selectedPages =>
      _pages.where((p) => p.selected).toList();

  Future<void> openFile(String path) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final name = path.split('/').last;
      final count = await PdfService.pageCount(path);
      _current = DecklePdfDocument(
        filePath: path,
        fileName: name,
        pageCount: count,
      );
      _pages = List.generate(
        count,
        (i) => PdfPageInfo(index: i, width: 595, height: 842),
      );
      await StorageService.addRecent(_current!);
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  void togglePage(int index) {
    _pages[index].selected = !_pages[index].selected;
    notifyListeners();
  }

  void selectAll() {
    for (final p in _pages) {
      p.selected = true;
    }
    notifyListeners();
  }

  void deselectAll() {
    for (final p in _pages) {
      p.selected = false;
    }
    notifyListeners();
  }

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex--;
    final item = _pages.removeAt(oldIndex);
    _pages.insert(newIndex, item);
    // Re-index
    for (var i = 0; i < _pages.length; i++) {
      _pages[i] = PdfPageInfo(
        index: i,
        width: _pages[i].width,
        height: _pages[i].height,
        selected: _pages[i].selected,
      );
    }
    notifyListeners();
  }

  void reorderPages(List<int> newOrder) {
    final reordered = newOrder.map((i) => _pages[i]).toList();
    _pages = reordered;
    for (var i = 0; i < _pages.length; i++) {
      _pages[i] = PdfPageInfo(
        index: i,
        width: _pages[i].width,
        height: _pages[i].height,
        selected: _pages[i].selected,
      );
    }
    notifyListeners();
  }

  Future<File?> applyReorder(String path) async {
    final order = _pages.map((p) => p.index).toList();
    final result = await PdfService.reorderPages(path, newOrder: order);
    return result;
  }

  void clear() {
    _current = null;
    _pages = [];
    _error = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_current != null) {
      await openFile(_current!.filePath);
    }
  }
}
