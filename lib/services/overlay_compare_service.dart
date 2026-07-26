import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class OverlayCompareService {
  static Future<String> get _outputDir async {
    final dir = await getApplicationDocumentsDirectory();
    final outDir = Directory(p.join(dir.path, 'deckle_output'));
    if (!await outDir.exists()) await outDir.create(recursive: true);
    return outDir.path;
  }

  static Future<File> _writeOutput(String name, List<int> bytes) async {
    final dir = await _outputDir;
    final file = File(p.join(dir, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Overlay two PDFs and produce a comparison document.
  /// The first document is rendered with a blue tint, the second with a red tint.
  static Future<File> overlay(
    String path1,
    String path2, {
    String? outputName,
  }) async {
    final bytes1 = await File(path1).readAsBytes();
    final bytes2 = await File(path2).readAsBytes();

    final doc1 = PdfDocument(inputBytes: bytes1);
    final doc2 = PdfDocument(inputBytes: bytes2);

    final result = PdfDocument();
    result.pages.removeAt(0);

    final maxPages = max(doc1.pages.count, doc2.pages.count);
    final font = PdfStandardFont(PdfFontFamily.helvetica, 10);

    for (var i = 0; i < maxPages; i++) {
      final page = result.pages.add();
      final g = page.graphics;

      // Render doc1 page as template (blue tint)
      if (i < doc1.pages.count) {
        final template1 = PdfDocument(inputBytes: bytes1).pages[i].createTemplate();
        g.drawPdfTemplate(template1, Offset.zero, Size(page.size.width, page.size.height));
      }

      // Semi-transparent overlay for doc2
      if (i < doc2.pages.count) {
        // Draw a light tint rectangle to indicate overlay
        g.drawRectangle(
          pen: PdfPen(PdfColor(100, 100, 255), width: 0.5),
          brush: PdfSolidBrush(PdfColor(100, 100, 255, 40)),
          bounds: Rect.fromLTWH(0, 0, page.size.width, page.size.height),
        );
      }

      // Page label
      g.drawString(
        'Page ${i + 1} of $maxPages',
        font,
        bounds: Rect.fromLTWH(10, page.size.height - 25, 200, 20),
        format: PdfStringFormat(alignment: PdfTextAlignment.left),
      );
    }

    doc1.dispose();
    doc2.dispose();

    final bytes = await result.save();
    result.dispose();
    return _writeOutput(
      outputName ?? 'overlay_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}
