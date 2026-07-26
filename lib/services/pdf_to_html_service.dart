import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToHtmlService {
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
    final doc = PdfDocument(inputBytes: srcBytes);
    final extractor = PdfTextExtractor(doc);

    final buffer = StringBuffer();
    buffer.writeln('<!DOCTYPE html>');
    buffer.writeln('<html lang="en">');
    buffer.writeln('<head>');
    buffer.writeln('<meta charset="UTF-8">');
    buffer.writeln('<meta name="viewport" content="width=device-width, initial-scale=1.0">');
    buffer.writeln('<title>${p.basename(path).replaceAll('.pdf', '')}</title>');
    buffer.writeln('<style>');
    buffer.writeln('body { font-family: Georgia, serif; max-width: 800px; margin: 0 auto; padding: 20px; line-height: 1.6; color: #333; }');
    buffer.writeln('h1 { color: #2c3e50; border-bottom: 2px solid #3498db; padding-bottom: 10px; }');
    buffer.writeln('h2 { color: #34495e; margin-top: 30px; }');
    buffer.writeln('.page { margin-bottom: 40px; padding-bottom: 20px; border-bottom: 1px solid #eee; }');
    buffer.writeln('.page-num { color: #999; font-size: 0.9em; }');
    buffer.writeln('pre { background: #f5f5f5; padding: 15px; border-radius: 5px; overflow-x: auto; }');
    buffer.writeln('</style>');
    buffer.writeln('</head>');
    buffer.writeln('<body>');
    buffer.writeln('<h1>${_esc(p.basename(path).replaceAll('.pdf', ''))}</h1>');

    for (var i = 0; i < doc.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      if (text.trim().isEmpty) continue;

      buffer.writeln('<div class="page">');
      buffer.writeln('<span class="page-num">Page ${i + 1}</span>');

      for (final line in text.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isNotEmpty) {
          buffer.writeln('<p>${_esc(trimmed)}</p>');
        }
      }

      buffer.writeln('</div>');
    }

    buffer.writeln('</body>');
    buffer.writeln('</html>');

    doc.dispose();

    final name = outputName ?? '${p.basename(path).replaceAll('.pdf', '')}.html';
    return _writeOutput(name, buffer.toString().codeUnits);
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
