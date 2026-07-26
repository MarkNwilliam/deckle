import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import '../models/transition_style.dart';
import 'tts_service.dart';

class VideoExportService {
  static Future<File> exportPdfToVideo(
    String pdfPath, {
    String aspectRatio = '9:16',
    double secondsPerPage = 5,
    bool kenBurns = false,
    TransitionStyle transition = TransitionStyle.none,
    double transitionDuration = 0.8,
    Map<int, String>? narrationTexts,
    double ttsRate = 0.5,
    void Function(double progress, String message)? onProgress,
  }) async {
    final srcBytes = await File(pdfPath).readAsBytes();
    final rasterizers = await Printing.raster(srcBytes, dpi: 200).toList();
    final totalPages = rasterizers.length;
    if (totalPages == 0) throw Exception('PDF has no pages');

    final tmp = await getTemporaryDirectory();
    final workDir = Directory(
      '${tmp.path}/deckle_video_${DateTime.now().millisecondsSinceEpoch}',
    );
    await workDir.create();

    try {
      final parts = aspectRatio.split(':');
      final targetW = int.parse(parts[0]) * 120;
      final targetH = int.parse(parts[1]) * 120;
      final fps = 25;

      // 1. Render pages to PNGs
      onProgress?.call(0, 'Rendering pages...');
      final imagePaths = <String>[];
      for (var i = 0; i < totalPages; i++) {
        final pngBytes = await rasterizers[i].toPng();
        final imgPath = '${workDir.path}/page_${i.toString().padLeft(4, '0')}.png';
        await File(imgPath).writeAsBytes(pngBytes);
        imagePaths.add(imgPath);
        onProgress?.call(
          (i + 1) / totalPages * 0.15,
          'Rendered page ${i + 1}/$totalPages',
        );
      }

      // 2. Generate TTS audio per page
      final hasNarration = narrationTexts != null && narrationTexts.isNotEmpty;
      final audioDurations = <double>[];
      final audioPaths = <String>[];

      if (hasNarration) {
        onProgress?.call(0.15, 'Generating narration...');
        await TtsService.configure(rate: ttsRate);

        for (var i = 0; i < totalPages; i++) {
          final text = narrationTexts[i + 1];
          if (text != null && text.trim().isNotEmpty) {
            final audioPath = '${workDir.path}/narration_${i.toString().padLeft(4, '0')}.wav';
            await TtsService.synthesizeToFile(text.trim(), outputPath: audioPath);
            audioPaths.add(audioPath);
            final file = File(audioPath);
            final size = await file.length();
            final duration = max(2.0, (size / 32000.0));
            audioDurations.add(duration);
          } else {
            audioPaths.add('');
            audioDurations.add(secondsPerPage);
          }
          onProgress?.call(
            0.15 + (i + 1) / totalPages * 0.25,
            'Narrated page ${i + 1}/$totalPages',
          );
        }
      } else {
        for (var i = 0; i < totalPages; i++) {
          audioDurations.add(secondsPerPage);
          audioPaths.add('');
        }
      }

      // 3. Pad images
      onProgress?.call(0.4, 'Preparing frames...');
      final paddedPaths = <String>[];
      for (var i = 0; i < imagePaths.length; i++) {
        final paddedPath = '${workDir.path}/padded_${i.toString().padLeft(4, '0')}.png';
        final filter =
            'scale=$targetW:$targetH:force_original_aspect_ratio=decrease,'
            'pad=$targetW:$targetH:(ow-iw)/2:(oh-ih)/2:color=white';
        final cmd = '-i "${imagePaths[i]}" -vf "$filter" -y "$paddedPath"';
        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (!ReturnCode.isSuccess(rc)) {
          final log = await session.getAllLogsAsString();
          throw Exception('FFmpeg padding failed: $log');
        }
        paddedPaths.add(paddedPath);
        onProgress?.call(
          0.4 + (i + 1) / paddedPaths.length * 0.15,
          'Prepared ${i + 1}/${paddedPaths.length}',
        );
      }

      // 4. Build per-page video clips, track actual durations
      onProgress?.call(0.55, 'Building scenes...');
      final clipPaths = <String>[];
      final clipDurations = <double>[];
      final rng = Random();

      for (var i = 0; i < paddedPaths.length; i++) {
        final clipPath = '${workDir.path}/clip_${i.toString().padLeft(4, '0')}.mp4';
        final duration = audioDurations[i];
        final totalFrames = (duration * fps).round();

        String vf;
        if (kenBurns) {
          final zoomStart = 1.0;
          final zoomEnd = 1.0 + rng.nextDouble() * 0.15;
          final xRand = rng.nextDouble() * 0.1;
          final yRand = rng.nextDouble() * 0.1;
          vf = "zoompan=z='min($zoomStart+on/$totalFrames*($zoomEnd-$zoomStart),$zoomEnd)':"
              "x='iw/2-(iw/zoom/2)+$xRand*iw*on/$totalFrames':"
              "y='ih/2-(ih/zoom/2)+$yRand*ih*on/$totalFrames':"
              "d=$totalFrames:s=${targetW}x$targetH:fps=$fps,format=yuv420p";
        } else {
          vf = "loop=loop=$totalFrames:size=1:start=0,fps=$fps,format=yuv420p";
        }

        String cmd;
        if (audioPaths[i].isNotEmpty && await File(audioPaths[i]).exists()) {
          cmd = '-i "${paddedPaths[i]}" -i "${audioPaths[i]}" '
              '-vf "$vf" -c:v libx264 -preset fast -crf 23 -c:a aac -b:a 128k '
              '-shortest -t $duration -y "$clipPath"';
        } else {
          cmd = '-i "${paddedPaths[i]}" -vf "$vf" '
              '-c:v libx264 -preset fast -crf 23 -an '
              '-t $duration -y "$clipPath"';
        }

        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (!ReturnCode.isSuccess(rc)) {
          final log = await session.getAllLogsAsString();
          throw Exception('FFmpeg clip $i failed: $log');
        }

        // Get actual clip duration via ffprobe
        final actualDuration = await _probeDuration(clipPath) ?? duration;
        clipPaths.add(clipPath);
        clipDurations.add(actualDuration);

        onProgress?.call(
          0.55 + (i + 1) / paddedPaths.length * 0.2,
          'Built scene ${i + 1}/${paddedPaths.length}',
        );
      }

      // 5. Assemble
      onProgress?.call(0.75, 'Assembling video...');
      final outputPath = '${workDir.path}/output.mp4';

      if (transition.hasTransition && clipPaths.length > 1) {
        await _assembleWithTransitions(
          clipPaths: clipPaths,
          clipDurations: clipDurations,
          outputPath: outputPath,
          transition: transition,
          transitionDuration: transitionDuration,
          fps: fps,
        );
      } else {
        final listFile = File('${workDir.path}/concat.txt');
        final sb = StringBuffer();
        for (final p in clipPaths) {
          sb.writeln("file '$p'");
        }
        await listFile.writeAsString(sb.toString());

        final hasAudio = audioPaths.any((a) => a.isNotEmpty);
        final aFlag = hasAudio ? '-c:a aac -b:a 128k' : '-an';
        final cmd = '-f concat -safe 0 -i "${listFile.path}" '
            '-c:v libx264 -preset medium -crf 23 $aFlag -movflags +faststart -y "$outputPath"';
        final session = await FFmpegKit.execute(cmd);
        final rc = await session.getReturnCode();
        if (!ReturnCode.isSuccess(rc)) {
          final log = await session.getAllLogsAsString();
          throw Exception('FFmpeg concat failed: $log');
        }
      }

      onProgress?.call(0.95, 'Finalizing...');
      final docDir = await getApplicationDocumentsDirectory();
      final finalPath =
          '${docDir.path}/deckle_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final outputFile = await File(outputPath).copy(finalPath);

      onProgress?.call(1.0, 'Done');
      return outputFile;
    } finally {
      try {
        await workDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  static Future<double?> _probeDuration(String videoPath) async {
    try {
      final session = await FFmpegKit.execute(
        '-i "$videoPath" -f null -',
      );
      final log = await session.getAllLogsAsString() ?? '';
      final match = RegExp(r'Duration:\s(\d+):(\d+):(\d+\.\d+)').firstMatch(log);
      if (match != null) {
        final h = int.parse(match.group(1)!);
        final m = int.parse(match.group(2)!);
        final s = double.parse(match.group(3)!);
        return h * 3600 + m * 60 + s;
      }
    } catch (_) {}
    return null;
  }

  static Future<void> _assembleWithTransitions({
    required List<String> clipPaths,
    required List<double> clipDurations,
    required String outputPath,
    required TransitionStyle transition,
    required double transitionDuration,
    required int fps,
  }) async {
    final n = clipPaths.length;
    final td = transitionDuration;

    final inputs = StringBuffer();
    for (var i = 0; i < n; i++) {
      inputs.write('-i "${clipPaths[i]}" ');
    }

    // Calculate xfade offsets: each transition offset = sum of prior clip durations - prior transitions
    final offsets = <double>[];
    double cumulative = 0;
    for (var i = 0; i < n - 1; i++) {
      cumulative += clipDurations[i];
      offsets.add(cumulative - td * i);
    }

    final filters = StringBuffer();
    String lastLabel = '[0:v]';

    for (var i = 1; i < n; i++) {
      final outLabel = i < n - 1 ? '[v$i]' : '[vout]';
      final xfadeName = transition.ffmpegName;
      final offset = offsets[i - 1];

      filters.write(
        '$lastLabel[$i:v]xfade=transition=$xfadeName:duration=$td:'
        'offset=${offset.toStringAsFixed(3)}$outLabel;',
      );
      lastLabel = outLabel;
    }

    final filterStr = filters.toString().replaceFirst(RegExp(r';$'), '');

    final cmd = '$inputs-filter_complex "$filterStr" '
        '-map "[vout]" -c:v libx264 -preset medium -crf 23 '
        '-movflags +faststart -y "$outputPath"';

    final session = await FFmpegKit.execute(cmd);
    final rc = await session.getReturnCode();
    if (!ReturnCode.isSuccess(rc)) {
      final log = await session.getAllLogsAsString();
      throw Exception('FFmpeg transitions failed: $log');
    }
  }
}
