import 'package:flutter/material.dart';

class SettingsService {
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(
    ThemeMode.dark,
  );
  static final ValueNotifier<String> language = ValueNotifier('EN');

  static void toggleTheme() {
    themeMode.value = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  static void setLanguage(String lang) {
    language.value = lang;
  }
}
