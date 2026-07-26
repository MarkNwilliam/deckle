import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deckle/providers/theme_provider.dart';
import 'package:deckle/providers/pdf_provider.dart';
import 'package:deckle/theme/deckle_theme.dart';

/// Wraps a widget with all required providers and MaterialApp for testing.
Widget buildTestable({
  required Widget child,
  ThemeProvider? themeProvider,
  PdfProvider? pdfProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: themeProvider ?? ThemeProvider()),
      ChangeNotifierProvider.value(value: pdfProvider ?? PdfProvider()),
    ],
    child: MaterialApp(
      theme: DeckleTheme.light(),
      darkTheme: DeckleTheme.dark(),
      home: child,
    ),
  );
}
