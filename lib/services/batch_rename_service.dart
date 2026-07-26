import 'dart:io';
import 'package:path/path.dart' as p;

class BatchRenameResult {
  final String originalPath;
  final String newPath;
  final String originalName;
  final String newName;
  final bool success;
  final String? error;

  BatchRenameResult({
    required this.originalPath,
    required this.newPath,
    required this.originalName,
    required this.newName,
    required this.success,
    this.error,
  });
}

class BatchRenameService {
  /// Rename multiple PDF files according to a pattern.
  ///
  /// [pattern] supports:
  /// - `{prefix}` — replaced with [prefix] value
  /// - `{suffix}` — replaced with [suffix] value
  /// - `{n}` — sequential number (starting from [startNumber])
  /// - `{date}` — current date YYYY-MM-DD
  /// - `{original}` — original filename without extension
  ///
  /// Files are renamed IN-PLACE (same directory).
  static Future<List<BatchRenameResult>> rename({
    required List<String> paths,
    required String pattern,
    String? prefix,
    String? suffix,
    int startNumber = 1,
  }) async {
    final results = <BatchRenameResult>[];
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    for (var i = 0; i < paths.length; i++) {
      final path = paths[i];
      final originalName = p.basenameWithoutExtension(path);
      final ext = p.extension(path);
      final dir = p.dirname(path);

      var newName = pattern
          .replaceAll('{prefix}', prefix ?? '')
          .replaceAll('{suffix}', suffix ?? '')
          .replaceAll('{n}', (startNumber + i).toString().padLeft(3, '0'))
          .replaceAll('{date}', dateStr)
          .replaceAll('{original}', originalName);

      // Clean up double spaces/underscores
      newName = newName.replaceAll(RegExp(r'[_\s]+'), '_').replaceAll(RegExp(r'^_|_$'), '');

      final newPath = p.join(dir, '$newName$ext');

      try {
        if (path == newPath) {
          results.add(BatchRenameResult(
            originalPath: path,
            newPath: newPath,
            originalName: '$originalName$ext',
            newName: '$newName$ext',
            success: true,
          ));
          continue;
        }

        final file = File(path);
        if (!await file.exists()) {
          results.add(BatchRenameResult(
            originalPath: path,
            newPath: newPath,
            originalName: '$originalName$ext',
            newName: '$newName$ext',
            success: false,
            error: 'File not found',
          ));
          continue;
        }

        // Check if target already exists
        if (await File(newPath).exists()) {
          results.add(BatchRenameResult(
            originalPath: path,
            newPath: newPath,
            originalName: '$originalName$ext',
            newName: '$newName$ext',
            success: false,
            error: 'Target file already exists',
          ));
          continue;
        }

        await file.rename(newPath);
        results.add(BatchRenameResult(
          originalPath: path,
          newPath: newPath,
          originalName: '$originalName$ext',
          newName: '$newName$ext',
          success: true,
        ));
      } catch (e) {
        results.add(BatchRenameResult(
          originalPath: path,
          newPath: newPath,
          originalName: '$originalName$ext',
          newName: '$newName$ext',
          success: false,
          error: e.toString(),
        ));
      }
    }

    return results;
  }
}
