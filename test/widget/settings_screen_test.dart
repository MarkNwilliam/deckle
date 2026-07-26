import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/screens/settings/settings_screen.dart';
import 'package:deckle/services/storage_service.dart';
import 'test_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_settings_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
    await StorageService.setDarkMode(false);
  });

  tearDown(() async {
    if (Hive.isBoxOpen('settings')) {
      await StorageService.setDarkMode(false);
      await StorageService.setKenBurns(true);
      await StorageService.setDefaultAspectRatio('9:16');
    }
  });

  group('SettingsScreen', () {
    testWidgets('renders title "Settings"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('shows Appearance section', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('APPEARANCE'), findsOneWidget);
    });

    testWidgets('shows Dark mode toggle', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsWidgets);
    });

    testWidgets('shows Video Export section', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('VIDEO EXPORT'), findsOneWidget);
    });

    testWidgets('shows Default aspect ratio option', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Default aspect ratio'), findsOneWidget);
    });

    testWidgets('shows Ken Burns effect toggle', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Ken Burns effect'), findsOneWidget);
    });

    testWidgets('shows AI Add-ons section after scrolling', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('AI ADD-ONS (OFFLINE)'), findsOneWidget);
    });

    testWidgets('shows all AI add-on tiles after scrolling', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('OCR (Text Recognition)'), findsOneWidget);
      expect(find.text('AI Text Erase'), findsOneWidget);
      expect(find.text('Text-to-Speech'), findsOneWidget);
      expect(find.text('FFmpeg (Video Export)'), findsOneWidget);
    });

    testWidgets('shows About section after scrolling', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('ABOUT'), findsOneWidget);
    });

    testWidgets('shows app version after scrolling', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('v1.0.0'), findsOneWidget);
    });

    testWidgets('shows Clear recent files option after scrolling',
        (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Clear recent files'), findsOneWidget);
    });

    testWidgets('shows "Not loaded" status for AI add-ons', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Not loaded'), findsWidgets);
    });

    testWidgets('shows "Bundled" status for FFmpeg', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final listView = find.byType(ListView);
      await tester.drag(listView, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Bundled'), findsWidgets);
    });

    testWidgets('dark mode toggle is off by default', (tester) async {
      await StorageService.setDarkMode(false);
      await tester.pumpWidget(buildTestable(child: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      final switchWidget = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Dark mode'),
      );
      expect(switchWidget.value, false);
    });
  });
}
