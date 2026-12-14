import 'package:material_ui/material_ui.dart';

/// Google Keep–style note background colors (index 0 = default / app surface).
enum NoteColor {
  defaultColor,
  coral,
  peach,
  sand,
  mint,
  sage,
  fog,
  lavender,
  blush;

  static NoteColor fromIndex(int index) {
    if (index < 0 || index >= NoteColor.values.length) {
      return NoteColor.defaultColor;
    }
    return NoteColor.values[index];
  }

  Color color({required bool dark}) => switch (this) {
    NoteColor.defaultColor => Colors.transparent,
    NoteColor.coral => dark ? const Color(0xFF5C2B29) : const Color(0xFFFAAFA8),
    NoteColor.peach => dark ? const Color(0xFF5C3C20) : const Color(0xFFF39F76),
    NoteColor.sand => dark ? const Color(0xFF4A4428) : const Color(0xFFFFF8B8),
    NoteColor.mint => dark ? const Color(0xFF1E3D32) : const Color(0xFFE2F6D3),
    NoteColor.sage => dark ? const Color(0xFF2D4036) : const Color(0xFFB4DDD3),
    NoteColor.fog => dark ? const Color(0xFF2A3544) : const Color(0xFFD4E4F7),
    NoteColor.lavender =>
      dark ? const Color(0xFF3A3050) : const Color(0xFFE8D4F8),
    NoteColor.blush => dark ? const Color(0xFF4A2A3A) : const Color(0xFFFCE8E6),
  };
}
