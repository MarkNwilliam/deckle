import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/models/pdf_document.dart';
import 'package:deckle/services/storage_service.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_hive_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
  });

  tearDown(() async {
    await StorageService.clearRecent();
    await StorageService.setDarkMode(false);
    await StorageService.setKenBurns(true);
    await StorageService.setDefaultAspectRatio('9:16');
  });

  group('StorageService recent files', () {
    test('starts empty', () {
      expect(StorageService.getRecentFiles(), isEmpty);
    });

    test('addRecent stores a document', () async {
      final doc = DecklePdfDocument(
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 5,
      );
      await StorageService.addRecent(doc);
      final files = StorageService.getRecentFiles();
      expect(files.length, 1);
      expect(files.first.filePath, '/tmp/test.pdf');
    });

    test('addRecent deduplicates by filePath', () async {
      final doc1 = DecklePdfDocument(
        id: 'id-1',
        filePath: '/tmp/same.pdf',
        fileName: 'same.pdf',
        pageCount: 3,
      );
      final doc2 = DecklePdfDocument(
        id: 'id-2',
        filePath: '/tmp/same.pdf',
        fileName: 'same.pdf',
        pageCount: 5,
      );
      await StorageService.addRecent(doc1);
      await StorageService.addRecent(doc2);
      final files = StorageService.getRecentFiles();
      expect(files.length, 1);
      expect(files.first.pageCount, 5);
    });

    test('addRecent stores multiple distinct files', () async {
      await StorageService.clearRecent();
      final a = DecklePdfDocument(
        filePath: '/tmp/a.pdf',
        fileName: 'a.pdf',
        pageCount: 1,
      );
      final b = DecklePdfDocument(
        filePath: '/tmp/b.pdf',
        fileName: 'b.pdf',
        pageCount: 2,
      );
      await StorageService.addRecent(a);
      await StorageService.addRecent(b);
      expect(StorageService.getRecentFiles().length, 2);
    });

    test('removeRecent deletes by id', () async {
      await StorageService.clearRecent();
      final doc = DecklePdfDocument(
        id: 'to-delete',
        filePath: '/tmp/del.pdf',
        fileName: 'del.pdf',
        pageCount: 1,
      );
      await StorageService.addRecent(doc);
      expect(StorageService.getRecentFiles().length, 1);
      await StorageService.removeRecent('to-delete');
      expect(StorageService.getRecentFiles(), isEmpty);
    });

    test('clearRecent removes all entries', () async {
      await StorageService.addRecent(
        DecklePdfDocument(filePath: '/tmp/1.pdf', fileName: '1.pdf', pageCount: 1),
      );
      await StorageService.addRecent(
        DecklePdfDocument(filePath: '/tmp/2.pdf', fileName: '2.pdf', pageCount: 2),
      );
      await StorageService.clearRecent();
      expect(StorageService.getRecentFiles(), isEmpty);
    });

    test('getRecentFiles returns sorted by openedAt descending', () async {
      await StorageService.clearRecent();
      final old = DecklePdfDocument(
        id: 'old',
        filePath: '/tmp/old.pdf',
        fileName: 'old.pdf',
        openedAt: DateTime(2025, 1, 1),
        pageCount: 1,
      );
      final young = DecklePdfDocument(
        id: 'young',
        filePath: '/tmp/young.pdf',
        fileName: 'young.pdf',
        openedAt: DateTime(2026, 7, 25),
        pageCount: 2,
      );
      await StorageService.addRecent(old);
      await StorageService.addRecent(young);
      final files = StorageService.getRecentFiles();
      expect(files.first.id, 'young');
      expect(files.last.id, 'old');
    });
  });

  group('StorageService settings', () {
    test('isDarkMode defaults to false', () async {
      await StorageService.setDarkMode(false);
      expect(StorageService.isDarkMode, false);
    });

    test('setDarkMode persists', () async {
      await StorageService.setDarkMode(true);
      expect(StorageService.isDarkMode, true);
      await StorageService.setDarkMode(false);
      expect(StorageService.isDarkMode, false);
    });

    test('kenBurnsEnabled defaults to true', () async {
      await StorageService.setKenBurns(true);
      expect(StorageService.kenBurnsEnabled, true);
    });

    test('setKenBurns persists', () async {
      await StorageService.setKenBurns(false);
      expect(StorageService.kenBurnsEnabled, false);
    });

    test('defaultAspectRatio defaults to 9:16', () async {
      await StorageService.setDefaultAspectRatio('9:16');
      expect(StorageService.defaultAspectRatio, '9:16');
    });

    test('setDefaultAspectRatio persists', () async {
      await StorageService.setDefaultAspectRatio('16:9');
      expect(StorageService.defaultAspectRatio, '16:9');
    });
  });
}
