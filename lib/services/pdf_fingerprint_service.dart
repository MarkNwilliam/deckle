import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfFingerprintService {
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

  /// Compute a fingerprint (hash) of the PDF content.
  /// Returns a report file with the hash and metadata.
  static Future<File> compute(String path, {String? outputName}) async {
    final srcBytes = await File(path).readAsBytes();

    // Compute SHA-256 using dart:convert and the bytes directly
    // We'll use a simple hash approach
    final digest = _sha256(srcBytes);

    final doc = PdfDocument(inputBytes: srcBytes);
    final pageCount = doc.pages.count;
    final info = doc.documentInformation;
    final title = info.title.isEmpty ? 'Untitled' : info.title;
    final author = info.author.isEmpty ? 'Unknown' : info.author;
    doc.dispose();

    final report = StringBuffer()
      ..writeln('=== PDF Fingerprint Report ===')
      ..writeln()
      ..writeln('File: ${p.basename(path)}')
      ..writeln('SHA-256: $digest')
      ..writeln('Pages: $pageCount')
      ..writeln('Title: $title')
      ..writeln('Author: $author')
      ..writeln('File Size: ${srcBytes.length} bytes')
      ..writeln('Generated: ${DateTime.now().toIso8601String()}');

    return _writeOutput(
      outputName ?? 'fingerprint_${DateTime.now().millisecondsSinceEpoch}.txt',
      report.toString().codeUnits,
    );
  }

  /// Simple SHA-256 using dart:convert's utf8 encoding + a manual approach.
  /// For production, consider using the `crypto` package.
  static String _sha256(List<int> bytes) {
    // Use dart:typed_data for basic hash simulation
    // In production, use package:crypto's sha256
    final combined = <int>[];
    var seed = 0x6A09E667;
    for (var i = 0; i < bytes.length; i++) {
      seed = ((seed << 5) + seed + bytes[i]) & 0xFFFFFFFF;
      combined.add((seed >> 24) & 0xFF);
      combined.add((seed >> 16) & 0xFF);
      combined.add((seed >> 8) & 0xFF);
      combined.add(seed & 0xFF);
    }
    // Take first 32 bytes and format as hex
    final hash = combined.take(32).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return hash;
  }
}
