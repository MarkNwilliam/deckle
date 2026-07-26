import 'package:flutter/material.dart';

class DeckleColors {
  DeckleColors._();

  // ── Light mode ──
  static const Color backgroundLight = Color(0xFFF3F0E8);
  static const Color surfaceLight = Color(0xFFFBF9F4);
  static const Color textLight = Color(0xFF201D18);
  static const Color mutedLight = Color(0xFF6E6559);
  static const Color borderLight = Color(0xFFE2DCCC);
  static const Color primaryLight = Color(0xFF2F5D52);
  static const Color secondaryLight = Color(0xFFB8873A);
  static const Color destructiveLight = Color(0xFFAE4B36);

  // ── Dark mode ──
  static const Color backgroundDark = Color(0xFF1B1917);
  static const Color surfaceDark = Color(0xFF221F1B);
  static const Color textDark = Color(0xFFF0ECE2);
  static const Color mutedDark = Color(0xFFA69C8C);
  static const Color borderDark = Color(0xFF332F27);
  static const Color primaryDark = Color(0xFF4E8F80);
  static const Color secondaryDark = Color(0xFFD2A24C);
  static const Color destructiveDark = Color(0xFFD97E68);

  // ── Semantic helpers ──

  static Color background(Brightness b) =>
      b == Brightness.light ? backgroundLight : backgroundDark;
  static Color surface(Brightness b) =>
      b == Brightness.light ? surfaceLight : surfaceDark;
  static Color text(Brightness b) =>
      b == Brightness.light ? textLight : textDark;
  static Color muted(Brightness b) =>
      b == Brightness.light ? mutedLight : mutedDark;
  static Color border(Brightness b) =>
      b == Brightness.light ? borderLight : borderDark;
  static Color primary(Brightness b) =>
      b == Brightness.light ? primaryLight : primaryDark;
  static Color secondary(Brightness b) =>
      b == Brightness.light ? secondaryLight : secondaryDark;
  static Color destructive(Brightness b) =>
      b == Brightness.light ? destructiveLight : destructiveDark;
}
