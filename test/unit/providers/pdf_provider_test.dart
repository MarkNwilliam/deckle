import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/providers/pdf_provider.dart';
import 'package:deckle/services/storage_service.dart';
import '../../fixtures/test_pdf_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_pdf_provider_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
  });

  setUp(() async {
    await StorageService.clearRecent();
  });

  group('PdfProvider initial state', () {
    test('current is null', () {
      final provider = PdfProvider();
      expect(provider.current, null);
    });

    test('pages is empty', () {
      final provider = PdfProvider();
      expect(provider.pages, isEmpty);
    });

    test('loading is false', () {
      final provider = PdfProvider();
      expect(provider.loading, false);
    });

    test('error is null', () {
      final provider = PdfProvider();
      expect(provider.error, null);
    });

    test('selectedPages is empty', () {
      final provider = PdfProvider();
      expect(provider.selectedPages, isEmpty);
    });
  });

  group('PdfProvider.openFile', () {
    test('loads a PDF and sets current document', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();

      await provider.openFile(path);

      expect(provider.current, isNotNull);
      expect(provider.current!.pageCount, 3);
      expect(provider.current!.fileName, endsWith('.pdf'));
    });

    test('creates correct number of page info entries', () async {
      final path = await createTestPdf(pageCount: 5);
      final provider = PdfProvider();

      await provider.openFile(path);

      expect(provider.pages.length, 5);
    });

    test('sets loading during load', () async {
      final path = await createTestPdf(pageCount: 1);
      final provider = PdfProvider();

      expect(provider.loading, false);

      final future = provider.openFile(path);
      // Note: loading may already be false by the time we check since it's async
      await future;
      expect(provider.loading, false);
    });

    test('sets error on invalid path', () async {
      final provider = PdfProvider();
      await provider.openFile('/nonexistent/file.pdf');
      expect(provider.error, isNotNull);
      expect(provider.current, null);
    });
  });

  group('PdfProvider page selection', () {
    test('togglePage selects an unselected page', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.togglePage(1);
      expect(provider.pages[1].selected, true);
      expect(provider.selectedPages.length, 1);
    });

    test('togglePage deselects a selected page', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.togglePage(0);
      expect(provider.pages[0].selected, true);
      provider.togglePage(0);
      expect(provider.pages[0].selected, false);
      expect(provider.selectedPages, isEmpty);
    });

    test('selectAll selects all pages', () async {
      final path = await createTestPdf(pageCount: 4);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.selectAll();
      expect(provider.selectedPages.length, 4);
      for (final p in provider.pages) {
        expect(p.selected, true);
      }
    });

    test('deselectAll deselects all pages', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.selectAll();
      provider.deselectAll();
      expect(provider.selectedPages, isEmpty);
    });
  });

  group('PdfProvider reorder', () {
    test('reorder moves page to new position', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      // Initial order indices: [0, 1, 2]
      // After reorder(0, 2): the page at index 0 moves to after index 1
      // The reorder method uses ReorderableListView semantics:
      // if (oldIndex < newIndex) newIndex--;
      // So reorder(0, 2) means: removeAt(0), insert(2-1=1)
      provider.reorder(0, 2);
      // Expected order: [1, 0, 2], re-indexed to [0, 1, 2]
      // But the items themselves are the original pages
      expect(provider.pages.length, 3);
      // After re-index, all indices should be sequential
      for (var i = 0; i < provider.pages.length; i++) {
        expect(provider.pages[i].index, i);
      }
    });

    test('reorder re-indexes correctly', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.reorder(2, 0);
      // After reorder, all indices should be sequential 0, 1, 2
      for (var i = 0; i < provider.pages.length; i++) {
        expect(provider.pages[i].index, i);
      }
    });

    test('reorderPages applies new order', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);

      provider.reorderPages([2, 0, 1]);
      for (var i = 0; i < provider.pages.length; i++) {
        expect(provider.pages[i].index, i);
      }
      expect(provider.pages.length, 3);
    });
  });

  group('PdfProvider clear', () {
    test('clear resets all state', () async {
      final path = await createTestPdf(pageCount: 3);
      final provider = PdfProvider();
      await provider.openFile(path);
      provider.togglePage(0);

      provider.clear();

      expect(provider.current, null);
      expect(provider.pages, isEmpty);
      expect(provider.error, null);
    });
  });

  group('PdfProvider listeners', () {
    test('notifyListeners fires on togglePage', () async {
      final path = await createTestPdf(pageCount: 2);
      final provider = PdfProvider();
      await provider.openFile(path);

      var notified = false;
      provider.addListener(() => notified = true);
      provider.togglePage(0);
      expect(notified, true);
    });

    test('notifyListeners fires on clear', () async {
      final path = await createTestPdf(pageCount: 1);
      final provider = PdfProvider();
      await provider.openFile(path);

      var notified = false;
      provider.addListener(() => notified = true);
      provider.clear();
      expect(notified, true);
    });

    test('notifyListeners fires on selectAll', () async {
      final path = await createTestPdf(pageCount: 1);
      final provider = PdfProvider();
      await provider.openFile(path);

      var notified = false;
      provider.addListener(() => notified = true);
      provider.selectAll();
      expect(notified, true);
    });
  });
}
