import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/screens/tools/merge_screen.dart';
import 'package:deckle/screens/tools/split_screen.dart';
import 'package:deckle/screens/tools/rotate_screen.dart';
import 'package:deckle/screens/tools/watermark_screen.dart';
import 'package:deckle/screens/tools/page_numbers_screen.dart';
import 'package:deckle/screens/tools/crop_screen.dart';
import 'package:deckle/screens/tools/reorder_screen.dart';
import 'package:deckle/screens/tools/metadata_screen.dart';
import 'package:deckle/services/storage_service.dart';
import 'test_helper.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_tools_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
  });

  group('MergeScreen', () {
    testWidgets('renders title "Merge PDFs"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MergeScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Merge PDFs'), findsOneWidget);
    });

    testWidgets('shows instruction text', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MergeScreen()));
      await tester.pumpAndSettle();
      expect(
        find.text('Select 2 or more PDFs to merge'),
        findsOneWidget,
      );
    });

    testWidgets('shows Pick Files button', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MergeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Pick Files'), findsOneWidget);
    });

    testWidgets('shows merge icon', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MergeScreen()));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.merge_type), findsOneWidget);
    });
  });

  group('SplitScreen', () {
    testWidgets('renders title "Split PDF"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const SplitScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Split PDF'), findsOneWidget);
    });
  });

  group('RotateScreen', () {
    testWidgets('renders title "Rotate Pages"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const RotateScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Rotate Pages'), findsOneWidget);
    });

    testWidgets('shows rotation angle options', (tester) async {
      await tester.pumpWidget(buildTestable(child: const RotateScreen()));
      await tester.pumpAndSettle();
      expect(find.text('90°'), findsOneWidget);
      expect(find.text('180°'), findsOneWidget);
      expect(find.text('270°'), findsOneWidget);
    });

    testWidgets('shows Rotation label', (tester) async {
      await tester.pumpWidget(buildTestable(child: const RotateScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Rotation: '), findsOneWidget);
    });
  });

  group('WatermarkScreen', () {
    testWidgets('renders title "Watermark"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const WatermarkScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Watermark'), findsOneWidget);
    });

    testWidgets('shows default watermark text field', (tester) async {
      await tester.pumpWidget(buildTestable(child: const WatermarkScreen()));
      await tester.pumpAndSettle();
      expect(find.text('CONFIDENTIAL'), findsOneWidget);
    });

    testWidgets('shows opacity slider', (tester) async {
      await tester.pumpWidget(buildTestable(child: const WatermarkScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsWidgets);
    });

    testWidgets('shows Apply Watermark button', (tester) async {
      await tester.pumpWidget(buildTestable(child: const WatermarkScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Apply Watermark'), findsOneWidget);
    });
  });

  group('PageNumbersScreen', () {
    testWidgets('renders title "Page Numbers"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const PageNumbersScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Page Numbers'), findsOneWidget);
    });

    testWidgets('shows position label', (tester) async {
      await tester.pumpWidget(buildTestable(child: const PageNumbersScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Position'), findsOneWidget);
    });

    testWidgets('shows all position options', (tester) async {
      await tester.pumpWidget(buildTestable(child: const PageNumbersScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Bottom Center'), findsOneWidget);
      expect(find.text('Bottom Right'), findsOneWidget);
      expect(find.text('Bottom Left'), findsOneWidget);
      expect(find.text('Top Center'), findsOneWidget);
    });

    testWidgets('shows Add Page Numbers button', (tester) async {
      await tester.pumpWidget(buildTestable(child: const PageNumbersScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Add Page Numbers'), findsOneWidget);
    });
  });

  group('CropScreen', () {
    testWidgets('renders title "Crop Page"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const CropScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Crop Page'), findsOneWidget);
    });

    testWidgets('shows margin labels', (tester) async {
      await tester.pumpWidget(buildTestable(child: const CropScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Left:'), findsOneWidget);
      expect(find.textContaining('Top:'), findsOneWidget);
      expect(find.textContaining('Right:'), findsOneWidget);
      expect(find.textContaining('Bottom:'), findsOneWidget);
    });

    testWidgets('shows Apply Crop button', (tester) async {
      await tester.pumpWidget(buildTestable(child: const CropScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Apply Crop'), findsOneWidget);
    });
  });

  group('ReorderScreen', () {
    testWidgets('renders title "Reorder Pages"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const ReorderScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Reorder Pages'), findsOneWidget);
    });
  });

  group('MetadataScreen', () {
    testWidgets('renders title "Document Info"', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MetadataScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Document Info'), findsOneWidget);
    });

    testWidgets('shows input fields for metadata', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MetadataScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Author'), findsOneWidget);
      expect(find.text('Subject'), findsOneWidget);
      expect(find.text('Creator'), findsOneWidget);
    });

    testWidgets('shows Save Metadata button', (tester) async {
      await tester.pumpWidget(buildTestable(child: const MetadataScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Save Metadata'), findsOneWidget);
    });
  });
}
