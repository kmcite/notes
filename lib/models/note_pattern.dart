import 'package:material_ui/material_ui.dart';

enum NotePattern {
  none,
  grid,
  dots,
  lines;

  static NotePattern fromIndex(int index) {
    if (index < 0 || index >= NotePattern.values.length) {
      return NotePattern.none;
    }
    return NotePattern.values[index];
  }

  String get label => switch (this) {
    NotePattern.none => 'None',
    NotePattern.grid => 'Grid',
    NotePattern.dots => 'Dots',
    NotePattern.lines => 'Lines',
  };
}

class NotePatternPainter extends CustomPainter {
  NotePatternPainter({
    required this.pattern,
    required this.color,
  });

  final NotePattern pattern;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern == NotePattern.none) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    switch (pattern) {
      case NotePattern.grid:
        const step = 24.0;
        for (var x = 0.0; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (var y = 0.0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
      case NotePattern.dots:
        const step = 20.0;
        for (var x = step / 2; x < size.width; x += step) {
          for (var y = step / 2; y < size.height; y += step) {
            canvas.drawCircle(Offset(x, y), 1.2, paint);
          }
        }
      case NotePattern.lines:
        const step = 28.0;
        for (var y = 0.0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
      case NotePattern.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant NotePatternPainter oldDelegate) =>
      oldDelegate.pattern != pattern || oldDelegate.color != color;
}