import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:deckle/theme/deckle_colors.dart';

void main() {
  group('DeckleColors', () {
    // ── Exact hex values — light mode ──
    test('backgroundLight is #F3F0E8', () {
      expect(DeckleColors.backgroundLight, const Color(0xFFF3F0E8));
    });

    test('surfaceLight is #FBF9F4', () {
      expect(DeckleColors.surfaceLight, const Color(0xFFFBF9F4));
    });

    test('textLight is #201D18', () {
      expect(DeckleColors.textLight, const Color(0xFF201D18));
    });

    test('mutedLight is #6E6559', () {
      expect(DeckleColors.mutedLight, const Color(0xFF6E6559));
    });

    test('borderLight is #E2DCCC', () {
      expect(DeckleColors.borderLight, const Color(0xFFE2DCCC));
    });

    test('primaryLight is #2F5D52 (Bookcloth)', () {
      expect(DeckleColors.primaryLight, const Color(0xFF2F5D52));
    });

    test('secondaryLight is #B8873A (Brass)', () {
      expect(DeckleColors.secondaryLight, const Color(0xFFB8873A));
    });

    test('destructiveLight is #AE4B36 (Clay)', () {
      expect(DeckleColors.destructiveLight, const Color(0xFFAE4B36));
    });

    // ── Exact hex values — dark mode ──
    test('backgroundDark is #1B1917', () {
      expect(DeckleColors.backgroundDark, const Color(0xFF1B1917));
    });

    test('surfaceDark is #221F1B', () {
      expect(DeckleColors.surfaceDark, const Color(0xFF221F1B));
    });

    test('textDark is #F0ECE2', () {
      expect(DeckleColors.textDark, const Color(0xFFF0ECE2));
    });

    test('mutedDark is #A69C8C', () {
      expect(DeckleColors.mutedDark, const Color(0xFFA69C8C));
    });

    test('borderDark is #332F27', () {
      expect(DeckleColors.borderDark, const Color(0xFF332F27));
    });

    test('primaryDark is #4E8F80', () {
      expect(DeckleColors.primaryDark, const Color(0xFF4E8F80));
    });

    test('secondaryDark is #D2A24C', () {
      expect(DeckleColors.secondaryDark, const Color(0xFFD2A24C));
    });

    test('destructiveDark is #D97E68', () {
      expect(DeckleColors.destructiveDark, const Color(0xFFD97E68));
    });

    // ── Semantic helpers ──

    group('semantic helpers return correct brightness variants', () {
      test('background()', () {
        expect(DeckleColors.background(Brightness.light),
            DeckleColors.backgroundLight);
        expect(DeckleColors.background(Brightness.dark),
            DeckleColors.backgroundDark);
      });

      test('surface()', () {
        expect(DeckleColors.surface(Brightness.light),
            DeckleColors.surfaceLight);
        expect(
            DeckleColors.surface(Brightness.dark), DeckleColors.surfaceDark);
      });

      test('text()', () {
        expect(DeckleColors.text(Brightness.light), DeckleColors.textLight);
        expect(DeckleColors.text(Brightness.dark), DeckleColors.textDark);
      });

      test('muted()', () {
        expect(DeckleColors.muted(Brightness.light), DeckleColors.mutedLight);
        expect(DeckleColors.muted(Brightness.dark), DeckleColors.mutedDark);
      });

      test('border()', () {
        expect(DeckleColors.border(Brightness.light), DeckleColors.borderLight);
        expect(DeckleColors.border(Brightness.dark), DeckleColors.borderDark);
      });

      test('primary()', () {
        expect(
            DeckleColors.primary(Brightness.light), DeckleColors.primaryLight);
        expect(DeckleColors.primary(Brightness.dark), DeckleColors.primaryDark);
      });

      test('secondary()', () {
        expect(DeckleColors.secondary(Brightness.light),
            DeckleColors.secondaryLight);
        expect(DeckleColors.secondary(Brightness.dark),
            DeckleColors.secondaryDark);
      });

      test('destructive()', () {
        expect(DeckleColors.destructive(Brightness.light),
            DeckleColors.destructiveLight);
        expect(DeckleColors.destructive(Brightness.dark),
            DeckleColors.destructiveDark);
      });
    });

    // ── Sanity checks ──
    test('all light colors are opaque (alpha = 1.0)', () {
      final colors = [
        DeckleColors.backgroundLight,
        DeckleColors.surfaceLight,
        DeckleColors.textLight,
        DeckleColors.mutedLight,
        DeckleColors.borderLight,
        DeckleColors.primaryLight,
        DeckleColors.secondaryLight,
        DeckleColors.destructiveLight,
      ];
      for (final c in colors) {
        expect(c.a, closeTo(1.0, 0.01), reason: 'Alpha should be fully opaque');
      }
    });

    test('all dark colors are opaque (alpha = 1.0)', () {
      final colors = [
        DeckleColors.backgroundDark,
        DeckleColors.surfaceDark,
        DeckleColors.textDark,
        DeckleColors.mutedDark,
        DeckleColors.borderDark,
        DeckleColors.primaryDark,
        DeckleColors.secondaryDark,
        DeckleColors.destructiveDark,
      ];
      for (final c in colors) {
        expect(c.a, closeTo(1.0, 0.01), reason: 'Alpha should be fully opaque');
      }
    });
  });
}
