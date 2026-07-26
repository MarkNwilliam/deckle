import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class WordToPdfService {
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

  static Future<File> convert(String path, {String? outputName}) async {
    final srcBytes = await File(path).readAsBytes();
    final archive = ZipDecoder().decodeBytes(srcBytes);

    final docFile = archive.files.firstWhere(
      (f) => f.name == 'word/document.xml',
      orElse: () => throw Exception('Invalid DOCX: word/document.xml not found'),
    );

    final xmlContent = utf8.decode(docFile.content as List<int>);
    final textBlocks = _extractTextFromXml(xmlContent);

    final doc = PdfDocument();
    doc.pages.removeAt(0);

    final font = PdfStandardFont(PdfFontFamily.helvetica, 12);
    final headingFont =
        PdfStandardFont(PdfFontFamily.helvetica, 16, style: PdfFontStyle.bold);
    final margin = 40.0;
    final contentWidth = doc.pages[0].size.width - 2 * margin;
    double y = margin;

    for (final block in textBlocks) {
      final isHeading = block.startsWith('#');
      final text =
          isHeading ? block.replaceFirst(RegExp(r'^#+\s*'), '') : block;
      final currentFont = isHeading ? headingFont : font;
      final size = isHeading ? 16.0 : 12.0;

      if (y + size + 4 > doc.pages[0].size.height - margin) {
        doc.pages.add();
        y = margin;
      }

      final page = doc.pages[doc.pages.count - 1];
      page.graphics.drawString(
        text,
        currentFont,
        bounds: Rect.fromLTWH(margin, y, contentWidth, size + 4),
      );
      y += size + 8;
    }

    final bytes = await doc.save();
    doc.dispose();

    final name = outputName ??
        '${p.basename(path).replaceAll('.docx', '')}_converted.pdf';
    return _writeOutput(name, bytes);
  }

  static List<String> _extractTextFromXml(String xml) {
    final blocks = <String>[];
    final paraRegex =
        RegExp(r'<w:p[^>]*>([\s\S]*?)</w:p>', caseSensitive: false);
    final textRegex =
        RegExp(r'<w:t[^>]*>([\s\S]*?)</w:t>', caseSensitive: false);

    for (final paraMatch in paraRegex.allMatches(xml)) {
      final paraContent = paraMatch.group(1)!;
      final buffer = StringBuffer();
      for (final textMatch in textRegex.allMatches(paraContent)) {
        buffer.write(_decodeXml(textMatch.group(1)!));
      }
      final text = buffer.toString().trim();
      if (text.isNotEmpty) blocks.add(text);
    }

    if (blocks.isEmpty) {
      for (final m in textRegex.allMatches(xml)) {
        final t = _decodeXml(m.group(1)!).trim();
        if (t.isNotEmpty) blocks.add(t);
      }
    }

    return blocks;
  }

  static String _decodeXml(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&#10;', '\n')
      .replaceAll('&#13;', '\r');
}
