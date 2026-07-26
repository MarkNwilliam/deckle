import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ExcelToPdfService {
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

    final sheets = <String, List<List<String>>>{};
    for (final file in archive) {
      final match =
          RegExp(r'xl/worksheets/sheet(\d+)\.xml').firstMatch(file.name);
      if (match != null) {
        final xml = utf8.decode(file.content as List<int>);
        sheets['Sheet ${match.group(1)}'] = _parseSheetXml(xml);
      }
    }

    if (sheets.isEmpty) throw Exception('No sheets found in Excel file');

    List<String> sharedStrings = [];
    try {
      final ssFile = archive.firstWhere((f) => f.name == 'xl/sharedStrings.xml');
      final ssXml = utf8.decode(ssFile.content as List<int>);
      sharedStrings = _parseSharedStrings(ssXml);
    } catch (_) {}

    if (sharedStrings.isNotEmpty) {
      for (final file in archive) {
        final match =
            RegExp(r'xl/worksheets/sheet(\d+)\.xml').firstMatch(file.name);
        if (match != null) {
          final xml = utf8.decode(file.content as List<int>);
          sheets['Sheet ${match.group(1)}'] =
              _parseSheetXml(xml, sharedStrings);
        }
      }
    }

    final doc = PdfDocument();
    doc.pages.removeAt(0);

    final headerFont =
        PdfStandardFont(PdfFontFamily.helvetica, 9, style: PdfFontStyle.bold);
    final titleFont =
        PdfStandardFont(PdfFontFamily.helvetica, 14, style: PdfFontStyle.bold);
    const margin = 30.0;

    for (final entry in sheets.entries) {
      final rows = entry.value;
      if (rows.isEmpty) continue;

      final page = doc.pages.add();
      final g = page.graphics;
      double y = margin;

      g.drawString(entry.key, titleFont,
          bounds:
              Rect.fromLTWH(margin, y, page.size.width - 2 * margin, 20));
      y += 24;

      final colCount =
          rows.fold(0, (max, row) => row.length > max ? row.length : max);
      final colWidth = (page.size.width - 2 * margin) / colCount;

      for (final row in rows) {
        if (y + 16 > page.size.height - margin) {
          doc.pages.add();
          y = margin;
        }

        final currentPage = doc.pages[doc.pages.count - 1];
        for (var col = 0; col < row.length && col < colCount; col++) {
          currentPage.graphics.drawString(
            row[col],
            headerFont,
            bounds: Rect.fromLTWH(
                margin + col * colWidth, y, colWidth - 2, 14),
          );
        }
        y += 16;
      }
    }

    final bytes = await doc.save();
    doc.dispose();

    final name = outputName ??
        '${p.basename(path).replaceAll('.xlsx', '')}_converted.pdf';
    return _writeOutput(name, bytes);
  }

  static List<List<String>> _parseSheetXml(String xml, [List<String>? ss]) {
    final rows = <List<String>>[];
    final rowRegex =
        RegExp(r'<row[^>]*>([\s\S]*?)</row>', caseSensitive: false);
    final cellRegex =
        RegExp(r'<c[^>]*>([\s\S]*?)</c>', caseSensitive: false);
    final vRegex = RegExp(r'<v>([\s\S]*?)</v>', caseSensitive: false);
    final tAttr = RegExp(r't="s"', caseSensitive: false);

    for (final rowMatch in rowRegex.allMatches(xml)) {
      final cells = <String>[];
      for (final cellMatch
          in cellRegex.allMatches(rowMatch.group(1)!)) {
        final cellXml = cellMatch.group(1)!;
        final vMatch = vRegex.firstMatch(cellXml);
        var value = vMatch?.group(1)?.trim() ?? '';

        if (tAttr.hasMatch(cellXml) && ss != null && value.isNotEmpty) {
          final idx = int.tryParse(value);
          if (idx != null && idx < ss.length) value = ss[idx];
        }

        cells.add(value);
      }
      if (cells.isNotEmpty) rows.add(cells);
    }
    return rows;
  }

  static List<String> _parseSharedStrings(String xml) {
    final strings = <String>[];
    final siRegex =
        RegExp(r'<si[^>]*>([\s\S]*?)</si>', caseSensitive: false);
    final tRegex = RegExp(r'<t[^>]*>([\s\S]*?)</t>', caseSensitive: false);

    for (final siMatch in siRegex.allMatches(xml)) {
      final buffer = StringBuffer();
      for (final tMatch in tRegex.allMatches(siMatch.group(1)!)) {
        buffer.write(tMatch.group(1)!);
      }
      strings.add(buffer.toString());
    }
    return strings;
  }
}
