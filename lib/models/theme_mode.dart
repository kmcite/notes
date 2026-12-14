import 'package:material_ui/material_ui.dart';

extension ThemeModeX on ThemeMode {
  String get label => switch (this) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  IconData get icon => switch (this) {
    ThemeMode.system => Icons.brightness_auto,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };

  ThemeMode get next => switch (this) {
    ThemeMode.system => ThemeMode.light,
    ThemeMode.light => ThemeMode.dark,
    ThemeMode.dark => ThemeMode.system,
  };

  bool isPlatformDark(BuildContext context) => switch (this) {
    ThemeMode.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    ThemeMode.light => false,
    ThemeMode.dark => true,
  };
}
