import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfStatsResult {
  final int pageCount;
  final int wordCount;
  final int charCount;
  final int lineCount;
  final String title;
  final String author;
  final String creator;
  final String producer;
  final DateTime? creationDate;
  final DateTime? modificationDate;
  final int fileSizeBytes;
  final bool isEncrypted;
  final bool hasForms;
  final bool hasAnnotations;
  final int bookmarkCount;
  final List<PageInfo> pages;

  PdfStatsResult({
    required this.pageCount,
    required this.wordCount,
    required this.charCount,
    required this.lineCount,
    required this.title,
    required this.author,
    required this.creator,
    required this.producer,
    this.creationDate,
    this.modificationDate,
    required this.fileSizeBytes,
    required this.isEncrypted,
    required this.hasForms,
    required this.hasAnnotations,
    required this.bookmarkCount,
    required this.pages,
  });
}

class PageInfo {
  final int number;
  final double width;
  final double height;
  final int wordCount;
  final int charCount;
  final String orientation;

  PageInfo({
    required this.number,
    required this.width,
    required this.height,
    required this.wordCount,
    required this.charCount,
    required this.orientation,
  });
}

class PdfStatsService {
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

  static Future<PdfStatsResult> analyze(String path) async {
    final file = File(path);
    final srcBytes = await file.readAsBytes();
    final doc = PdfDocument(inputBytes: srcBytes);
    final extractor = PdfTextExtractor(doc);

    final info = doc.documentInformation;
    var totalWords = 0;
    var totalChars = 0;
    final pageInfos = <PageInfo>[];

    for (var i = 0; i < doc.pages.count; i++) {
      final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
      final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
      final chars = text.length;
      totalWords += words;
      totalChars += chars;

      final page = doc.pages[i];
      final orient = page.size.width > page.size.height ? 'Landscape' : 'Portrait';

      pageInfos.add(PageInfo(
        number: i + 1,
        width: page.size.width,
        height: page.size.height,
        wordCount: words,
        charCount: chars,
        orientation: orient,
      ));
    }

    // Count bookmarks
    var bookmarkCount = 0;
    void countBookmarks(PdfBookmarkBase bookmarks) {
      for (var i = 0; i < bookmarks.count; i++) {
        bookmarkCount++;
        final bm = bookmarks[i];
        if (bm.count > 0) {
          countBookmarks(bm);
        }
      }
    }
    countBookmarks(doc.bookmarks);

    final pageCount = doc.pages.count;
    final hasForms = doc.form.fields.count > 0;
    doc.dispose();

    return PdfStatsResult(
      pageCount: pageCount,
      wordCount: totalWords,
      charCount: totalChars,
      lineCount: totalChars > 0 ? totalChars ~/ 80 + pageCount : 0,
      title: info.title,
      author: info.author,
      creator: info.creator,
      producer: info.producer,
      creationDate: info.creationDate,
      modificationDate: info.modificationDate,
      fileSizeBytes: srcBytes.length,
      isEncrypted: false,
      hasForms: hasForms,
      hasAnnotations: false,
      bookmarkCount: bookmarkCount,
      pages: pageInfos,
    );
  }

  /// Generate a text report
  static Future<File> report(String path, {String? outputName}) async {
    final stats = await analyze(path);

    final buf = StringBuffer()
      ..writeln('=== PDF Statistics Report ===')
      ..writeln()
      ..writeln('File: ${p.basename(path)}')
      ..writeln('Size: ${_formatSize(stats.fileSizeBytes)}')
      ..writeln('Pages: ${stats.pageCount}')
      ..writeln('Words: ${stats.wordCount}')
      ..writeln('Characters: ${stats.charCount}')
      ..writeln('Lines (est): ${stats.lineCount}')
      ..writeln()
      ..writeln('--- Metadata ---')
      ..writeln('Title: ${stats.title.isEmpty ? "(none)" : stats.title}')
      ..writeln('Author: ${stats.author.isEmpty ? "(none)" : stats.author}')
      ..writeln('Creator: ${stats.creator.isEmpty ? "(none)" : stats.creator}')
      ..writeln('Producer: ${stats.producer.isEmpty ? "(none)" : stats.producer}')
      ..writeln('Created: ${stats.creationDate ?? "(unknown)"}')
      ..writeln('Modified: ${stats.modificationDate ?? "(unknown)"}')
      ..writeln('Encrypted: ${stats.isEncrypted}')
      ..writeln('Has Forms: ${stats.hasForms}')
      ..writeln('Bookmarks: ${stats.bookmarkCount}')
      ..writeln()
      ..writeln('--- Page Details ---');

    for (final pageInfo in stats.pages) {
      buf.writeln(
        '  Page ${pageInfo.number}: ${pageInfo.width.toStringAsFixed(0)}x${pageInfo.height.toStringAsFixed(0)} (${pageInfo.orientation}) — ${pageInfo.wordCount} words, ${pageInfo.charCount} chars',
      );
    }

    return _writeOutput(
      outputName ?? 'stats_${DateTime.now().millisecondsSinceEpoch}.txt',
      buf.toString().codeUnits,
    );
  }

  static String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
