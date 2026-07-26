import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:deckle/providers/theme_provider.dart';
import 'package:deckle/services/storage_service.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('deckle_theme_test_');
    Hive.init(dir.path);
    await StorageService.initForTest();
    await StorageService.setDarkMode(false);
  });

  tearDown(() async {
    await StorageService.setDarkMode(false);
  });

  group('ThemeProvider', () {
    test('defaults to light mode when storage is false', () async {
      await StorageService.setDarkMode(false);
      final provider = ThemeProvider();
      expect(provider.mode, ThemeMode.light);
      expect(provider.isDark, false);
    });

    test('defaults to dark mode when storage is true', () async {
      await StorageService.setDarkMode(true);
      final provider = ThemeProvider();
      expect(provider.mode, ThemeMode.dark);
      expect(provider.isDark, true);
    });

    test('toggle switches from light to dark', () {
      final provider = ThemeProvider();
      expect(provider.isDark, false);
      provider.toggle();
      expect(provider.isDark, true);
      expect(provider.mode, ThemeMode.dark);
    });

    test('toggle switches from dark to light', () async {
      await StorageService.setDarkMode(true);
      final provider = ThemeProvider();
      expect(provider.isDark, true);
      provider.toggle();
      expect(provider.isDark, false);
      expect(provider.mode, ThemeMode.light);
    });

    test('toggle persists to storage', () {
      final provider = ThemeProvider();
      provider.toggle();
      expect(StorageService.isDarkMode, true);
      provider.toggle();
      expect(StorageService.isDarkMode, false);
    });

    test('notifyListeners fires on toggle', () {
      final provider = ThemeProvider();
      var notified = false;
      provider.addListener(() => notified = true);
      provider.toggle();
      expect(notified, true);
    });
  });
}
