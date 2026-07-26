import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToTxtService {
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
    for (var i = 0; i < doc.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      if (text.isNotEmpty) {
        buffer.writeln('--- Page ${i + 1} ---');
        buffer.writeln(text);
        buffer.writeln();
      }
    }
    doc.dispose();

    final textBytes = buffer.toString().codeUnits;
    return _writeOutput(
      outputName ?? 'text_${DateTime.now().millisecondsSinceEpoch}.txt',
      textBytes,
    );
  }
}
