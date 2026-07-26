import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _pageWidth = 595.28;
const _pageHeight = 841.89;
const _margin = 40.0;
const _contentWidth = _pageWidth - 2 * _margin;
const _bodyFontSize = 12.0;
const _lineSpacing = 4.0;

class HtmlToPdfService {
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

  static Future<File> convert(String html, {String? outputName}) async {
    final blocks = _parseBlocks(html);
    final doc = _renderToPdf(blocks);
    final bytes = await doc.save();
    doc.dispose();
    return _writeOutput(
      outputName ?? 'html_${DateTime.now().millisecondsSinceEpoch}.pdf',
      bytes,
    );
  }

  static Future<File> convertFile(String htmlPath,
      {String? outputName}) async {
    final html = await File(htmlPath).readAsString();
    return convert(html, outputName: outputName);
  }

  static List<_Block> _parseBlocks(String html) {
    html = html.replaceAll(
        RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false), '');
    html = html.replaceAll(
        RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false), '');
    html = html
        .replaceAll(RegExp(r'<!--[\s\S]*?-->', caseSensitive: false), '');
    html = html.replaceAll(
        RegExp(r'<!DOCTYPE[^>]*>', caseSensitive: false), '');

    html = _decodeEntities(html);
    final blocks = <_Block>[];

    html = html.replaceAllMapped(
      RegExp(r'<hr\s*/?>', caseSensitive: false),
      (m) {
        blocks.add(_Block(_BlockType.hr, []));
        return '';
      },
    );

    for (var level = 1; level <= 6; level++) {
      html = html.replaceAllMapped(
        RegExp(r'<h$level[^>]*>([\s\S]*?)</h$level>', caseSensitive: false),
        (m) {
          final content = _stripTags(m.group(1)!).trim();
          if (content.isNotEmpty) {
            blocks.add(
                _Block(_BlockType.heading, [_Segment(content)], level: level));
          }
          return '';
        },
      );
    }

    html = html.replaceAllMapped(
      RegExp(r'<pre[^>]*>([\s\S]*?)</pre>', caseSensitive: false),
      (m) {
        final content = _stripTags(m.group(1)!);
        if (content.trim().isNotEmpty) {
          blocks.add(_Block(_BlockType.code, [_Segment(content)]));
        }
        return '';
      },
    );

    html = html.replaceAllMapped(
      RegExp(r'<blockquote[^>]*>([\s\S]*?)</blockquote>',
          caseSensitive: false),
      (m) {
        final segments = _parseInline(m.group(1)!);
        if (segments.isNotEmpty) {
          blocks.add(_Block(_BlockType.blockquote, segments));
        }
        return '';
      },
    );

    html = html.replaceAllMapped(
      RegExp(r'<p[^>]*>([\s\S]*?)</p>', caseSensitive: false),
      (m) {
        final segments = _parseInline(m.group(1)!);
        if (segments.isNotEmpty) {
          blocks.add(_Block(_BlockType.paragraph, segments));
        }
        return '';
      },
    );

    html = html.replaceAllMapped(
      RegExp(r'<li[^>]*>([\s\S]*?)</li>', caseSensitive: false),
      (m) {
        final segments = _parseInline(m.group(1)!);
        if (segments.isNotEmpty) {
          blocks.add(_Block(_BlockType.listItem, segments));
        }
        return '';
      },
    );

    html = html.replaceAll(
      RegExp(
        r'</?(?:ul|ol|div|section|article|header|footer|main|nav|'
        r'table|thead|tbody|tfoot|tr|td|th|caption|figure|figcaption|'
        r'dl|dt|dd|details|summary|address|center|span|a|img'
        r'|small|big|sub|sup|abbr|cite|q|ruby|rt|rp|data|time|var'
        r'|kbd|samp|dfn|output)[^>]*>',
        caseSensitive: false,
      ),
      '',
    );

    html = html.replaceAll(
        RegExp(r'<br\s*/?>', caseSensitive: false), '\n');

    final remaining = html.split(RegExp(r'\n\s*\n|\n'));
    for (final chunk in remaining) {
      final text = chunk.trim();
      if (text.isEmpty) continue;

      if (text.contains('<')) {
        final segments = _parseInline(text);
        if (segments.isNotEmpty) {
          blocks.add(_Block(_BlockType.paragraph, segments));
        }
      } else {
        for (final line in text.split('\n')) {
          final trimmed = line.trim();
          if (trimmed.isNotEmpty) {
            blocks.add(_Block(_BlockType.paragraph, [_Segment(trimmed)]));
          }
        }
      }
    }

    return blocks;
  }

  static List<_Segment> _parseInline(String html) {
    final segments = <_Segment>[];
    final tagPattern = RegExp(r'<(/?)(\w+)[^>]*>');
    var pos = 0;
    var bold = false;
    var italic = false;
    var underline = false;
    var strikethrough = false;

    for (final match in tagPattern.allMatches(html)) {
      if (match.start > pos) {
        final text = html.substring(pos, match.start);
        if (text.isNotEmpty) {
          segments.add(_Segment(
            text,
            bold: bold,
            italic: italic,
            underline: underline,
            strikethrough: strikethrough,
          ));
        }
      }

      final isClose = match.group(1) == '/';
      final tag = match.group(2)!.toLowerCase();

      switch (tag) {
        case 'b':
        case 'strong':
          bold = !isClose;
          break;
        case 'i':
        case 'em':
          italic = !isClose;
          break;
        case 'u':
          underline = !isClose;
          break;
        case 's':
        case 'del':
        case 'strike':
          strikethrough = !isClose;
          break;
      }

      pos = match.end;
    }

    if (pos < html.length) {
      final text = html.substring(pos);
      if (text.isNotEmpty) {
        segments.add(_Segment(text));
      }
    }

    if (segments.isEmpty && html.trim().isNotEmpty) {
      segments.add(_Segment(html));
    }

    return segments;
  }

  static String _stripTags(String html) =>
      html.replaceAll(RegExp(r'<[^>]*>'), '');

  static String _decodeEntities(String text) => text
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'");

  static PdfDocument _renderToPdf(List<_Block> blocks) {
    final doc = PdfDocument();
    doc.pages.removeAt(0);
    final ctx = _RenderContext(doc);

    for (final block in blocks) {
      switch (block.type) {
        case _BlockType.heading:
          final size = _headingSize(block.level);
          final textHeight = size + 2;

          if (ctx.y > _margin) ctx.y += size * 0.5;
          if (ctx.y + textHeight > _pageHeight - _margin) ctx.newPage();

          _drawTextBlock(ctx, block.segments, _margin, _contentWidth, size);
          ctx.y += textHeight + _lineSpacing * 2;

        case _BlockType.paragraph:
          final lineHeight = _bodyFontSize + 2;
          ctx.y += _lineSpacing;
          if (ctx.y + lineHeight > _pageHeight - _margin) ctx.newPage();

          _drawTextBlock(
              ctx, block.segments, _margin, _contentWidth, _bodyFontSize);
          ctx.y += _lineSpacing;

        case _BlockType.listItem:
          final lineHeight = _bodyFontSize + 2;
          final bulletFont =
              PdfStandardFont(PdfFontFamily.helvetica, _bodyFontSize);
          final bulletWidth = bulletFont.measureString('•  ').width;

          ctx.y += _lineSpacing / 2;
          if (ctx.y + lineHeight > _pageHeight - _margin) ctx.newPage();

          ctx.graph.drawString('•  ', bulletFont,
              bounds: Rect.fromLTWH(_margin, ctx.y, bulletWidth, lineHeight));

          _drawTextBlock(ctx, block.segments, _margin + bulletWidth,
              _contentWidth - bulletWidth, _bodyFontSize);
          ctx.y += _lineSpacing / 2;

        case _BlockType.hr:
          ctx.y += 10;
          if (ctx.y >= _pageHeight - _margin) ctx.newPage();

          ctx.graph.drawLine(
            PdfPen(PdfColor(180, 180, 180), width: 0.5),
            Offset(_margin, ctx.y),
            Offset(_pageWidth - _margin, ctx.y),
          );
          ctx.y += 10;

        case _BlockType.code:
          ctx.y += _lineSpacing;
          if (ctx.y + _bodyFontSize + 2 > _pageHeight - _margin) {
            ctx.newPage();
          }

          _drawCodeBlock(ctx, block.segments, _margin, _contentWidth, 10);
          ctx.y += _lineSpacing;

        case _BlockType.blockquote:
          final lineHeight = _bodyFontSize + 2;
          ctx.y += _lineSpacing;
          if (ctx.y + lineHeight > _pageHeight - _margin) ctx.newPage();

          ctx.graph.drawLine(
            PdfPen(PdfColor(150, 150, 150), width: 2),
            Offset(_margin + 10, ctx.y),
            Offset(_margin + 10, ctx.y + lineHeight + _lineSpacing),
          );

          _drawTextBlock(ctx, block.segments, _margin + 30,
              _contentWidth - 30, _bodyFontSize);
          ctx.y += _lineSpacing;
      }
    }

    if (doc.pages.count == 0) {
      doc.pages.add();
    }

    return doc;
  }

  static void _drawTextBlock(
    _RenderContext ctx,
    List<_Segment> segments,
    double startX,
    double maxWidth,
    double fontSize,
  ) {
    double cursorX = startX;

    for (final segment in segments) {
      final font = _fontForSegment(segment, fontSize);
      final lines = segment.text.split('\n');

      for (var lineIdx = 0; lineIdx < lines.length; lineIdx++) {
        if (lineIdx > 0) {
          cursorX = startX;
          ctx.y += fontSize + 2;
        }

        final line = lines[lineIdx];
        if (line.isEmpty) continue;

        final tokens = _tokenize(line);
        for (final token in tokens) {
          final trimmed = token.trimRight();
          if (trimmed.isEmpty) continue;

          final tokenSize = font.measureString(trimmed);

          if (cursorX + tokenSize.width > startX + maxWidth &&
              cursorX > startX) {
            cursorX = startX;
            ctx.y += fontSize + 2;
          }

          if (ctx.y + fontSize + 2 > _pageHeight - _margin) {
            ctx.newPage();
            cursorX = startX;
          }

          ctx.graph.drawString(
            trimmed,
            font,
            bounds: Rect.fromLTWH(
                cursorX, ctx.y, tokenSize.width + 1, tokenSize.height),
          );
          cursorX += tokenSize.width;

          if (token.length > trimmed.length) {
            cursorX += font.measureString(' ').width;
          }
        }
      }
    }
  }

  static void _drawCodeBlock(
    _RenderContext ctx,
    List<_Segment> segments,
    double startX,
    double maxWidth,
    double fontSize,
  ) {
    final font = PdfStandardFont(PdfFontFamily.courier, fontSize);

    for (final segment in segments) {
      final lines = segment.text.split('\n');
      for (final line in lines) {
        if (ctx.y + fontSize + 4 > _pageHeight - _margin) {
          ctx.newPage();
        }

        final displayLine = line.isEmpty ? ' ' : line;
        final size = font.measureString(displayLine);

        ctx.graph.drawRectangle(
          bounds: Rect.fromLTWH(
              startX - 5, ctx.y - 2, maxWidth + 10, fontSize + 6),
          brush: PdfSolidBrush(PdfColor(245, 245, 245)),
        );

        ctx.graph.drawString(
          displayLine,
          font,
          bounds: Rect.fromLTWH(
              startX, ctx.y, min(size.width + 1, maxWidth), size.height),
        );
        ctx.y += fontSize + 4;
      }
    }
  }

  static PdfFont _fontForSegment(_Segment segment, double size) {
    PdfFontStyle style = PdfFontStyle.regular;
    if (segment.bold) style = PdfFontStyle.bold;
    if (segment.italic) style = PdfFontStyle.italic;
    if (segment.bold && segment.italic) {
      return PdfStandardFont(PdfFontFamily.helvetica, size,
          style: PdfFontStyle.bold);
    }
    return PdfStandardFont(PdfFontFamily.helvetica, size, style: style);
  }

  static List<String> _tokenize(String text) {
    return RegExp(r'\S+\s*')
        .allMatches(text)
        .map((m) => m.group(0)!)
        .toList();
  }

  static double _headingSize(int level) {
    switch (level) {
      case 1:
        return 24;
      case 2:
        return 20;
      case 3:
        return 16;
      case 4:
        return 14;
      case 5:
        return 12;
      case 6:
        return 10;
      default:
        return 12;
    }
  }
}

class _RenderContext {
  final PdfDocument doc;
  PdfPage? _page;
  PdfGraphics? _graph;
  double y;

  _RenderContext(this.doc) : y = _margin;

  PdfGraphics get graph {
    ensurePage();
    return _graph!;
  }

  void ensurePage() {
    if (_page == null || y >= _pageHeight - _margin) {
      newPage();
    }
  }

  void newPage() {
    _page = doc.pages.add();
    _graph = _page!.graphics;
    y = _margin;
  }
}

class _Block {
  final _BlockType type;
  final List<_Segment> segments;
  final int level;

  _Block(this.type, this.segments, {this.level = 1});
}

class _Segment {
  final String text;
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strikethrough;

  _Segment(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strikethrough = false,
  });
}

enum _BlockType {
  heading,
  paragraph,
  listItem,
  hr,
  code,
  blockquote,
}
