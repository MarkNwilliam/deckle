import 'dart:io';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BlankPdfService {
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

  /// Paper styles: blank, lined, grid, dotted, graph, ruled (notebook)
  static Future<File> create({
    required String paperStyle,
    int pageCount = 1,
    String? outputName,
    double width = 595, // A4 width in points
    double height = 842, // A4 height in points
  }) async {
    final doc = PdfDocument();
    // Remove default first page
    doc.pages.removeAt(0);

    for (var p = 0; p < pageCount; p++) {
      final page = doc.pages.add();
      final graphics = page.graphics;
      final pageWidth = page.size.width;
      final pageHeight = page.size.height;

      switch (paperStyle) {
        case 'lined':
          _drawLined(graphics, pageWidth, pageHeight);
          break;
        case 'grid':
          _drawGrid(graphics, pageWidth, pageHeight);
          break;
        case 'dotted':
          _drawDotted(graphics, pageWidth, pageHeight);
          break;
        case 'graph':
          _drawGraph(graphics, pageWidth, pageHeight);
          break;
        case 'ruled':
          _drawRuled(graphics, pageWidth, pageHeight);
          break;
        // blank — nothing to draw
      }
    }

    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'blank_${paperStyle}_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static void _drawLined(PdfGraphics g, double w, double h) {
    final pen = PdfPen(PdfColor(200, 220, 220));
    final startY = 80.0;
    final spacing = 30.0;
    for (double y = startY; y < h - 60; y += spacing) {
      g.drawLine(pen, Offset(60, y), Offset(w - 60, y));
    }
    // Red margin line
    final marginPen = PdfPen(PdfColor(220, 150, 150), width: 0.5);
    g.drawLine(marginPen, Offset(80, startY - 10), Offset(80, h - 60));
  }

  static void _drawGrid(PdfGraphics g, double w, double h) {
    final pen = PdfPen(PdfColor(210, 210, 210), width: 0.3);
    final spacing = 20.0;
    for (double x = 60; x <= w - 60; x += spacing) {
      g.drawLine(pen, Offset(x, 60), Offset(x, h - 60));
    }
    for (double y = 60; y <= h - 60; y += spacing) {
      g.drawLine(pen, Offset(60, y), Offset(w - 60, y));
    }
  }

  static void _drawDotted(PdfGraphics g, double w, double h) {
    final pen = PdfPen(PdfColor(180, 180, 180), width: 1);
    final spacing = 24.0;
    for (double x = 60; x <= w - 60; x += spacing) {
      for (double y = 60; y <= h - 60; y += spacing) {
        g.drawRectangle(pen: pen, bounds: Rect.fromLTWH(x, y, 2, 2));
      }
    }
  }

  static void _drawGraph(PdfGraphics g, double w, double h) {
    // Light grid + heavier lines every 5 cells
    final lightPen = PdfPen(PdfColor(220, 230, 240), width: 0.2);
    final heavyPen = PdfPen(PdfColor(180, 200, 220), width: 0.5);
    final spacing = 12.0;
    final heavyEvery = 5;

    var col = 0;
    for (double x = 60; x <= w - 60; x += spacing) {
      g.drawLine(col % heavyEvery == 0 ? heavyPen : lightPen, Offset(x, 60), Offset(x, h - 60));
      col++;
    }
    var row = 0;
    for (double y = 60; y <= h - 60; y += spacing) {
      g.drawLine(row % heavyEvery == 0 ? heavyPen : lightPen, Offset(60, y), Offset(w - 60, y));
      row++;
    }
  }

  static void _drawRuled(PdfGraphics g, double w, double h) {
    final pen = PdfPen(PdfColor(160, 190, 230), width: 0.5);
    final startY = 80.0;
    final spacing = 28.0;
    for (double y = startY; y < h - 60; y += spacing) {
      g.drawLine(pen, Offset(50, y), Offset(w - 50, y));
    }
  }
}
