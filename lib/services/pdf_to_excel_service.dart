import 'dart:io';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToExcelService {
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

    final pages = <List<String>>[];
    for (var i = 0; i < doc.pages.count; i++) {
      final extractor = PdfTextExtractor(doc);
      final text = extractor.extractText(
        startPageIndex: i,
        endPageIndex: i,
      );
      pages.add(text.trim().isEmpty ? ['No text found'] : text.split('\n'));
    }
    doc.dispose();

    final archive = Archive();

    _addEntry(archive, '[Content_Types].xml', _contentTypesXml());
    _addEntry(archive, '_rels/.rels', _relsXml());
    _addEntry(archive, 'xl/workbook.xml', _workbookXml(pages.length));
    _addEntry(archive, 'xl/_rels/workbook.xml.rels', _workbookRelsXml(pages.length));
    _addEntry(archive, 'xl/styles.xml', _stylesXml());

    final sharedStrings = <String>[];
    for (final page in pages) {
      for (final line in page) {
        sharedStrings.add(line);
      }
    }
    _addEntry(archive, 'xl/sharedStrings.xml', _sharedStringsXml(sharedStrings));

    for (var i = 0; i < pages.length; i++) {
      _addEntry(
        archive,
        'xl/worksheets/sheet${i + 1}.xml',
        _sheetXml(pages[i], i, sharedStrings),
      );
    }

    final zipBytes = ZipEncoder().encode(archive)!;
    final name = outputName ?? 'table_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    return _writeOutput(name, zipBytes);
  }

  static void _addEntry(Archive archive, String path, String content) {
    archive.addFile(ArchiveFile(path, content.length, utf8.encode(content)));
  }

  static String _xmlEscape(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _contentTypesXml() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
  <Override PartName="/xl/sharedStrings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/>
</Types>''';

  static String _relsXml() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

  static String _workbookXml(int sheetCount) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
          xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>''');
    for (var i = 0; i < sheetCount; i++) {
      sb.write('\n    <sheet name="Page ${i + 1}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    }
    sb.write('\n  </sheets>\n</workbook>');
    return sb.toString();
  }

  static String _workbookRelsXml(int sheetCount) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">''');
    for (var i = 0; i < sheetCount; i++) {
      sb.write('\n  <Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>');
    }
    sb.write('\n  <Relationship Id="rId${sheetCount + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>');
    sb.write('\n  <Relationship Id="rId${sheetCount + 2}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings" Target="sharedStrings.xml"/>');
    sb.write('\n</Relationships>');
    return sb.toString();
  }

  static String _stylesXml() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="1">
    <font><name val="Calibri"/><sz val="11"/></font>
  </fonts>
  <fills count="2">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
  </fills>
  <borders count="1">
    <border><left/><right/><top/><bottom/><diagonal/></border>
  </borders>
  <cellStyleXfs count="1">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>
  </cellStyleXfs>
  <cellXfs count="1">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
  </cellXfs>
</styleSheet>''';

  static String _sharedStringsXml(List<String> strings) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" count="${strings.length}" uniqueCount="${strings.length}">''');
    for (final s in strings) {
      sb.write('\n  <si><t>${_xmlEscape(s)}</t></si>');
    }
    sb.write('\n</sst>');
    return sb.toString();
  }

  static String _sheetXml(List<String> lines, int sheetIndex, List<String> sharedStrings) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData>''');

    var stringOffset = 0;
    for (var i = 0; i < sheetIndex; i++) {
      stringOffset += lines.length;
    }

    for (var row = 0; row < lines.length; row++) {
      final ref = 'A${row + 1}';
      final si = stringOffset + row;
      sb.write('\n    <row r="${row + 1}"><c r="$ref" t="s"><v>$si</v></c></row>');
    }

    sb.write('\n  </sheetData>\n</worksheet>');
    return sb.toString();
  }
}
