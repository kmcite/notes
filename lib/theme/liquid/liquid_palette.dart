import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Light / dark liquid palettes (no accent variants).
@immutable
class LiquidPalette {
  const LiquidPalette._({
    required this.isDark,
    required this.canvasTop,
    required this.canvasBottom,
    required this.glassFill,
    required this.glassStroke,
    required this.label,
    required this.secondary,
    required this.tertiary,
    required this.separator,
    required this.shadow,
    required this.destructive,
    required this.accent,
    required this.fieldFill,
  });

  final bool isDark;
  final Color canvasTop;
  final Color canvasBottom;
  final Color glassFill;
  final Color glassStroke;
  final Color label;
  final Color secondary;
  final Color tertiary;
  final Color separator;
  final Color shadow;
  final Color destructive;
  final Color accent;
  final Color fieldFill;

  static const light = LiquidPalette._(
    isDark: false,
    canvasTop: Color(0xFFECEFF4),
    canvasBottom: Color(0xFFD8DEE9),
    glassFill: Color(0x99FFFFFF),
    glassStroke: Color(0x4D1D2329),
    label: Color(0xFF0D0D0D),
    secondary: Color(0xFF3D3D3D),
    tertiary: Color(0xFF6B6B6B),
    separator: Color(0x331D2329),
    shadow: Color(0x1A101820),
    destructive: Color(0xFFC62828),
    accent: Color(0xFF1565C0),
    fieldFill: Color(0xF5F8FAFC),
  );

  static const dark = LiquidPalette._(
    isDark: true,
    canvasTop: Color(0xFF0A0C10),
    canvasBottom: Color(0xFF141820),
    glassFill: Color(0x99222830),
    glassStroke: Color(0x40FFFFFF),
    label: Color(0xFFF5F5F7),
    secondary: Color(0xFFCACAD0),
    tertiary: Color(0xFF9898A0),
    separator: Color(0x33FFFFFF),
    shadow: Color(0x80000000),
    destructive: Color(0xFFEF5350),
    accent: Color(0xFF64B5F6),
    fieldFill: Color(0xE61A1F28),
  );

  factory LiquidPalette.resolve({required bool isDark}) =>
      isDark ? LiquidPalette.dark : LiquidPalette.light;

  SystemUiOverlayStyle get systemOverlay => isDark
      ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
      : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent);

  TextStyle get largeTitle => TextStyle(
    color: label,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.1,
  );

  TextStyle get title => TextStyle(
    color: label,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  TextStyle get body => TextStyle(
    color: label,
    fontSize: 16,
    height: 1.4,
  );

  TextStyle get bodySecondary => TextStyle(
    color: secondary,
    fontSize: 15,
    height: 1.35,
  );

  TextStyle get caption => TextStyle(
    color: secondary,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  TextStyle get hint => TextStyle(color: tertiary, fontSize: 16);

  ThemeData toMaterialTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: isDark ? Brightness.dark : Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      textTheme: TextTheme(
        titleLarge: title,
        bodyLarge: body,
        bodyMedium: bodySecondary,
      ),
      dividerColor: separator,
    );
  }
}
