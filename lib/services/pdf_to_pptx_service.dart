import 'dart:io';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfToPptxService {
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
    final pageCount = doc.pages.count;

    final texts = <String>[];
    for (var i = 0; i < pageCount; i++) {
      texts.add(extractor.extractText(startPageIndex: i, endPageIndex: i));
    }
    doc.dispose();

    final archive = Archive();

    _addEntry(archive, '[Content_Types].xml', _contentTypes(pageCount));
    _addEntry(archive, '_rels/.rels', _relsDotRels());
    _addEntry(archive, 'ppt/presentation.xml', _presentation(pageCount));
    _addEntry(archive, 'ppt/_rels/presentation.xml.rels', _presentationRels(pageCount));
    _addEntry(archive, 'ppt/slideLayouts/slideLayout1.xml', _slideLayout());
    _addEntry(archive, 'ppt/_rels/slideLayout1.xml.rels', _slideLayoutRels());
    _addEntry(archive, 'ppt/slideMasters/slideMaster1.xml', _slideMaster());
    _addEntry(archive, 'ppt/_rels/slideMaster1.xml.rels', _slideMasterRels());
    _addEntry(archive, 'ppt/theme/theme1.xml', _theme());

    for (var i = 0; i < pageCount; i++) {
      final num = i + 1;
      _addEntry(archive, 'ppt/slides/slide$num.xml', _slideXml(texts[i]));
      _addEntry(archive, 'ppt/slides/_rels/slide$num.xml.rels', _slideRels());
    }

    final zipBytes = ZipEncoder().encode(archive)!;
    doc.dispose();
    return _writeOutput(
      outputName ?? 'converted_${DateTime.now().millisecondsSinceEpoch}.pptx',
      zipBytes,
    );
  }

  static void _addEntry(Archive archive, String path, String content) {
    archive.addFile(ArchiveFile(path, content.length, content.codeUnits));
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _contentTypes(int pageCount) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln('<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">');
    buf.writeln('  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>');
    buf.writeln('  <Default Extension="xml" ContentType="application/xml"/>');
    buf.writeln('  <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>');
    buf.writeln('  <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>');
    buf.writeln('  <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>');
    buf.writeln('  <Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>');
    for (var i = 1; i <= pageCount; i++) {
      buf.writeln('  <Override PartName="/ppt/slides/slide$i.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>');
    }
    buf.writeln('</Types>');
    return buf.toString();
  }

  static String _relsDotRels() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
</Relationships>''';

  static String _presentation(int pageCount) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln('<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">');
    buf.writeln('  <p:sldMasterIdLst>');
    buf.writeln('    <p:sldMasterId id="2147483648" r:id="rId1"/>');
    buf.writeln('  </p:sldMasterIdLst>');
    buf.writeln('  <p:sldIdLst>');
    for (var i = 0; i < pageCount; i++) {
      buf.writeln('    <p:sldId id="${256 + i}" r:id="rId${i + 2}"/>');
    }
    buf.writeln('  </p:sldIdLst>');
    buf.writeln('  <p:sldSz cx="9144000" cy="6858000" type="screen4x3"/>');
    buf.writeln('  <p:notesSz cx="6858000" cy="9144000"/>');
    buf.writeln('</p:presentation>');
    return buf.toString();
  }

  static String _presentationRels(int pageCount) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');
    buf.writeln('  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>');
    for (var i = 0; i < pageCount; i++) {
      buf.writeln('  <Relationship Id="rId${i + 2}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide${i + 1}.xml"/>');
    }
    buf.writeln('</Relationships>');
    return buf.toString();
  }

  static String _slideLayout() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldLayout xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" type="blank">
  <p:cSld>
    <p:spTree>
      <p:nvGrpSpPr>
        <p:cNvPr id="1" name=""""/>
        <p:cNvGrpSpPr/>
        <p:nvPr/>
      </p:nvGrpSpPr>
      <p:grpSpPr/>
    </p:spTree>
  </p:cSld>
</p:sldLayout>''';

  static String _slideLayoutRels() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="../slideMasters/slideMaster1.xml"/>
</Relationships>''';

  static String _slideMaster() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <p:cSld>
    <p:bg>
      <p:bgRef idx="1001">
        <a:srgbClr val="FFFFFF"/>
      </p:bgRef>
    </p:bg>
    <p:spTree>
      <p:nvGrpSpPr>
        <p:cNvPr id="1" name=""""/>
        <p:cNvGrpSpPr/>
        <p:nvPr/>
      </p:nvGrpSpPr>
      <p:grpSpPr/>
    </p:spTree>
  </p:cSld>
  <p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>
</p:sldMaster>''';

  static String _slideMasterRels() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>
</Relationships>''';

  static String _theme() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Deckle">
  <a:themeElements>
    <a:clrScheme name="Office">
      <a:dk1><a:srgbClr val="333333"/></a:dk1>
      <a:lt1><a:srgbClr val="FFFFFF"/></a:lt1>
      <a:dk2><a:srgbClr val="44546A"/></a:dk2>
      <a:lt2><a:srgbClr val="E7E6E6"/></a:lt2>
      <a:accent1><a:srgbClr val="4472C4"/></a:accent1>
      <a:accent2><a:srgbClr val="ED7D31"/></a:accent2>
      <a:accent3><a:srgbClr val="A5A5A5"/></a:accent3>
      <a:accent4><a:srgbClr val="FFC000"/></a:accent4>
      <a:accent5><a:srgbClr val="5B9BD5"/></a:accent5>
      <a:accent6><a:srgbClr val="70AD47"/></a:accent6>
      <a:hlink><a:srgbClr val="0563C1"/></a:hlink>
      <a:folHlink><a:srgbClr val="954F72"/></a:folHlink>
    </a:clrScheme>
    <a:fontScheme name="Office">
      <a:majorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:majorFont>
      <a:minorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:minorFont>
    </a:fontScheme>
    <a:fmtScheme name="Office">
      <a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst>
      <a:lnStyleLst><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="25400"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="38100"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst>
      <a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst>
      <a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst>
    </a:fmtScheme>
  </a:themeElements>
</a:theme>''';

  static String _slideXml(String text) {
    final escaped = _esc(text);
    final lines = escaped.split('\n');
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    buf.writeln('<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">');
    buf.writeln('  <p:cSld>');
    buf.writeln('    <p:spTree>');
    buf.writeln('      <p:nvGrpSpPr>');
    buf.writeln('        <p:cNvPr id="1" name="""/>');
    buf.writeln('        <p:cNvGrpSpPr/>');
    buf.writeln('        <p:nvPr/>');
    buf.writeln('      </p:nvGrpSpPr>');
    buf.writeln('      <p:grpSpPr/>');
    buf.writeln('      <p:sp>');
    buf.writeln('        <p:nvSpPr>');
    buf.writeln('          <p:cNvPr id="2" name="TextBox 1"/>');
    buf.writeln('          <p:cNvSpPr txBox="1"/>');
    buf.writeln('          <p:nvPr/>');
    buf.writeln('        </p:nvSpPr>');
    buf.writeln('        <p:spPr>');
    buf.writeln('          <a:xfrm>');
    buf.writeln('            <a:off x="457200" y="274638"/>');
    buf.writeln('            <a:ext cx="8229600" cy="6308725"/>');
    buf.writeln('          </a:xfrm>');
    buf.writeln('          <a:prstGeom prst="rect"><a:avLst/></a:prstGeom>');
    buf.writeln('        </p:spPr>');
    buf.writeln('        <p:txBody>');
    buf.writeln('          <a:bodyPr wrap="square" lIns="91440" tIns="45720" rIns="91440" bIns="45720"/>');
    buf.writeln('          <a:lstStyle/>');
    for (final line in lines) {
      if (line.isEmpty) {
        buf.writeln('          <a:p><a:endParaRPr lang="en-US"/></a:p>');
      } else {
        buf.writeln('          <a:p>');
        buf.writeln('            <a:r>');
        buf.writeln('              <a:rPr lang="en-US" sz="1200" dirty="0"/>');
        buf.writeln('              <a:t>${_esc(line)}</a:t>');
        buf.writeln('            </a:r>');
        buf.writeln('            <a:endParaRPr lang="en-US"/>');
        buf.writeln('          </a:p>');
      }
    }
    buf.writeln('        </p:txBody>');
    buf.writeln('      </p:sp>');
    buf.writeln('    </p:spTree>');
    buf.writeln('  </p:cSld>');
    buf.writeln('</p:sld>');
    return buf.toString();
  }

  static String _slideRels() => '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
</Relationships>''';
}
