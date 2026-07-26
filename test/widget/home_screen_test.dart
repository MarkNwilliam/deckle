import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/screens/home/home_screen.dart';
import 'package:deckle/services/storage_service.dart';
import 'test_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_home_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
    await StorageService.clearRecent();
  });

  tearDown(() async {
    await StorageService.clearRecent();
  });

  group('HomeScreen', () {
    testWidgets('renders app bar with "Deckle" title', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Deckle'), findsWidgets);
    });

    testWidgets('shows "Tools" section header', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Tools'), findsOneWidget);
    });

    testWidgets('shows "Open" action card', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('shows "Merge" action card', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Merge'), findsOneWidget);
    });

    testWidgets('shows "Recent" section header', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Recent'), findsOneWidget);
    });

    testWidgets('shows empty state when no recent files', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No recent files'), findsOneWidget);
      expect(find.text('Open a PDF to get started'), findsOneWidget);
    });

    testWidgets('shows settings icon in app bar', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('shows file open icon', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.file_open_outlined), findsOneWidget);
    });

    testWidgets('shows merge icon', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.merge_type), findsOneWidget);
    });

    testWidgets('shows book icon in empty state', (tester) async {
      await tester.pumpWidget(buildTestable(child: const HomeScreen()));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    });
  });
}
