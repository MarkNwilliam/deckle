import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/screens/editor/editor_screen.dart';
import 'package:deckle/services/storage_service.dart';
import 'test_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_editor_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
  });

  group('EditorScreen', () {
    testWidgets('shows "No document" when no PDF is loaded', (tester) async {
      await tester.pumpWidget(buildTestable(child: const EditorScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No document'), findsOneWidget);
    });

    testWidgets('shows "Open a PDF to begin" message', (tester) async {
      await tester.pumpWidget(buildTestable(child: const EditorScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Open a PDF to begin'), findsOneWidget);
    });
  });
}
