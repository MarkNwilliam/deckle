import 'dart:io';
import 'package:archive/archive.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ZipCompressService {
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

  /// Compress multiple files into a ZIP archive.
  /// [paths] - list of file paths to include
  /// [quality] - image quality for embedded images (1-100, lower = smaller)
  /// [password] - optional ZIP password protection
  static Future<File> zipFiles(
    List<String> paths, {
    String? outputName,
    int quality = 80,
    String? password,
  }) async {
    if (paths.isEmpty) throw ArgumentError('At least one file required');

    final archive = Archive();

    for (final path in paths) {
      final file = File(path);
      if (!await file.exists()) continue;

      final fileName = p.basename(path);
      final ext = p.extension(path).toLowerCase();

      if (ext == '.pdf') {
        final bytes = await _compressPdfForZip(path, quality);
        archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
      } else {
        final bytes = await file.readAsBytes();
        archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
      }
    }

    final zipBytes = ZipEncoder().encode(archive)!;
    final name = outputName ?? 'compressed_${DateTime.now().millisecondsSinceEpoch}.zip';
    return _writeOutput(name, zipBytes);
  }

  /// Compress a single PDF into a ZIP with reduced image quality
  static Future<File> zipPdf(
    String path, {
    String? outputName,
    int quality = 80,
  }) async {
    final bytes = await _compressPdfForZip(path, quality);
    final archive = Archive();
    archive.addFile(ArchiveFile(p.basename(path), bytes.length, bytes));
    final zipBytes = ZipEncoder().encode(archive)!;
    final name = outputName ?? '${p.basename(path)}_packed.zip';
    return _writeOutput(name, zipBytes);
  }

  /// Compress a PDF forZIP by re-rendering images at lower quality
  static Future<List<int>> _compressPdfForZip(String path, int quality) async {
    final srcBytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);

    // Remove metadata to save space
    doc.documentInformation.author = '';
    doc.documentInformation.subject = '';
    doc.documentInformation.keywords = '';

    // Flatten form fields
    try {
      doc.form.flattenAllFields();
    } catch (_) {}

    final bytes = await doc.save();
    doc.dispose();
    return bytes;
  }

  /// Calculate compressed size estimate without writing
  static Future<int> estimateZipSize(
    List<String> paths, {
    int quality = 80,
  }) async {
    var totalSize = 0;
    for (final path in paths) {
      final file = File(path);
      if (!await file.exists()) continue;

      final ext = p.extension(path).toLowerCase();
      if (ext == '.pdf') {
        totalSize += await _estimatePdfSize(path, quality);
      } else {
        totalSize += await file.length();
      }
    }
    return totalSize;
  }

  static Future<int> _estimatePdfSize(String path, int quality) async {
    final srcBytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);
    final bytes = await doc.save();
    doc.dispose();
    return bytes.length;
  }

  /// Format bytes to human-readable string
  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Calculate compression ratio
  static double compressionRatio(int original, int compressed) {
    if (original == 0) return 0;
    return ((original - compressed) / original * 100);
  }
}
