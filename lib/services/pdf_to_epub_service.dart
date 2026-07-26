import 'dart:io';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfToEpubService {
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
    
    final chapters = <String>[];
    for (var i = 0; i < doc.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      if (text.trim().isNotEmpty) {
        chapters.add(text.trim());
      }
    }
    doc.dispose();
    
    final archive = Archive();
    
    archive.addFile(ArchiveFile('mimetype', 20, utf8.encode('application/epub+zip')));
    
    archive.addFile(ArchiveFile('META-INF/container.xml', _containerXml().length, utf8.encode(_containerXml())));
    
    archive.addFile(ArchiveFile('OEBPS/content.opf', _contentOpf(chapters.length, p.basename(path).replaceAll('.pdf', '')).length, 
      utf8.encode(_contentOpf(chapters.length, p.basename(path).replaceAll('.pdf', '')))));
    
    archive.addFile(ArchiveFile('OEBPS/toc.ncx', _tocNcx(chapters.length).length, utf8.encode(_tocNcx(chapters.length))));
    
    for (var i = 0; i < chapters.length; i++) {
      final chapterXml = _chapterXml(chapters[i], i + 1);
      archive.addFile(ArchiveFile('OEBPS/chapter${i + 1}.xhtml', chapterXml.length, utf8.encode(chapterXml)));
    }
    
    final zipBytes = ZipEncoder().encode(archive)!;
    final name = outputName ?? '${p.basename(path).replaceAll('.pdf', '')}.epub';
    return _writeOutput(name, zipBytes);
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _containerXml() => '''<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles>
    <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>
  </rootfiles>
</container>''';

  static String _contentOpf(int chapterCount, String title) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="bookid">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>${_esc(title)}</dc:title>
    <dc:language>en</dc:language>
    <dc:identifier id="bookid">urn:uuid:${DateTime.now().millisecondsSinceEpoch}</dc:identifier>
  </metadata>
  <manifest>''');
    for (var i = 1; i <= chapterCount; i++) {
      sb.write('\n    <item id="chapter$i" href="chapter$i.xhtml" media-type="application/xhtml+xml"/>');
    }
    sb.write('\n    <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>');
    sb.write('\n  </manifest>\n  <spine toc="ncx">');
    for (var i = 1; i <= chapterCount; i++) {
      sb.write('\n    <itemref idref="chapter$i"/>');
    }
    sb.write('\n  </spine>\n</package>');
    return sb.toString();
  }

  static String _tocNcx(int chapterCount) {
    final sb = StringBuffer('''<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
  <navMap>''');
    for (var i = 1; i <= chapterCount; i++) {
      sb.write('\n    <navPoint id="chap$i" playOrder="$i"><navLabel><text>Chapter $i</text></navLabel><content src="chapter$i.xhtml"/></navPoint>');
    }
    sb.write('\n  </navMap>\n</ncx>');
    return sb.toString();
  }

  static String _chapterXml(String text, int num) {
    final escaped = _esc(text).replaceAll('\n', '</p>\n      <p>');
    return '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
  <head><title>Chapter $num</title></head>
  <body>
    <h1>Chapter $num</h1>
    <p>$escaped</p>
  </body>
</html>''';
  }
}
