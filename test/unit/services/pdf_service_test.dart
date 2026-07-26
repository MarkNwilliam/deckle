import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:deckle/services/pdf_service.dart';
import '../../fixtures/test_pdf_helper.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Mock path_provider for PdfService output directory
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (methodCall) async {
        if (methodCall.method == 'getApplicationDocumentsDirectory') {
          final dir = Directory.systemTemp.createTempSync('deckle_pdf_output_');
          return dir.path;
        }
        return null;
      },
    );
  });

  group('PdfService.pageCount', () {
    test('returns correct page count for 3-page PDF', () async {
      final path = await createTestPdf(pageCount: 3);
      final count = await PdfService.pageCount(path);
      expect(count, 3);
    });

    test('returns 1 for single-page PDF', () async {
      final path = await createTestPdf(pageCount: 1);
      final count = await PdfService.pageCount(path);
      expect(count, 1);
    });

    test('returns 10 for 10-page PDF', () async {
      final path = await createTestPdf(pageCount: 10);
      final count = await PdfService.pageCount(path);
      expect(count, 10);
    });
  });

  group('PdfService.merge', () {
    test('throws ArgumentError on empty list', () async {
      expect(
        () => PdfService.merge([]),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('single file returns copy of original', () async {
      final path = await createTestPdf(pageCount: 2, fileName: 'single.pdf');
      final result = await PdfService.merge([path]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 2);
    });

    test('merges two PDFs correctly', () async {
      final a = await createTestPdf(pageCount: 2, fileName: 'a.pdf');
      final b = await createTestPdf(pageCount: 3, fileName: 'b.pdf');
      final result = await PdfService.merge([a, b]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 5);
    });

    test('merges three PDFs correctly', () async {
      final a = await createTestPdf(pageCount: 1);
      final b = await createTestPdf(pageCount: 2);
      final c = await createTestPdf(pageCount: 4);
      final result = await PdfService.merge([a, b, c]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 7);
    });

    test('output file exists on disk', () async {
      final a = await createTestPdf(pageCount: 1);
      final b = await createTestPdf(pageCount: 1);
      final result = await PdfService.merge([a, b]);
      expect(await result.exists(), true);
    });

    test('custom outputName is used', () async {
      final a = await createTestPdf(pageCount: 1);
      final b = await createTestPdf(pageCount: 1);
      final result = await PdfService.merge([a, b], outputName: 'custom.pdf');
      expect(result.path.endsWith('custom.pdf'), true);
    });
  });

  group('PdfService.split', () {
    test('extracts single page from 5-page PDF', () async {
      final path = await createTestPdf(pageCount: 5);
      final result = await PdfService.split(path, pageNumbers: [3]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 1);
    });

    test('extracts multiple pages', () async {
      final path = await createTestPdf(pageCount: 5);
      final result = await PdfService.split(path, pageNumbers: [1, 3, 5]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });

    test('ignores out-of-range page numbers', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.split(path, pageNumbers: [1, 5, 10]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 1);
    });

    test('empty page list results in minimal PDF', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.split(path, pageNumbers: []);
      expect(await result.exists(), true);
    });
  });

  group('PdfService.deletePages', () {
    test('deletes one page from 3-page PDF', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.deletePages(path, pageNumbers: [2]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 2);
    });

    test('deletes multiple pages', () async {
      final path = await createTestPdf(pageCount: 5);
      final result = await PdfService.deletePages(path, pageNumbers: [1, 3, 5]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 2);
    });

    test('deleting all pages results in minimal PDF', () async {
      final path = await createTestPdf(pageCount: 2);
      final result = await PdfService.deletePages(path, pageNumbers: [1, 2]);
      expect(await result.exists(), true);
    });

    test('ignores invalid page numbers', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.deletePages(path, pageNumbers: [99]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });
  });

  group('PdfService.rotatePages', () {
    test('rotates page to 90 degrees', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.rotatePages(
        path,
        pageNumbers: [2],
        angle: PdfPageRotateAngle.rotateAngle90,
      );
      expect(await result.exists(), true);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });

    test('rotates multiple pages to 180 degrees', () async {
      final path = await createTestPdf(pageCount: 4);
      final result = await PdfService.rotatePages(
        path,
        pageNumbers: [1, 3],
        angle: PdfPageRotateAngle.rotateAngle180,
      );
      expect(await result.exists(), true);
    });

    test('rotates to 270 degrees', () async {
      final path = await createTestPdf(pageCount: 2);
      final result = await PdfService.rotatePages(
        path,
        pageNumbers: [1],
        angle: PdfPageRotateAngle.rotateAngle270,
      );
      expect(await result.exists(), true);
    });
  });

  group('PdfService.reorderPages', () {
    test('reverses page order', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.reorderPages(path, newOrder: [2, 1, 0]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });

    test('keeps same order', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.reorderPages(path, newOrder: [0, 1, 2]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });

    test('duplicates a page', () async {
      final path = await createTestPdf(pageCount: 3);
      final result =
          await PdfService.reorderPages(path, newOrder: [0, 0, 1, 2, 2]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 5);
    });

    test('out-of-range indices are skipped', () async {
      final path = await createTestPdf(pageCount: 2);
      final result =
          await PdfService.reorderPages(path, newOrder: [0, 99, 1]);
      final count = await PdfService.pageCount(result.path);
      expect(count, 2);
    });
  });

  group('PdfService.addPageNumbers', () {
    test('adds page numbers in all positions', () async {
      for (final pos in PageNumberPosition.values) {
        final path = await createTestPdf(pageCount: 2);
        final result = await PdfService.addPageNumbers(path, position: pos);
        expect(await result.exists(), true);
        final count = await PdfService.pageCount(result.path);
        expect(count, 2);
      }
    });
  });

  group('PdfService.addWatermark', () {
    test('adds watermark to all pages', () async {
      final path = await createTestPdf(pageCount: 3);
      final result =
          await PdfService.addWatermark(path, text: 'CONFIDENTIAL');
      expect(await result.exists(), true);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });

    test('watermark output is valid PDF', () async {
      final path = await createTestPdf(pageCount: 2);
      final result = await PdfService.addWatermark(path, text: 'SECRET');
      final count = await PdfService.pageCount(result.path);
      expect(count, 2);
    });
  });

  group('PdfService.updateMetadata', () {
    test('sets title and author', () async {
      final path = await createTestPdf(pageCount: 1);
      final result = await PdfService.updateMetadata(path,
          title: 'My Report', author: 'Jane Doe');
      final bytes = await result.readAsBytes();
      final doc = PdfDocument(inputBytes: bytes);
      expect(doc.documentInformation.title, 'My Report');
      expect(doc.documentInformation.author, 'Jane Doe');
      doc.dispose();
    });

    test('sets subject and creator', () async {
      final path = await createTestPdf(pageCount: 1);
      final result = await PdfService.updateMetadata(path,
          subject: 'Annual Review', creator: 'Deckle');
      final bytes = await result.readAsBytes();
      final doc = PdfDocument(inputBytes: bytes);
      expect(doc.documentInformation.subject, 'Annual Review');
      expect(doc.documentInformation.creator, 'Deckle');
      doc.dispose();
    });

    test('null fields are not overwritten', () async {
      final path = await createTestPdf(pageCount: 1);
      var result =
          await PdfService.updateMetadata(path, title: 'Original');
      result = await PdfService.updateMetadata(result.path, author: 'Bob');
      final bytes = await result.readAsBytes();
      final doc = PdfDocument(inputBytes: bytes);
      expect(doc.documentInformation.title, 'Original');
      expect(doc.documentInformation.author, 'Bob');
      doc.dispose();
    });
  });

  group('PdfService.cropPage', () {
    test('produces output file for valid page', () async {
      final path = await createTestPdf(pageCount: 2);
      final result = await PdfService.cropPage(path,
          pageNumber: 1, left: 10, top: 20, right: 10, bottom: 20);
      expect(await result.exists(), true);
    });

    test('output is valid PDF', () async {
      final path = await createTestPdf(pageCount: 3);
      final result = await PdfService.cropPage(path,
          pageNumber: 2, left: 0, top: 0, right: 0, bottom: 0);
      final count = await PdfService.pageCount(result.path);
      expect(count, 3);
    });
  });

  group('PageNumberPosition enum', () {
    test('has 4 values', () {
      expect(PageNumberPosition.values.length, 4);
    });
  });
}
