import 'package:flutter_test/flutter_test.dart';
import 'package:deckle/models/pdf_document.dart';

void main() {
  group('DecklePdfDocument', () {
    test('constructor assigns auto-generated id and openedAt when omitted', () {
      final doc = DecklePdfDocument(
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 5,
      );

      expect(doc.id, isNotEmpty);
      expect(doc.filePath, '/tmp/test.pdf');
      expect(doc.fileName, 'test.pdf');
      expect(doc.pageCount, 5);
      expect(doc.openedAt, isA<DateTime>());
      // openedAt should be very recent (within last 2 seconds)
      expect(
        DateTime.now().difference(doc.openedAt).inSeconds,
        lessThanOrEqualTo(2),
      );
    });

    test('constructor preserves explicit id and openedAt', () {
      final fixedDate = DateTime(2026, 7, 25, 12, 0, 0);
      final doc = DecklePdfDocument(
        id: 'custom-id',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        openedAt: fixedDate,
        pageCount: 10,
      );

      expect(doc.id, 'custom-id');
      expect(doc.openedAt, fixedDate);
    });

    test('toMap round-trips through fromMap', () {
      final fixedDate = DateTime(2026, 1, 15, 10, 30, 0);
      final doc = DecklePdfDocument(
        id: 'abc-123',
        filePath: '/docs/report.pdf',
        fileName: 'report.pdf',
        openedAt: fixedDate,
        pageCount: 42,
      );

      final map = doc.toMap();
      final restored = DecklePdfDocument.fromMap(map);

      expect(restored.id, doc.id);
      expect(restored.filePath, doc.filePath);
      expect(restored.fileName, doc.fileName);
      expect(restored.openedAt, doc.openedAt);
      expect(restored.pageCount, doc.pageCount);
    });

    test('toMap contains expected keys', () {
      final doc = DecklePdfDocument(
        filePath: '/tmp/x.pdf',
        fileName: 'x.pdf',
        pageCount: 1,
      );
      final map = doc.toMap();

      expect(map.keys, containsAll(['id', 'filePath', 'fileName', 'openedAt', 'pageCount']));
    });

    test('fromMap throws on missing keys', () {
      expect(
        () => DecklePdfDocument.fromMap({}),
        throwsA(isA<TypeError>()),
      );
    });

    test('copyWith preserves id and openedAt', () {
      final doc = DecklePdfDocument(
        id: 'keep-me',
        filePath: '/tmp/old.pdf',
        fileName: 'old.pdf',
        openedAt: DateTime(2025, 6, 1),
        pageCount: 3,
      );

      final copied = doc.copyWith(
        filePath: '/tmp/new.pdf',
        fileName: 'new.pdf',
        pageCount: 7,
      );

      expect(copied.id, 'keep-me');
      expect(copied.openedAt, DateTime(2025, 6, 1));
      expect(copied.filePath, '/tmp/new.pdf');
      expect(copied.fileName, 'new.pdf');
      expect(copied.pageCount, 7);
    });

    test('copyWith with no args returns identical values', () {
      final doc = DecklePdfDocument(
        filePath: '/tmp/a.pdf',
        fileName: 'a.pdf',
        pageCount: 1,
      );
      final copied = doc.copyWith();

      expect(copied.filePath, doc.filePath);
      expect(copied.fileName, doc.fileName);
      expect(copied.pageCount, doc.pageCount);
      expect(copied.id, doc.id);
    });
  });

  group('PdfPageInfo', () {
    test('default selected is false', () {
      final info = PdfPageInfo(index: 0, width: 595, height: 842);
      expect(info.selected, false);
    });

    test('selected can be toggled', () {
      final info = PdfPageInfo(index: 0, width: 595, height: 842);
      info.selected = true;
      expect(info.selected, true);
      info.selected = false;
      expect(info.selected, false);
    });

    test('stores dimensions correctly', () {
      final info = PdfPageInfo(index: 5, width: 842, height: 595);
      expect(info.index, 5);
      expect(info.width, 842);
      expect(info.height, 595);
    });
  });
}
