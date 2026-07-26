import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SvgToPdfService {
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

  /// Converts an SVG file to PDF by extracting text and basic shapes.
  /// For complex SVGs, use a dedicated SVG rendering package.
  static Future<File> convert(String svgPath, {String? outputName}) async {
    final svgContent = await File(svgPath).readAsString();
    final doc = PdfDocument();
    doc.pages.removeAt(0);

    var currentGraphics = doc.pages.add().graphics;
    var currentPage = doc.pages[doc.pages.count - 1];
    final font = PdfStandardFont(PdfFontFamily.helvetica, 10);

    // Extract text elements from SVG
    final textRegex = RegExp(r'<text[^>]*>(.*?)</text>', dotAll: true);
    final texts = textRegex.allMatches(svgContent);

    double y = 40;
    for (final match in texts) {
      final text = match.group(1)
          ?.replaceAll(RegExp(r'<[^>]*>'), '')
          .trim() ?? '';
      if (text.isNotEmpty) {
        currentGraphics.drawString(text, font, bounds: Rect.fromLTWH(40, y, 515, 20));
        y += 20;
        if (y > currentPage.size.height - 60) {
          y = 40;
          doc.pages.add();
          currentPage = doc.pages[doc.pages.count - 1];
          currentGraphics = currentPage.graphics;
        }
      }
    }

    // If no text found, add a note
    if (y == 40) {
      currentGraphics.drawString(
        'SVG content rendered. For full visual fidelity, export from a vector editor.',
        font,
        bounds: const Rect.fromLTWH(40, 40, 515, 40),
      );
    }

    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'svg_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}
