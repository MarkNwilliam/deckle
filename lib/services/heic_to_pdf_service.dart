import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class HeicToPdfService {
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

  /// Converts a HEIC image file to a single-page PDF.
  /// The `image` package supports HEIC decoding natively.
  static Future<File> convert(String path, {String? outputName}) async {
    final rawBytes = await File(path).readAsBytes();
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw Exception('Unable to decode HEIC image. File may be corrupted or unsupported.');
    }

    // Convert to PNG bytes for embedding
    final pngBytes = Uint8List.fromList(img.encodePng(decoded));

    final doc = PdfDocument();
    doc.pages.removeAt(0);

    // Calculate page size to fit image aspect ratio
    final maxWidth = 595.0; // A4 width
    final maxHeight = 842.0; // A4 height
    final imgAspect = decoded.width / decoded.height;
    
    double pageW, pageH;
    if (imgAspect > maxWidth / maxHeight) {
      pageW = maxWidth;
      pageH = maxWidth / imgAspect;
    } else {
      pageH = maxHeight;
      pageW = maxHeight * imgAspect;
    }

    final template = PdfTemplate(pageW.roundToDouble(), pageH.roundToDouble());
    template.graphics!.drawImage(
      PdfBitmap(pngBytes),
      Rect.fromLTWH(0, 0, pageW, pageH),
    );

    final page = doc.pages.add();
    // Center on page
    final offsetX = (page.size.width - pageW) / 2;
    final offsetY = (page.size.height - pageH) / 2;
    page.graphics.drawPdfTemplate(template, Offset(offsetX, offsetY), Size(pageW, pageH));

    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'heic_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}
