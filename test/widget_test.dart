import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/main.dart';
import 'package:deckle/services/storage_service.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_main_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
    await StorageService.setDarkMode(false);
  });

  testWidgets('DeckleApp renders and shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const DeckleApp());
    await tester.pumpAndSettle();
    expect(find.text('Deckle'), findsWidgets);
  });
}
