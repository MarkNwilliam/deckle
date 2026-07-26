import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final FlutterTts _tts = FlutterTts();

  static Future<void> configure({
    double rate = 0.5,
    double pitch = 1.0,
    double volume = 1.0,
    String? language,
  }) async {
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.setVolume(volume);
    if (language != null) await _tts.setLanguage(language);
  }

  static Future<File> synthesizeToFile(
    String text, {
    required String outputPath,
  }) async {
    if (text.trim().isEmpty) throw ArgumentError('Text cannot be empty');
    await _tts.synthesizeToFile(text, outputPath, true);
    // Wait for file to appear
    final file = File(outputPath);
    for (var i = 0; i < 50; i++) {
      if (await file.exists()) return file;
      await Future.delayed(const Duration(milliseconds: 100));
    }
    throw Exception('TTS file generation timed out');
  }

  static Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  static void dispose() {
    _tts.stop();
  }
}
