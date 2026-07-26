import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class DecklePdfDocument {
  final String id;
  final String filePath;
  final String fileName;
  final DateTime openedAt;
  final DateTime? lastModifiedAt;
  final int pageCount;
  final bool isFavorite;
  final String? customLabel;

  DecklePdfDocument({
    String? id,
    required this.filePath,
    required this.fileName,
    DateTime? openedAt,
    this.lastModifiedAt,
    required this.pageCount,
    this.isFavorite = false,
    this.customLabel,
  })  : id = id ?? _uuid.v4(),
        openedAt = openedAt ?? DateTime.now();

  DecklePdfDocument copyWith({
    String? filePath,
    String? fileName,
    int? pageCount,
    bool? isFavorite,
    String? customLabel,
    DateTime? lastModifiedAt,
  }) =>
      DecklePdfDocument(
        id: id,
        filePath: filePath ?? this.filePath,
        fileName: fileName ?? this.fileName,
        openedAt: openedAt,
        lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
        pageCount: pageCount ?? this.pageCount,
        isFavorite: isFavorite ?? this.isFavorite,
        customLabel: customLabel ?? this.customLabel,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'filePath': filePath,
        'fileName': fileName,
        'openedAt': openedAt.toIso8601String(),
        'lastModifiedAt': lastModifiedAt?.toIso8601String(),
        'pageCount': pageCount,
        'isFavorite': isFavorite,
        'customLabel': customLabel,
      };

  factory DecklePdfDocument.fromMap(Map<String, dynamic> m) =>
      DecklePdfDocument(
        id: m['id'] as String,
        filePath: m['filePath'] as String,
        fileName: m['fileName'] as String,
        openedAt: DateTime.parse(m['openedAt'] as String),
        lastModifiedAt: m['lastModifiedAt'] != null
            ? DateTime.parse(m['lastModifiedAt'] as String)
            : null,
        pageCount: m['pageCount'] as int,
        isFavorite: m['isFavorite'] as bool? ?? false,
        customLabel: m['customLabel'] as String?,
      );
}

class PdfPageInfo {
  final int index;
  final double width;
  final double height;
  bool selected;

  PdfPageInfo({
    required this.index,
    required this.width,
    required this.height,
    this.selected = false,
  });
}
