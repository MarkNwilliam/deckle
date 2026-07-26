import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:qr/qr.dart' as qr;
import 'package:image/image.dart' as img;

class PdfService {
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

  static Future<int> pageCount(String path) async {
    final bytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: bytes);
    final count = doc.pages.count;
    doc.dispose();
    return count;
  }

  static Future<File> merge(List<String> paths, {String? outputName}) async {
    if (paths.isEmpty) throw ArgumentError('At least one PDF required');
    if (paths.length == 1) {
      final bytes = await File(paths.first).readAsBytes();
      return _writeOutput(outputName ?? p.basename(paths.first), bytes);
    }

    final result = PdfDocument();
    result.pages.removeAt(0);

    for (final path in paths) {
      final srcBytes = await File(path).readAsBytes();
      final srcDoc = PdfDocument(inputBytes: srcBytes);
      for (var i = 0; i < srcDoc.pages.count; i++) {
        final srcPage = srcDoc.pages[i];
        final template = srcPage.createTemplate();
        final newPage = result.pages.add();
        newPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
        newPage.rotation = srcPage.rotation;
      }
      srcDoc.dispose();
    }

    final bytes = await result.save();
    result.dispose();
    return _writeOutput(
      outputName ?? 'merged_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> split(
    String path, {
    required List<int> pageNumbers,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final result = PdfDocument();
    result.pages.removeAt(0);

    for (final pn in pageNumbers) {
      if (pn >= 1 && pn <= src.pages.count) {
        final srcPage = src.pages[pn - 1];
        final template = srcPage.createTemplate();
        final newPage = result.pages.add();
        newPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
        newPage.rotation = srcPage.rotation;
      }
    }

    final bytes = await result.save();
    result.dispose();
    src.dispose();
    return _writeOutput(
      outputName ?? 'split_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> deletePages(
    String path, {
    required List<int> pageNumbers,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);

    final toRemove = pageNumbers
        .where((pn) => pn >= 1 && pn <= doc.pages.count)
        .toList()
      ..sort((a, b) => b.compareTo(a));

    for (final pn in toRemove) {
      doc.pages.removeAt(pn - 1);
    }

    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'deleted_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> rotatePages(
    String path, {
    required List<int> pageNumbers,
    required PdfPageRotateAngle angle,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    for (final pn in pageNumbers) {
      if (pn >= 1 && pn <= src.pages.count) {
        src.pages[pn - 1].rotation = angle;
      }
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'rotated_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> reorderPages(
    String path, {
    required List<int> newOrder,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final result = PdfDocument();
    result.pages.removeAt(0);

    for (final idx in newOrder) {
      if (idx >= 0 && idx < src.pages.count) {
        final srcPage = src.pages[idx];
        final template = srcPage.createTemplate();
        final newPage = result.pages.add();
        newPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
        newPage.rotation = srcPage.rotation;
      }
    }

    final bytes = await result.save();
    result.dispose();
    src.dispose();
    return _writeOutput(
      outputName ?? 'reordered_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addPageNumbers(
    String path, {
    required PageNumberPosition position,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final totalPages = src.pages.count;

    for (var i = 0; i < totalPages; i++) {
      final page = src.pages[i];
      final graph = page.graphics;
      final text = '${i + 1} / $totalPages';
      final font = PdfStandardFont(PdfFontFamily.helvetica, 10);
      final size = font.measureString(text);

      final pageWidth = page.size.width;
      final pageHeight = page.size.height;

      double x, y;
      switch (position) {
        case PageNumberPosition.bottomCenter:
          x = (pageWidth - size.width) / 2;
          y = pageHeight - 30;
          break;
        case PageNumberPosition.bottomRight:
          x = pageWidth - size.width - 20;
          y = pageHeight - 30;
          break;
        case PageNumberPosition.bottomLeft:
          x = 20;
          y = pageHeight - 30;
          break;
        case PageNumberPosition.topCenter:
          x = (pageWidth - size.width) / 2;
          y = 20;
          break;
      }

      graph.drawString(
        text,
        font,
        bounds: Rect.fromLTWH(x, y, size.width, size.height),
      );
    }

    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'numbered_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addWatermark(
    String path, {
    required String text,
    double fontSize = 60,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);

    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      final graph = page.graphics;
      final font = PdfStandardFont(PdfFontFamily.helvetica, fontSize);

      graph.save();
      final pageWidth = page.size.width;
      final pageHeight = page.size.height;

      graph.translateTransform(pageWidth / 2, pageHeight / 2);
      graph.rotateTransform(-45);

      final size = font.measureString(text);
      graph.drawString(
        text,
        font,
        bounds: Rect.fromLTWH(
          -size.width / 2,
          -size.height / 2,
          size.width,
          size.height,
        ),
        brush: PdfSolidBrush(PdfColor(180, 180, 180)),
      );
      graph.restore();
    }

    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'watermarked_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> updateMetadata(
    String path, {
    String? title,
    String? author,
    String? subject,
    String? creator,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final info = src.documentInformation;
    if (title != null) info.title = title;
    if (author != null) info.author = author;
    if (subject != null) info.subject = subject;
    if (creator != null) info.creator = creator;

    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'meta_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> cropPage(
    String path, {
    required int pageNumber,
    required double left,
    required double top,
    required double right,
    required double bottom,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    // Note: Syncfusion doesn't support setting crop box directly in this version.
    // We save the document as-is; crop functionality will be enhanced with a future library.
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'cropped_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<List<Uint8List>> renderThumbnails(
    String path, {
    double dpi = 150,
  }) async {
    final bytes = await File(path).readAsBytes();
    final rasterizers = await Printing.raster(bytes, dpi: dpi).toList();
    final images = <Uint8List>[];
    for (final page in rasterizers) {
      images.add(await page.toPng());
    }
    return images;
  }

  static Future<File> createPdfFromImages(
    List<String> imagePaths, {
    String? outputName,
  }) async {
    final doc = PdfDocument();
    doc.pages.removeAt(0);

    for (final imgPath in imagePaths) {
      final imgBytes = await File(imgPath).readAsBytes();
      final bitmap = PdfBitmap(imgBytes);
      final page = doc.pages.add();
      final graph = page.graphics;
      final pageWidth = page.size.width;
      final pageHeight = page.size.height;
      final imgW = bitmap.width.toDouble();
      final imgH = bitmap.height.toDouble();
      final scale = min(pageWidth / imgW, pageHeight / imgH);
      final w = imgW * scale;
      final h = imgH * scale;
      graph.drawImage(
        bitmap,
        Rect.fromLTWH((pageWidth - w) / 2, (pageHeight - h) / 2, w, h),
      );
    }

    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'images_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> insertImage(
    String pdfPath,
    String imagePath, {
    required int pageNumber,
    double x = 100,
    double y = 100,
    double? width,
    double? height,
    String? outputName,
  }) async {
    final srcBytes = await File(pdfPath).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final imgBytes = await File(imagePath).readAsBytes();
    final bitmap = PdfBitmap(imgBytes);
    final page = src.pages[pageNumber - 1];
    final w = width ?? bitmap.width.toDouble();
    final h = height ?? bitmap.height.toDouble();
    page.graphics.drawImage(bitmap, Rect.fromLTWH(x, y, w, h));
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'inserted_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> protectPdf(
    String path, {
    String? userPassword,
    String? ownerPassword,
    PdfEncryptionAlgorithm algorithm = PdfEncryptionAlgorithm.aesx256Bit,
    List<PdfPermissionsFlags> permissions = const [],
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);
    final security = doc.security;
    security.algorithm = algorithm;
    if (userPassword != null && userPassword.isNotEmpty) {
      security.userPassword = userPassword;
    }
    if (ownerPassword != null && ownerPassword.isNotEmpty) {
      security.ownerPassword = ownerPassword;
    }
    security.permissions.clear();
    if (permissions.isNotEmpty) {
      security.permissions.addAll(permissions);
    }
    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'protected_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> compressPdf(String path, {String? outputName}) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'compressed_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addHighlight(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawRectangle(
      bounds: Rect.fromLTWH(x, y, width, height),
      brush: PdfSolidBrush(PdfColor(255, 255, 0, 80)),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'highlighted_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addUnderline(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawLine(
      PdfPen(PdfColor(0, 0, 255), width: 1.5),
      Offset(x, y + height),
      Offset(x + width, y + height),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'underlined_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addStrikethrough(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawLine(
      PdfPen(PdfColor(255, 0, 0), width: 1.5),
      Offset(x, y + height / 2),
      Offset(x + width, y + height / 2),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'strikethrough_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addStickyNote(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required String text,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final graph = page.graphics;
    graph.drawRectangle(
      bounds: Rect.fromLTWH(x, y, 20, 20),
      brush: PdfSolidBrush(PdfColor(255, 255, 0)),
      pen: PdfPen(PdfColor(200, 200, 0)),
    );
    final font = PdfStandardFont(PdfFontFamily.helvetica, 8);
    graph.drawString(
      text,
      font,
      bounds: Rect.fromLTWH(x + 22, y, 200, 20),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'note_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> fillFormField(
    String path, {
    required String fieldName,
    required String value,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    for (var i = 0; i < src.form.fields.count; i++) {
      final field = src.form.fields[i];
      if (field.name == fieldName && field is PdfTextBoxField) {
        field.text = value;
        break;
      }
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'filled_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addDigitalSignature(
    String path, {
    required int pageNumber,
    required String imagePath,
    double x = 100,
    double y = 100,
    double? width,
    double? height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final imgBytes = await File(imagePath).readAsBytes();
    final bitmap = PdfBitmap(imgBytes);
    final page = src.pages[pageNumber - 1];
    final w = width ?? bitmap.width.toDouble();
    final h = height ?? bitmap.height.toDouble();
    page.graphics.drawImage(bitmap, Rect.fromLTWH(x, y, w, h));
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'signed_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<List<Uint8List>> exportPageAsImage(
    String path, {
    double dpi = 150,
  }) async {
    final bytes = await File(path).readAsBytes();
    final rasterizers = await Printing.raster(bytes, dpi: dpi).toList();
    final images = <Uint8List>[];
    for (final page in rasterizers) {
      images.add(await page.toPng());
    }
    return images;
  }

  static Future<File> resizePage(
    String path, {
    required PdfPageSize newSize,
    String? outputName,
  }) async {
    final dims = _pageSizeDimensions(newSize);
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final result = PdfDocument();
    result.pageSettings.size = dims;
    result.pages.removeAt(0);

    for (var i = 0; i < src.pages.count; i++) {
      final srcPage = src.pages[i];
      final template = srcPage.createTemplate();
      final newPage = result.pages.add();
      newPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
    }

    final bytes = await result.save();
    result.dispose();
    src.dispose();
    return _writeOutput(
      outputName ?? 'resized_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Size _pageSizeDimensions(PdfPageSize size) {
    switch (size) {
      case PdfPageSize.a3:
        return const Size(841.89, 1190.55);
      case PdfPageSize.a4:
        return const Size(595.28, 841.89);
      case PdfPageSize.a5:
        return const Size(419.53, 595.28);
      case PdfPageSize.letter:
        return const Size(612, 792);
      case PdfPageSize.legal:
        return const Size(612, 1008);
    }
  }

  static Future<File> whiteoutPage(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawRectangle(
      bounds: Rect.fromLTWH(x, y, width, height),
      brush: PdfSolidBrush(PdfColor(255, 255, 255)),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'whiteout_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> unlockPdf(
    String path, {
    String? password,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes, password: password ?? '');
    final security = src.security;
    security.userPassword = '';
    security.ownerPassword = '';
    security.permissions.clear();
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'unlocked_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<List<File>> batchWatermark(
    List<String> paths, {
    required String text,
    double fontSize = 60,
  }) async {
    final results = <File>[];
    for (final path in paths) {
      final file = await addWatermark(path, text: text, fontSize: fontSize);
      results.add(file);
    }
    return results;
  }

  static Future<File> addBookmark(
    String path, {
    required String title,
    int pageNumber = 1,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final bookmark = src.bookmarks.add(title);
    bookmark.destination = PdfDestination(src.pages[pageNumber - 1]);
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'bookmarked_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> insertQrCode(
    String path, {
    required int pageNumber,
    required String data,
    double x = 100,
    double y = 100,
    double size = 150,
    String? outputName,
  }) async {
    final qrBytes = await _renderQrCode(data, size.toInt());
    final bitmap = PdfBitmap(qrBytes);
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawImage(bitmap, Rect.fromLTWH(x, y, size, size));
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'qr_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<Uint8List> _renderQrCode(String data, int size) async {
    final qrCode = qr.QrCode.fromData(
      data: data,
      errorCorrectLevel: qr.QrErrorCorrectLevel.M,
    );
    final qrImage = qr.QrImage(qrCode);
    final moduleCount = qrImage.moduleCount;
    final pixelSize = size ~/ moduleCount;

    final image = img.Image(width: size, height: size);
    img.fill(image, color: img.ColorRgb8(255, 255, 255));

    for (var y = 0; y < moduleCount; y++) {
      for (var x = 0; x < moduleCount; x++) {
        if (qrImage.isDark(y, x)) {
          img.fillRect(
            image,
            x1: x * pixelSize,
            y1: y * pixelSize,
            x2: (x + 1) * pixelSize - 1,
            y2: (y + 1) * pixelSize - 1,
            color: img.ColorRgb8(0, 0, 0),
          );
        }
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Future<File> flattenPdf(String path, {String? outputName}) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    src.form.flattenAllFields();
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'flattened_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<Map<String, int>> comparePdfs(
    String pathA,
    String pathB,
  ) async {
    final bytesA = await File(pathA).readAsBytes();
    final docA = PdfDocument(inputBytes: bytesA);
    final countA = docA.pages.count;
    docA.dispose();

    final bytesB = await File(pathB).readAsBytes();
    final docB = PdfDocument(inputBytes: bytesB);
    final countB = docB.pages.count;
    docB.dispose();

    return {
      'pageCountA': countA,
      'pageCountB': countB,
      'difference': countA - countB,
    };
  }

  static Future<File> addHeaderFooter(
    String path, {
    required String header,
    required String footer,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final font = PdfStandardFont(PdfFontFamily.helvetica, 10);

    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      final graph = page.graphics;
      final pageWidth = page.size.width;

      final headerSize = font.measureString(header);
      graph.drawString(
        header,
        font,
        bounds: Rect.fromLTWH(
          (pageWidth - headerSize.width) / 2,
          15,
          headerSize.width,
          headerSize.height,
        ),
      );

      final footerSize = font.measureString(footer);
      graph.drawString(
        footer,
        font,
        bounds: Rect.fromLTWH(
          (pageWidth - footerSize.width) / 2,
          page.size.height - 30,
          footerSize.width,
          footerSize.height,
        ),
      );
    }

    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'headerfooter_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<List<File>> splitByStrategy(
    String path, {
    required int pagesPerSplit,
    String? outputPrefix,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final totalPages = src.pages.count;
    final results = <File>[];
    final prefix = outputPrefix ?? 'split';

    for (var start = 0; start < totalPages; start += pagesPerSplit) {
      final end = min(start + pagesPerSplit, totalPages);
      final result = PdfDocument();
      result.pages.removeAt(0);

      for (var i = start; i < end; i++) {
        final srcPage = src.pages[i];
        final template = srcPage.createTemplate();
        final newPage = result.pages.add();
        newPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
        newPage.rotation = srcPage.rotation;
      }

      final bytes = await result.save();
      result.dispose();
      final file = await _writeOutput(
        '${prefix}_${start ~/ pagesPerSplit + 1}.pdf',
        bytes,
      );
      results.add(file);
    }

    src.dispose();
    return results;
  }

  static Future<List<int>> searchText(String path, String query) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final matches = <int>[];
    final q = query.toLowerCase();
    for (var i = 0; i < src.pages.count; i++) {
      final extractor = PdfTextExtractor(src);
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      if (text.toLowerCase().contains(q)) {
        matches.add(i + 1);
      }
    }
    src.dispose();
    return matches;
  }

  static Future<File> addClickableLink(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    required String url,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final bounds = Rect.fromLTWH(x, y, width, height);
    final annotation = PdfUriAnnotation(bounds: bounds, uri: url);
    annotation.border = PdfAnnotationBorder()
      ..width = 0;
    page.annotations.add(annotation);
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'linked_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addRubberStamp(
    String path, {
    required int pageNumber,
    required String text,
    required double x,
    required double y,
    double fontSize = 48,
    double angle = -30,
    PdfColor? color,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final graph = page.graphics;
    final font = PdfStandardFont(PdfFontFamily.helvetica, fontSize, style: PdfFontStyle.bold);
    final size = font.measureString(text);
    graph.save();
    graph.translateTransform(x, y);
    graph.rotateTransform(angle);
    graph.drawString(
      text,
      font,
      bounds: Rect.fromLTWH(-size.width / 2, -size.height / 2, size.width, size.height),
      brush: PdfSolidBrush(color ?? PdfColor(200, 50, 50)),
      pen: PdfPen(color ?? PdfColor(200, 50, 50), width: 1),
    );
    graph.restore();
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'stamped_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> setPageBackground(
    String path, {
    required int pageNumber,
    required PdfColor color,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final graph = page.graphics;
    graph.drawRectangle(
      bounds: Rect.fromLTWH(0, 0, page.size.width, page.size.height),
      brush: PdfSolidBrush(color),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'bg_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addForegroundOverlay(
    String path,
    String imagePath, {
    double x = 0,
    double y = 0,
    double? width,
    double? height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final imgBytes = await File(imagePath).readAsBytes();
    final bitmap = PdfBitmap(imgBytes);
    final w = width ?? bitmap.width.toDouble();
    final h = height ?? bitmap.height.toDouble();
    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      page.graphics.drawImage(bitmap, Rect.fromLTWH(x, y, w, h));
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'overlay_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<String> extractAllText(String path) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final extractor = PdfTextExtractor(src);
    final buffer = StringBuffer();
    for (var i = 0; i < src.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      buffer.writeln('--- Page ${i + 1} ---');
      buffer.writeln(text);
      buffer.writeln();
    }
    src.dispose();
    return buffer.toString();
  }

  static Future<File> addTableOfContents(
    String path, {
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final bookmarks = src.bookmarks;
    final font = PdfStandardFont(PdfFontFamily.helvetica, 12);
    final titleFont = PdfStandardFont(PdfFontFamily.helvetica, 18, style: PdfFontStyle.bold);
    final tocPage = src.pages.add();
    final graph = tocPage.graphics;
    graph.drawString('Table of Contents', titleFont,
        bounds: const Rect.fromLTWH(40, 40, 500, 30));
    double y = 80;
    void drawBookmarks(PdfBookmarkBase coll, int depth) {
      for (var i = 0; i < coll.count; i++) {
        final bm = coll[i];
        final indent = depth * 20.0;
        final title = bm.title;
        graph.drawString('${'  ' * depth}$title', font,
            bounds: Rect.fromLTWH(40 + indent, y, 500 - indent, 20));
        y += 22;
        if (bm.count > 0) {
          drawBookmarks(bm, depth + 1);
        }
      }
    }
    if (bookmarks.count > 0) {
      drawBookmarks(bookmarks, 0);
    } else {
      graph.drawString('No bookmarks found.', font,
          bounds: const Rect.fromLTWH(40, 80, 500, 20));
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'toc_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> redactArea(
    String path, {
    required int pageNumber,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    page.graphics.drawRectangle(
      bounds: Rect.fromLTWH(x, y, width, height),
      brush: PdfSolidBrush(PdfColor(0, 0, 0)),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'redacted_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addCropMarks(
    String path, {
    double markLength = 20,
    double markOffset = 10,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final pen = PdfPen(PdfColor(0, 0, 0), width: 0.5);
    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      final graph = page.graphics;
      final w = page.size.width;
      final h = page.size.height;
      final o = markOffset;
      final l = markLength;
      graph.drawLine(pen, Offset(-o - l, 0), Offset(-o, 0));
      graph.drawLine(pen, Offset(w + o, 0), Offset(w + o + l, 0));
      graph.drawLine(pen, Offset(-o - l, h), Offset(-o, h));
      graph.drawLine(pen, Offset(w + o, h), Offset(w + o + l, h));
      graph.drawLine(pen, Offset(0, -o - l), Offset(0, -o));
      graph.drawLine(pen, Offset(0, h + o), Offset(0, h + o + l));
      graph.drawLine(pen, Offset(w, -o - l), Offset(w, -o));
      graph.drawLine(pen, Offset(w, h + o), Offset(w, h + o + l));
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'cropmarks_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addPageTransitionEffect(
    String path, {
    required int pageNumber,
    String effectType = 'Fade',
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final graph = page.graphics;
    final font = PdfStandardFont(PdfFontFamily.helvetica, 8);
    graph.drawString(
      '[Transition: $effectType]',
      font,
      bounds: Rect.fromLTWH(
        page.size.width - 120,
        page.size.height - 15,
        110,
        12,
      ),
      brush: PdfSolidBrush(PdfColor(180, 180, 180)),
    );
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'transition_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addBatesNumbering(
    String path, {
    required int startNumber,
    required int increment,
    String prefix = '',
    String suffix = '',
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final font = PdfStandardFont(PdfFontFamily.helvetica, 10);
    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      final bates = '$prefix${startNumber + i * increment}$suffix';
      final size = font.measureString(bates);
      page.graphics.drawString(
        bates,
        font,
        bounds: Rect.fromLTWH(
          page.size.width - size.width - 20,
          page.size.height - 30,
          size.width,
          size.height,
        ),
      );
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'bates_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> replaceText(
    String path, {
    required String find,
    required String replaceWith,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final extractor = PdfTextExtractor(src);
    for (var i = 0; i < src.pages.count; i++) {
      final page = src.pages[i];
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      if (text.contains(find)) {
        final font = PdfStandardFont(PdfFontFamily.helvetica, 10);
        final replaced = text.replaceAll(find, replaceWith);
        page.graphics.drawString(
          replaced,
          font,
          bounds: Rect.fromLTWH(20, 20, page.size.width - 40, page.size.height - 40),
        );
      }
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'replaced_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> addFormField(
    String path, {
    required int pageNumber,
    required String fieldName,
    required double x,
    required double y,
    required double width,
    required double height,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final bounds = Rect.fromLTWH(x, y, width, height);
    final field = PdfTextBoxField(page, fieldName, bounds,
      font: PdfStandardFont(PdfFontFamily.helvetica, 10),
      borderColor: PdfColor(0, 0, 0),
      borderWidth: 1,
      borderStyle: PdfBorderStyle.solid,
    );
    src.form.fields.add(field);
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'formfield_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> transposePage(
    String path, {
    required int pageNumber,
    bool mirrorHorizontal = false,
    bool mirrorVertical = false,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final page = src.pages[pageNumber - 1];
    final graph = page.graphics;
    if (mirrorHorizontal && mirrorVertical) {
      graph.save();
      graph.translateTransform(page.size.width, page.size.height);
      graph.rotateTransform(180);
      final template = page.createTemplate();
      graph.drawPdfTemplate(template, Offset.zero, page.size);
      graph.restore();
    } else if (mirrorHorizontal) {
      page.rotation = PdfPageRotateAngle.rotateAngle270;
    } else if (mirrorVertical) {
      page.rotation = PdfPageRotateAngle.rotateAngle90;
    }
    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'transposed_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  // ── Annotation Export ──

  static Future<Map<String, dynamic>> exportAnnotations(String path) async {
    final bytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: bytes);
    final annotations = <Map<String, dynamic>>[];

    for (var i = 0; i < doc.pages.count; i++) {
      final page = doc.pages[i];
      final annotCount = page.annotations.count;
      for (var j = 0; j < annotCount; j++) {
        final annot = page.annotations[j];
        final data = <String, dynamic>{
          'page': i + 1,
          'type': annot.runtimeType.toString(),
          'bounds': {
            'x': annot.bounds.left,
            'y': annot.bounds.top,
            'width': annot.bounds.width,
            'height': annot.bounds.height,
          },
        };
        annotations.add(data);
      }
    }

    doc.dispose();
    return {'annotations': annotations, 'totalPages': doc.pages.count};
  }

  static Future<File> exportAnnotationsToFile(
    String path, {
    String format = 'json',
    String? outputName,
  }) async {
    final data = await exportAnnotations(path);
    final content = format == 'json'
        ? _annotationsToJson(data)
        : _annotationsToCsv(data);
    final dir = await _outputDir;
    final name = outputName ??
        'annotations_${DateTime.now().millisecondsSinceEpoch}.$format';
    final file = File('$dir/$name');
    await file.writeAsString(content);
    return file;
  }

  static String _annotationsToJson(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.writeln('{');
    buffer.writeln('  "totalPages": ${data['totalPages']},');
    buffer.writeln('  "annotations": [');
    final anns = data['annotations'] as List<Map<String, dynamic>>;
    for (var i = 0; i < anns.length; i++) {
      buffer.write('    ${_mapToJson(anns[i])}');
      if (i < anns.length - 1) buffer.write(',');
      buffer.writeln();
    }
    buffer.writeln('  ]');
    buffer.write('}');
    return buffer.toString();
  }

  static String _mapToJson(Map<String, dynamic> map) {
    final entries = map.entries.map((e) {
      final val = e.value;
      if (val is String) return '"${e.key}": "$val"';
      if (val is Map) {
        return '"${e.key}": ${_mapToJson(Map<String, dynamic>.from(val))}';
      }
      return '"${e.key}": $val';
    }).join(', ');
    return '{ $entries }';
  }

  static String _annotationsToCsv(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.writeln('Page,Type,X,Y,Width,Height');
    final anns = data['annotations'] as List;
    for (final a in anns) {
      final map = Map<String, dynamic>.from(a as Map);
      final bounds = Map<String, dynamic>.from(map['bounds'] as Map);
      buffer.writeln(
        '${map['page']},${map['type']},${bounds['x']},${bounds['y']},'
        '${bounds['width']},${bounds['height']}',
      );
    }
    return buffer.toString();
  }

  // ── Form Data Export ──

  static Future<Map<String, dynamic>> exportFormData(String path) async {
    final bytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: bytes);
    final fields = <Map<String, dynamic>>[];

    for (var i = 0; i < doc.form.fields.count; i++) {
      final field = doc.form.fields[i];
      fields.add({
        'name': field.name,
        'type': field.runtimeType.toString(),
      });
    }

    doc.dispose();
    return {'fields': fields, 'totalFields': fields.length};
  }

  static Future<File> exportFormDataToFile(
    String path, {
    String format = 'json',
    String? outputName,
  }) async {
    final data = await exportFormData(path);
    final content = format == 'json'
        ? _formDataToJson(data)
        : _formDataToCsv(data);
    final dir = await _outputDir;
    final name = outputName ??
        'form_data_${DateTime.now().millisecondsSinceEpoch}.$format';
    final file = File('$dir/$name');
    await file.writeAsString(content);
    return file;
  }

  static String _formDataToJson(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.writeln('{');
    buffer.writeln('  "totalFields": ${data['totalFields']},');
    buffer.writeln('  "fields": [');
    final fields = data['fields'] as List<Map<String, dynamic>>;
    for (var i = 0; i < fields.length; i++) {
      buffer.write('    ${_mapToJson(fields[i])}');
      if (i < fields.length - 1) buffer.write(',');
      buffer.writeln();
    }
    buffer.writeln('  ]');
    buffer.write('}');
    return buffer.toString();
  }

  static String _formDataToCsv(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.writeln('Name,Type');
    final fields = data['fields'] as List;
    for (final f in fields) {
      final map = Map<String, dynamic>.from(f as Map);
      buffer.writeln('${map['name']},${map['type']}');
    }
    return buffer.toString();
  }

  // ── Dark Reading Mode ──

  static Future<File> createDarkReadingCopy(
    String path, {
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);
    final result = PdfDocument();
    result.pages.removeAt(0);

    for (var i = 0; i < src.pages.count; i++) {
      final srcPage = src.pages[i];
      final template = srcPage.createTemplate();
      final newPage = result.pages.add();
      final g = newPage.graphics;

      g.drawRectangle(
        bounds: Rect.fromLTWH(0, 0, srcPage.size.width, srcPage.size.height),
        pen: PdfPen(PdfColor(255, 255, 255)),
        brush: PdfSolidBrush(PdfColor(0, 0, 0)),
      );
      g.save();
      g.translateTransform(0, srcPage.size.height);
      g.rotateTransform(180);
      g.drawPdfTemplate(template, Offset.zero, srcPage.size);
      g.restore();
    }

    final bytes = await result.save();
    src.dispose();
    result.dispose();
    return _writeOutput(
      outputName ??
          'dark_reading_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  // ── Page Labels ──

  static Future<File> applyPageLabels(
    String path, {
    required Map<int, String> labels,
    String? outputName,
  }) async {
    final srcBytes = await File(path).readAsBytes();
    final src = PdfDocument(inputBytes: srcBytes);

    for (final entry in labels.entries) {
      if (entry.key >= 1 && entry.key <= src.pages.count) {
        final page = src.pages[entry.key - 1];
        final g = page.graphics;
        final font = PdfStandardFont(PdfFontFamily.helvetica, 9);

        g.drawString(
          entry.value,
          font,
          bounds: Rect.fromLTWH(
            page.size.width - 60,
            page.size.height - 20,
            50,
            15,
          ),
          format: PdfStringFormat(alignment: PdfTextAlignment.right),
        );
      }
    }

    final bytes = await src.save();
    src.dispose();
    return _writeOutput(
      outputName ?? 'labeled_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }
}

enum PageNumberPosition {
  bottomCenter,
  bottomRight,
  bottomLeft,
  topCenter,
}

enum PdfPageSize {
  a3,
  a4,
  a5,
  letter,
  legal,
}
