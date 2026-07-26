import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/widgets/deckle_card.dart';
import 'package:deckle/models/pdf_document.dart';
import 'package:deckle/services/storage_service.dart';
import 'test_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_card_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
    await StorageService.setDarkMode(false);
  });

  group('DeckleActionCard', () {
    testWidgets('renders icon and label', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleActionCard(
              icon: Icons.star,
              label: 'Test',
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleActionCard(
              icon: Icons.star,
              label: 'Tap Me',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tap Me'));
      expect(tapped, true);
    });

    testWidgets('renders without crashing when onTap is null', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleActionCard(
              icon: Icons.star,
              label: 'No Tap',
            ),
          ),
        ),
      );
      expect(find.text('No Tap'), findsOneWidget);
    });
  });

  group('DeckleRecentTile', () {
    testWidgets('shows file name and page count', (tester) async {
      final doc = DecklePdfDocument(
        id: 'test-1',
        filePath: '/tmp/report.pdf',
        fileName: 'report.pdf',
        openedAt: DateTime(2026, 7, 25),
        pageCount: 12,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
              onDelete: () {},
              onShare: () {},
            ),
          ),
        ),
      );
      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.textContaining('12'), findsWidgets);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      final doc = DecklePdfDocument(
        id: 'test-2',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 1,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('test.pdf'));
      expect(tapped, true);
    });

    testWidgets('shows share icon', (tester) async {
      final doc = DecklePdfDocument(
        id: 'test-3',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 1,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
              onShare: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    });

    testWidgets('shows delete icon', (tester) async {
      final doc = DecklePdfDocument(
        id: 'test-4',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 1,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
              onDelete: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('calls onDelete when delete icon tapped', (tester) async {
      var deleted = false;
      final doc = DecklePdfDocument(
        id: 'test-5',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 1,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.delete_outline));
      expect(deleted, true);
    });

    testWidgets('calls onShare when share icon tapped', (tester) async {
      var shared = false;
      final doc = DecklePdfDocument(
        id: 'test-6',
        filePath: '/tmp/test.pdf',
        fileName: 'test.pdf',
        pageCount: 1,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
              onShare: () => shared = true,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.share_outlined));
      expect(shared, true);
    });

    testWidgets('shows page count in tile', (tester) async {
      final doc = DecklePdfDocument(
        id: 'test-7',
        filePath: '/tmp/big.pdf',
        fileName: 'big.pdf',
        pageCount: 99,
      );

      await tester.pumpWidget(
        buildTestable(
          child: Scaffold(
            body: DeckleRecentTile(
              document: doc,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.text('99'), findsOneWidget);
    });
  });
}
