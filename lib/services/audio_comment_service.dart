import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AudioCommentService {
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

  /// Create a PDF page with text annotations marking where audio comments
  /// should be placed, along with a JSON manifest mapping page numbers to
  /// audio file paths.
  static Future<File> create({
    required List<String> audioPaths,
    required List<int> pageNumbers,
    String? outputName,
    String? title,
  }) async {
    if (audioPaths.length != pageNumbers.length) {
      throw ArgumentError('audioPaths and pageNumbers must have the same length');
    }

    final doc = PdfDocument();
    doc.pages.removeAt(0);

    final font = PdfStandardFont(PdfFontFamily.helvetica, 12);
    final titleFont = PdfStandardFont(PdfFontFamily.helvetica, 16, style: PdfFontStyle.bold);
    final smallFont = PdfStandardFont(PdfFontFamily.helvetica, 9);

    // Title page
    final titlePage = doc.pages.add();
    final tg = titlePage.graphics;
    tg.drawString(title ?? 'Audio Comments', titleFont,
        bounds: const Rect.fromLTWH(40, 40, 515, 30));
    tg.drawString('Created: ${DateTime.now().toString()}', smallFont,
        bounds: const Rect.fromLTWH(40, 80, 515, 20));
    tg.drawString('${audioPaths.length} audio annotation(s) attached', smallFont,
        bounds: const Rect.fromLTWH(40, 100, 515, 20));

    // Add comment entries
    double y = 140;
    for (var i = 0; i < audioPaths.length; i++) {
      if (y > titlePage.size.height - 60) {
        y = 40;
        doc.pages.add();
      }
      final page = doc.pages[doc.pages.count - 1];
      final g = page.graphics;

      // Draw a note icon
      g.drawRectangle(
        pen: PdfPen(PdfColor(180, 140, 60)),
        bounds: Rect.fromLTWH(40, y, 20, 20),
      );
      g.drawString(
        'Audio ${i + 1} → Page ${pageNumbers[i]}',
        font,
        bounds: Rect.fromLTWH(70, y, 400, 20),
      );
      g.drawString(
        p.basename(audioPaths[i]),
        smallFont,
        bounds: Rect.fromLTWH(70, y + 18, 400, 16),
      );
      y += 40;
    }

    final bytes = await doc.save();
    doc.dispose();

    // Save manifest JSON
    final manifest = {
      'title': title ?? 'Audio Comments',
      'created': DateTime.now().toIso8601String(),
      'comments': <Map<String, dynamic>>[
        for (var i = 0; i < audioPaths.length; i++)
          {
            'page': pageNumbers[i],
            'audioFile': audioPaths[i],
            'audioFileName': p.basename(audioPaths[i]),
          }
      ],
    };
    await _writeOutput(
      '${p.basenameWithoutExtension(outputName ?? "audio_comments")}_manifest.json',
      utf8.encode(jsonEncode(manifest)),
    );

    return _writeOutput(
      outputName ?? 'audio_comments_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}
