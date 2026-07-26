import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static TextRecognizer? _recognizer;

  static TextRecognizer get recognizer {
    _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    return _recognizer!;
  }

  static Future<String> fromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final result = await recognizer.processImage(inputImage);
    return result.text;
  }

  static void dispose() {
    _recognizer?.close();
    _recognizer = null;
  }
}
