import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MarkdownToPdfService {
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

  static Future<File> convert(String markdown, {String? outputName}) async {
    final doc = PdfDocument();
    doc.pages.removeAt(0);

    final lines = markdown.split('\n');
    final pageWidth = doc.pages[0].size.width;
    final margin = 50.0;
    final contentWidth = pageWidth - 2 * margin;
    double y = margin;

    final bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 11);
    final h1Font = PdfStandardFont(PdfFontFamily.helvetica, 24, style: PdfFontStyle.bold);
    final h2Font = PdfStandardFont(PdfFontFamily.helvetica, 20, style: PdfFontStyle.bold);
    final h3Font = PdfStandardFont(PdfFontFamily.helvetica, 16, style: PdfFontStyle.bold);
    final codeFont = PdfStandardFont(PdfFontFamily.courier, 10);

    var inCodeBlock = false;
    final codeBuffer = StringBuffer();

    for (final line in lines) {
      if (line.trimLeft().startsWith('```')) {
        if (inCodeBlock) {
          final codeLines = codeBuffer.toString().split('\n');
          for (final cl in codeLines) {
            if (y + 14 > doc.pages[doc.pages.count - 1].size.height - margin) {
              doc.pages.add();
              y = margin;
            }
            final pg = doc.pages[doc.pages.count - 1];
            pg.graphics.drawRectangle(
              bounds: Rect.fromLTWH(margin - 5, y - 2, contentWidth + 10, 14),
              brush: PdfSolidBrush(PdfColor(240, 240, 240)),
            );
            pg.graphics.drawString(cl, codeFont,
                bounds: Rect.fromLTWH(margin, y, contentWidth, 14));
            y += 14;
          }
          y += 6;
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          inCodeBlock = true;
        }
        continue;
      }
      if (inCodeBlock) {
        codeBuffer.writeln(line);
        continue;
      }

      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        y += 8;
        continue;
      }

      if (trimmed.startsWith('# ')) {
        y += 8;
        if (y + 28 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawString(trimmed.substring(2), h1Font,
            bounds: Rect.fromLTWH(margin, y, contentWidth, 28));
        y += 28;
        continue;
      }
      if (trimmed.startsWith('## ')) {
        y += 6;
        if (y + 24 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawString(trimmed.substring(3), h2Font,
            bounds: Rect.fromLTWH(margin, y, contentWidth, 24));
        y += 24;
        continue;
      }
      if (trimmed.startsWith('### ')) {
        y += 4;
        if (y + 20 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawString(trimmed.substring(4), h3Font,
            bounds: Rect.fromLTWH(margin, y, contentWidth, 20));
        y += 20;
        continue;
      }

      if (trimmed.startsWith('> ')) {
        if (y + 16 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        final pg = doc.pages[doc.pages.count - 1];
        pg.graphics.drawLine(PdfPen(PdfColor(150, 150, 150), width: 2),
            Offset(margin + 5, y), Offset(margin + 5, y + 14));
        pg.graphics.drawString(trimmed.substring(2), bodyFont,
            bounds: Rect.fromLTWH(margin + 15, y, contentWidth - 15, 14));
        y += 16;
        continue;
      }

      if (trimmed == '---' || trimmed == '***') {
        y += 8;
        if (y + 2 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawLine(
            PdfPen(PdfColor(180, 180, 180), width: 0.5),
            Offset(margin, y), Offset(margin + contentWidth, y));
        y += 10;
        continue;
      }

      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        final bullet = trimmed.substring(2);
        if (y + 16 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawString('•  $bullet', bodyFont,
            bounds: Rect.fromLTWH(margin, y, contentWidth, 14));
        y += 16;
        continue;
      }

      final olMatch = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(trimmed);
      if (olMatch != null) {
        if (y + 16 > doc.pages[doc.pages.count - 1].size.height - margin) {
          doc.pages.add();
          y = margin;
        }
        doc.pages[doc.pages.count - 1].graphics.drawString(
            '${olMatch.group(1)}. ${olMatch.group(2)}', bodyFont,
            bounds: Rect.fromLTWH(margin, y, contentWidth, 14));
        y += 16;
        continue;
      }

      var text = trimmed;
      text = text.replaceAll(RegExp(r'\*\*(.+?)\*\*'), r'\1');
      text = text.replaceAll(RegExp(r'\*(.+?)\*'), r'\1');
      text = text.replaceAll(RegExp(r'`(.+?)`'), r'\1');
      text = text.replaceAll(RegExp(r'\[(.+?)\]\(.+?\)'), r'\1');

      if (y + 16 > doc.pages[doc.pages.count - 1].size.height - margin) {
        doc.pages.add();
        y = margin;
      }
      doc.pages[doc.pages.count - 1].graphics.drawString(text, bodyFont,
          bounds: Rect.fromLTWH(margin, y, contentWidth, 14));
      y += 16;
    }

    if (doc.pages.count == 0) doc.pages.add();
    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'markdown_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> convertFile(String mdPath, {String? outputName}) async {
    final md = await File(mdPath).readAsString();
    return convert(md, outputName: outputName);
  }
}
