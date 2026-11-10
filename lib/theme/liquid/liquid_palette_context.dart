import 'package:flutter/material.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:provider/provider.dart';

extension LiquidPaletteContext on BuildContext {
  LiquidPalette watchLiquidPalette() =>
      LiquidPalette.resolve(isDark: watch<NotesNotifier>().isDark(this));
}
