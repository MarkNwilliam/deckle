import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Creates a simple test PDF with [pageCount] blank pages.
/// Returns the path to the temporary file.
Future<String> createTestPdf({
  int pageCount = 3,
  String fileName = 'test.pdf',
}) async {
  final doc = PdfDocument();
  doc.pages.removeAt(0);
  for (var i = 0; i < pageCount; i++) {
    final page = doc.pages.add();
    page.graphics.drawString(
      'Page ${i + 1}',
      PdfStandardFont(PdfFontFamily.helvetica, 12),
      bounds: Rect.fromLTWH(20, 20, 200, 30),
    );
  }
  final bytes = await doc.save();
  doc.dispose();

  final dir = Directory.systemTemp.createTempSync('deckle_test_');
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

/// Creates a test PDF with rotated pages.
Future<String> createTestPdfWithRotation({
  String fileName = 'test_rotated.pdf',
}) async {
  final doc = PdfDocument();
  doc.pages.removeAt(0);
  for (var i = 0; i < 3; i++) {
    final page = doc.pages.add();
    page.rotation = i == 1
        ? PdfPageRotateAngle.rotateAngle90
        : PdfPageRotateAngle.rotateAngle0;
    page.graphics.drawString(
      'Page ${i + 1}',
      PdfStandardFont(PdfFontFamily.helvetica, 12),
      bounds: Rect.fromLTWH(20, 20, 200, 30),
    );
  }
  final bytes = await doc.save();
  doc.dispose();

  final dir = Directory.systemTemp.createTempSync('deckle_test_');
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
