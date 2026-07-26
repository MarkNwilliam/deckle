import 'package:flutter/material.dart';
import 'deckle_colors.dart';

class DeckleTheme {
  DeckleTheme._();

  static const String _displayFont = 'SpaceGrotesk';
  static const String _bodyFont = 'IBMPlexSans';
  static const String _monoFont = 'IBMPlexMono';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final colors = _ColorScheme(brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: isLight ? Colors.white : Colors.black,
        secondary: colors.secondary,
        onSecondary: isLight ? Colors.white : Colors.black,
        error: colors.destructive,
        onError: Colors.white,
        surface: colors.surface,
        onSurface: colors.text,
      ),
      dividerColor: colors.border,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _displayFont,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colors.text,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: isLight ? Colors.white : Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: _bodyFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          side: BorderSide(color: colors.primary),
          textStyle: const TextStyle(
            fontFamily: _bodyFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: const TextStyle(
            fontFamily: _bodyFont,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(
          fontFamily: _bodyFont,
          fontSize: 15,
          color: colors.muted,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: isLight ? Colors.white : Colors.black,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.background,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.background,
        indicatorColor: colors.primary.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _bodyFont,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colors.primary : colors.muted,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? const Color(0xFF201D18) : const Color(0xFFF0ECE2),
        contentTextStyle: TextStyle(
          fontFamily: _bodyFont,
          fontSize: 14,
          color: isLight ? const Color(0xFFF0ECE2) : const Color(0xFF201D18),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      iconTheme: IconThemeData(color: colors.text, size: 22),
      textTheme: _buildTextTheme(colors),
    );
  }

  static TextTheme _buildTextTheme(_ColorScheme c) => TextTheme(
        displayLarge: TextStyle(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w700,
          fontSize: 32,
          color: c.text,
        ),
        displayMedium: TextStyle(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
          fontSize: 28,
          color: c.text,
        ),
        displaySmall: TextStyle(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
          fontSize: 24,
          color: c.text,
        ),
        headlineMedium: TextStyle(
          fontFamily: _displayFont,
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: c.text,
        ),
        titleLarge: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: c.text,
        ),
        titleMedium: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: c.text,
        ),
        bodyLarge: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: c.text,
        ),
        bodyMedium: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w400,
          fontSize: 15,
          color: c.text,
        ),
        bodySmall: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w400,
          fontSize: 13,
          color: c.muted,
        ),
        labelLarge: TextStyle(
          fontFamily: _bodyFont,
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: c.primary,
        ),
        labelSmall: TextStyle(
          fontFamily: _monoFont,
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: c.muted,
        ),
      );
}

class _ColorScheme {
  final Brightness brightness;
  _ColorScheme(this.brightness);

  Color get background => DeckleColors.background(brightness);
  Color get surface => DeckleColors.surface(brightness);
  Color get text => DeckleColors.text(brightness);
  Color get muted => DeckleColors.muted(brightness);
  Color get border => DeckleColors.border(brightness);
  Color get primary => DeckleColors.primary(brightness);
  Color get secondary => DeckleColors.secondary(brightness);
  Color get destructive => DeckleColors.destructive(brightness);
}
