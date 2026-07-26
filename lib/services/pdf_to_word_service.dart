import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToWordService {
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

    final pageTexts = <String>[];
    for (var i = 0; i < doc.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      pageTexts.add(text);
    }
    doc.dispose();

    final documentXml = _buildDocumentXml(pageTexts);
    final contentTypesXml = _buildContentTypesXml();
    final relsXml = _buildRelsXml();
    final documentRelsXml = _buildDocumentRelsXml();

    final docxBytes = _buildZip([
      ('[Content_Types].xml', utf8.encode(contentTypesXml)),
      ('_rels/.rels', utf8.encode(relsXml)),
      ('word/document.xml', utf8.encode(documentXml)),
      ('word/_rels/document.xml.rels', utf8.encode(documentRelsXml)),
    ]);

    return _writeOutput(
      outputName ?? 'converted_${DateTime.now().millisecondsSinceEpoch}.docx',
      docxBytes,
    );
  }

  static String _buildDocumentXml(List<String> pageTexts) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buffer.writeln(
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"'
      ' xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
    );
    buffer.writeln('<w:body>');

    for (var i = 0; i < pageTexts.length; i++) {
      final lines = pageTexts[i].split('\n');
      for (final line in lines) {
        buffer.writeln('<w:p><w:r><w:t xml:space="preserve">${_escapeXml(line)}</w:t></w:r></w:p>');
      }
      if (i < pageTexts.length - 1) {
        buffer.writeln(
          '<w:p><w:pPr><w:sectPr>'
          '<w:pgSz w:w="12240" w:h="15840"/>'
          '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440"'
          ' w:header="720" w:footer="720" w:gutter="0"/>'
          '</w:sectPr></w:pPr></w:p>'
        );
      }
    }

    buffer.writeln(
      '<w:sectPr>'
      '<w:pgSz w:w="12240" w:h="15840"/>'
      '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440"'
      ' w:header="720" w:footer="720" w:gutter="0"/>'
      '</w:sectPr>'
    );
    buffer.writeln('</w:body>');
    buffer.writeln('</w:document>');
    return buffer.toString();
  }

  static String _buildContentTypesXml() {
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>';
  }

  static String _buildRelsXml() {
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';
  }

  static String _buildDocumentRelsXml() {
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '</Relationships>';
  }

  static String _escapeXml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static Uint8List _buildZip(List<(String, List<int>)> entries) {
    final buffer = BytesBuilder();
    final centralEntries = <_ZipEntry>[];
    var offset = 0;

    for (final (name, data) in entries) {
      final nameBytes = utf8.encode(name);
      final crc = _crc32(data);

      final header = Uint8List(30 + nameBytes.length);
      header.buffer.asByteData().setUint32(0, 0x04034b50, Endian.little);
      header[4] = 20;
      header.buffer.asByteData().setUint16(6, 0, Endian.little);
      header.buffer.asByteData().setUint16(8, 0, Endian.little);
      header.buffer.asByteData().setUint16(10, 0, Endian.little);
      header.buffer.asByteData().setUint16(12, 0, Endian.little);
      header.buffer.asByteData().setUint16(14, 0, Endian.little);
      header.buffer.asByteData().setUint32(16, crc, Endian.little);
      header.buffer.asByteData().setUint32(20, data.length, Endian.little);
      header.buffer.asByteData().setUint32(24, data.length, Endian.little);
      header.buffer.asByteData().setUint16(28, nameBytes.length, Endian.little);
      header.setRange(30, 30 + nameBytes.length, nameBytes);

      centralEntries.add(_ZipEntry(nameBytes, crc, data.length, offset));
      offset += header.length + data.length;

      buffer.add(header);
      buffer.add(data);
    }

    final centralOffset = offset;
    for (final entry in centralEntries) {
      final rec = Uint8List(46 + entry.name.length);
      rec.buffer.asByteData().setUint32(0, 0x02014b50, Endian.little);
      rec[4] = 20;
      rec[5] = 20;
      rec.buffer.asByteData().setUint16(6, 20, Endian.little);
      rec.buffer.asByteData().setUint16(8, 0, Endian.little);
      rec.buffer.asByteData().setUint16(10, 0, Endian.little);
      rec.buffer.asByteData().setUint16(12, 0, Endian.little);
      rec.buffer.asByteData().setUint16(14, 0, Endian.little);
      rec.buffer.asByteData().setUint16(16, 0, Endian.little);
      rec.buffer.asByteData().setUint32(18, entry.crc, Endian.little);
      rec.buffer.asByteData().setUint32(22, entry.size, Endian.little);
      rec.buffer.asByteData().setUint32(26, entry.size, Endian.little);
      rec.buffer.asByteData().setUint16(30, entry.name.length, Endian.little);
      rec.buffer.asByteData().setUint16(32, 0, Endian.little);
      rec.buffer.asByteData().setUint16(34, 0, Endian.little);
      rec.buffer.asByteData().setUint16(36, 0, Endian.little);
      rec.buffer.asByteData().setUint16(38, 0, Endian.little);
      rec.buffer.asByteData().setUint32(42, 0, Endian.little);
      rec.buffer.asByteData().setUint32(46, entry.offset, Endian.little);
      rec.setRange(46, 46 + entry.name.length, entry.name);

      buffer.add(rec);
    }

    final centralSize = offset - centralOffset;
    final eocd = Uint8List(22);
    eocd.buffer.asByteData().setUint32(0, 0x06054b50, Endian.little);
    eocd.buffer.asByteData().setUint16(4, 0, Endian.little);
    eocd.buffer.asByteData().setUint16(6, 0, Endian.little);
    eocd.buffer.asByteData().setUint16(8, centralEntries.length, Endian.little);
    eocd.buffer.asByteData().setUint16(10, centralEntries.length, Endian.little);
    eocd.buffer.asByteData().setUint32(12, centralSize, Endian.little);
    eocd.buffer.asByteData().setUint32(16, centralOffset, Endian.little);
    eocd.buffer.asByteData().setUint16(20, 0, Endian.little);
    buffer.add(eocd);

    return buffer.toBytes();
  }

  static int _crc32(List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc ^= byte;
      for (var j = 0; j < 8; j++) {
        crc = (crc >>> 1) ^ ((crc & 1) != 0 ? 0xEDB88320 : 0);
      }
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}

class _ZipEntry {
  final List<int> name;
  final int crc;
  final int size;
  final int offset;
  _ZipEntry(this.name, this.crc, this.size, this.offset);
}
