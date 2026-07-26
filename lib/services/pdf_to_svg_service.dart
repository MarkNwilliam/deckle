import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToSvgService {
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

  /// Export each PDF page as an SVG file.
  /// Since syncfusion can't render to SVG directly, we extract text and create
  /// an SVG with text elements positioned approximately.
  static Future<List<File>> exportPages(
    String path, {
    String? outputPrefix,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);
    final extractor = PdfTextExtractor(doc);
    final files = <File>[];
    final prefix = outputPrefix ?? 'page';

    for (var i = 0; i < doc.pages.count; i++) {
      final page = doc.pages[i];
      final w = page.size.width;
      final h = page.size.height;
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);

      final svg = _buildSvgPage(text, w, h, i + 1);
      files.add(await _writeOutput(
        '${prefix}_${i + 1}.svg',
        svg.codeUnits,
      ));
    }

    doc.dispose();
    return files;
  }

  static String _buildSvgPage(String text, double w, double h, int pageNum) {
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$h" viewBox="0 0 $w $h">')
      ..writeln('  <rect width="$w" height="$h" fill="white"/>')
      ..writeln('  <style>text { font-family: Helvetica, Arial, sans-serif; font-size: 11px; fill: #333; }</style>');

    var y = 20.0;
    for (final line in lines) {
      if (y > h - 20) break;
      // Escape XML special chars
      final escaped = line
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;')
          .replaceAll('"', '&quot;');
      buffer.writeln('  <text x="20" y="$y">$escaped</text>');
      y += 14;
    }

    buffer.writeln('  <text x="20" y="${h - 10}" font-size="8" fill="#999">Page $pageNum</text>');
    buffer.writeln('</svg>');
    return buffer.toString();
  }
}
