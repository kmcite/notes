import 'package:flutter/material.dart';

enum ThemePreference {
  system,
  light,
  dark;

  String get label => switch (this) {
    ThemePreference.system => 'System',
    ThemePreference.light => 'Light',
    ThemePreference.dark => 'Dark',
  };

  IconData get icon => switch (this) {
    ThemePreference.system => Icons.brightness_auto,
    ThemePreference.light => Icons.light_mode,
    ThemePreference.dark => Icons.dark_mode,
  };

  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  ThemePreference get next => switch (this) {
    ThemePreference.system => ThemePreference.light,
    ThemePreference.light => ThemePreference.dark,
    ThemePreference.dark => ThemePreference.system,
  };

  bool isDark(BuildContext context) => switch (this) {
    ThemePreference.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    ThemePreference.light => false,
    ThemePreference.dark => true,
  };
}
