import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:deckle/theme/deckle_theme.dart';
import 'package:deckle/theme/deckle_colors.dart';

void main() {
  group('DeckleTheme', () {
    test('light() returns a valid ThemeData', () {
      final theme = DeckleTheme.light();
      expect(theme, isA<ThemeData>());
      expect(theme.brightness, Brightness.light);
    });

    test('dark() returns a valid ThemeData', () {
      final theme = DeckleTheme.dark();
      expect(theme, isA<ThemeData>());
      expect(theme.brightness, Brightness.dark);
    });

    test('light scaffold background matches backgroundLight', () {
      final theme = DeckleTheme.light();
      expect(theme.scaffoldBackgroundColor, DeckleColors.backgroundLight);
    });

    test('dark scaffold background matches backgroundDark', () {
      final theme = DeckleTheme.dark();
      expect(theme.scaffoldBackgroundColor, DeckleColors.backgroundDark);
    });

    test('light colorScheme primary is primaryLight', () {
      final theme = DeckleTheme.light();
      expect(theme.colorScheme.primary, DeckleColors.primaryLight);
    });

    test('dark colorScheme primary is primaryDark', () {
      final theme = DeckleTheme.dark();
      expect(theme.colorScheme.primary, DeckleColors.primaryDark);
    });

    test('light colorScheme secondary is secondaryLight', () {
      final theme = DeckleTheme.light();
      expect(theme.colorScheme.secondary, DeckleColors.secondaryLight);
    });

    test('dark colorScheme secondary is secondaryDark', () {
      final theme = DeckleTheme.dark();
      expect(theme.colorScheme.secondary, DeckleColors.secondaryDark);
    });

    test('light colorScheme error is destructiveLight', () {
      final theme = DeckleTheme.light();
      expect(theme.colorScheme.error, DeckleColors.destructiveLight);
    });

    test('dark colorScheme error is destructiveDark', () {
      final theme = DeckleTheme.dark();
      expect(theme.colorScheme.error, DeckleColors.destructiveDark);
    });

    test('light colorScheme surface is surfaceLight', () {
      final theme = DeckleTheme.light();
      expect(theme.colorScheme.surface, DeckleColors.surfaceLight);
    });

    test('dark colorScheme surface is surfaceDark', () {
      final theme = DeckleTheme.dark();
      expect(theme.colorScheme.surface, DeckleColors.surfaceDark);
    });

    test('light textTheme bodyMedium font is IBMPlexSans', () {
      final theme = DeckleTheme.light();
      expect(theme.textTheme.bodyMedium!.fontFamily, 'IBMPlexSans');
    });

    test('light textTheme displayLarge font is SpaceGrotesk', () {
      final theme = DeckleTheme.light();
      expect(theme.textTheme.displayLarge!.fontFamily, 'SpaceGrotesk');
    });

    test('light textTheme labelSmall font is IBMPlexMono', () {
      final theme = DeckleTheme.light();
      expect(theme.textTheme.labelSmall!.fontFamily, 'IBMPlexMono');
    });

    test('useMaterial3 is enabled', () {
      final theme = DeckleTheme.light();
      expect(theme.useMaterial3, true);
    });

    test('appBar centerTitle is false', () {
      final theme = DeckleTheme.light();
      expect(theme.appBarTheme.centerTitle, false);
    });

    test('cardTheme has rounded corners', () {
      final theme = DeckleTheme.light();
      final shape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, const BorderRadius.all(Radius.circular(12)));
    });

    test('inputDecorationTheme has rounded corners', () {
      final theme = DeckleTheme.light();
      final border = theme.inputDecorationTheme.border as OutlineInputBorder;
      expect(border.borderRadius, const BorderRadius.all(Radius.circular(10)));
    });
  });
}
