import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfPortfolioService {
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

  /// Create a portfolio PDF: cover page + all document pages with bookmarks.
  static Future<File> create({
    required List<String> paths,
    String? outputName,
    String? portfolioTitle,
  }) async {
    final result = PdfDocument();
    result.pages.removeAt(0);

    final titleFont = PdfStandardFont(PdfFontFamily.helvetica, 28, style: PdfFontStyle.bold);
    final subtitleFont = PdfStandardFont(PdfFontFamily.helvetica, 14);
    final bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 11);

    // Cover page
    final cover = result.pages.add();
    final cg = cover.graphics;
    cg.drawString(portfolioTitle ?? 'Document Portfolio', titleFont,
        bounds: Rect.fromLTWH(40, cover.size.height / 2 - 60, cover.size.width - 80, 40),
        format: PdfStringFormat(alignment: PdfTextAlignment.center));
    cg.drawString('${paths.length} document(s)', subtitleFont,
        bounds: Rect.fromLTWH(40, cover.size.height / 2, cover.size.width - 80, 20),
        format: PdfStringFormat(alignment: PdfTextAlignment.center));
    cg.drawString('Created: ${DateTime.now().toString().substring(0, 10)}', bodyFont,
        bounds: Rect.fromLTWH(40, cover.size.height / 2 + 30, cover.size.width - 80, 20),
        format: PdfStringFormat(alignment: PdfTextAlignment.center));

    // Add bookmark for cover
    result.bookmarks.add('Portfolio Cover');

    // Append each document's pages
    for (final path in paths) {
      final srcBytes = await File(path).readAsBytes();
      final srcDoc = PdfDocument(inputBytes: srcBytes);

      // Create bookmark for this document
      final docName = p.basenameWithoutExtension(path);
      result.bookmarks.add(docName);

      for (var i = 0; i < srcDoc.pages.count; i++) {
        final template = srcDoc.pages[i].createTemplate();
        final newPage = result.pages.add();
        newPage.graphics.drawPdfTemplate(
          template,
          Offset.zero,
          Size(newPage.size.width, newPage.size.height),
        );
      }

      srcDoc.dispose();
    }

    final bytes = await result.save();
    result.dispose();
    return _writeOutput(
      outputName ?? 'portfolio_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}
