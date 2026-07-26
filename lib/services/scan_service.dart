import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanService {
  static Future<List<String>> scanFromCamera() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      throw Exception('Camera permission denied');
    }
    final images = await CunningDocumentScanner.getPictures(
      scannerSource: ScannerSource.camera,
    );
    return images ?? [];
  }

  static Future<List<String>> scanFromGallery() async {
    final images = await CunningDocumentScanner.getPictures(
      scannerSource: ScannerSource.gallery,
    );
    return images ?? [];
  }

  static Future<List<String>> scanFromBoth() async {
    final permission = await Permission.camera.request();
    if (!permission.isGranted) {
      throw Exception('Camera permission denied');
    }
    final images = await CunningDocumentScanner.getPictures(
      scannerSource: ScannerSource.cameraAndGallery,
    );
    return images ?? [];
  }
}
