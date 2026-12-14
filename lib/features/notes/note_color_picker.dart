import 'package:material_ui/material_ui.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/utils/signal.dart';

class NoteColorPicker extends SignalConsumer {
  const NoteColorPicker({
    super.key,
    required this.selected,
    required this.isDark,
    required this.onSelected,
  });

  final NoteColor selected;
  final bool isDark;
  final ValueChanged<NoteColor> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: NoteColor.values.map((c) {
        final fill = c == NoteColor.defaultColor
            ? scheme.surfaceContainerHighest
            : c.color(dark: isDark);
        final selectedRing = selected == c;
        return GestureDetector(
          onTap: () => onSelected(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: selectedRing ? scheme.primary : scheme.outlineVariant,
                width: selectedRing ? 2.5 : 1,
              ),
            ),
            child: c == NoteColor.defaultColor
                ? Icon(Icons.block, size: 16, color: scheme.outline)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
