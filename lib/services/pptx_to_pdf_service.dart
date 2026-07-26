import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PptxToPdfService {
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

    final slideFiles = archive.files
        .where((f) => RegExp(r'ppt/slides/slide\d+\.xml$').hasMatch(f.name))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    if (slideFiles.isEmpty) throw Exception('No slides found in PPTX');

    final doc = PdfDocument();
    doc.pages.removeAt(0);

    final titleFont = PdfStandardFont(
      PdfFontFamily.helvetica,
      24,
      style: PdfFontStyle.bold,
    );
    final bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 12);
    const margin = 50.0;

    for (final slideFile in slideFiles) {
      final xml = utf8.decode(slideFile.content as List<int>);
      final textBlocks = _extractText(xml);

      final page = doc.pages.add();
      final g = page.graphics;
      double y = margin;

      final slideName = p.basename(slideFile.name).replaceAll('.xml', '');
      g.drawString(
        slideName,
        titleFont,
        bounds: Rect.fromLTWH(
          margin,
          y,
          page.size.width - 2 * margin,
          30,
        ),
      );
      y += 36;

      for (final text in textBlocks) {
        if (y + 16 > page.size.height - margin) break;
        g.drawString(
          text,
          bodyFont,
          bounds: Rect.fromLTWH(
            margin,
            y,
            page.size.width - 2 * margin,
            14,
          ),
        );
        y += 18;
      }
    }

    final bytes = await doc.save();
    doc.dispose();

    final name = outputName ??
        '${p.basename(path).replaceAll('.pptx', '')}_converted.pdf';
    return _writeOutput(name, bytes);
  }

  static List<String> _extractText(String xml) {
    final texts = <String>[];
    final textRegex = RegExp(r'<a:t>([\s\S]*?)</a:t>', caseSensitive: false);
    for (final m in textRegex.allMatches(xml)) {
      final text = m.group(1)!
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&apos;', "'")
          .trim();
      if (text.isNotEmpty) texts.add(text);
    }
    return texts;
  }
}
