import 'package:material_ui/material_ui.dart';
import 'package:notes/models/theme_mode.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

class ThemeController {
  final _preference = signal(ThemeMode.system);

  /// Last manual choice used when system following is turned off.
  ThemeMode _manualFallback = ThemeMode.light;

  ThemeMode get preference => _preference.value;
  ThemeMode get materialThemeMode => _preference.value;

  bool get followsSystem => _preference.value == ThemeMode.system;

  /// Effective light/dark for UI when not following system.
  ThemeMode get manualMode =>
      followsSystem ? _manualFallback : _preference.value;

  bool isDark(BuildContext context) => preference.isPlatformDark(context);

  void setFollowsSystem(bool enabled, {BuildContext? context}) {
    if (enabled) {
      final current = _preference.peek();
      if (current != ThemeMode.system) {
        _manualFallback = current;
      }
      _preference.value = ThemeMode.system;
      return;
    }
    if (_preference.peek() != ThemeMode.system) return;
    // Leave system using the last manual pick, or match the platform now.
    if (context != null) {
      final platformDark =
          MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      _preference.value =
          platformDark ? ThemeMode.dark : ThemeMode.light;
    } else {
      _preference.value = _manualFallback;
    }
  }

  void setManual(ThemeMode mode) {
    assert(mode != ThemeMode.system);
    _manualFallback = mode;
    _preference.value = mode;
  }
}

final themeControllerProvider = provider((f) => ThemeController());
