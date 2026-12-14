import 'package:material_ui/material_ui.dart';
import 'package:notes/utils/signal.dart';

/// Toolbar search bar with inline trailing icon actions (Material 3).
class HomeSearchField extends SignalConsumer {
  const HomeSearchField({
    super.key,
    required this.onChanged,
    this.trailing = const [],
    this.hintText = 'Search',
  });

  static const double toolbarHeight = 44;
  static const double cornerRadius = 8;
  static const double iconSize = 20;

  final ValueChanged<String> onChanged;
  final List<Widget> trailing;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: toolbarHeight,
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(Icons.search, size: iconSize, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: onChanged,
                textAlignVertical: TextAlignVertical.center,
                style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
                decoration: InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  hintText: hintText,
                  hintStyle: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (trailing.isNotEmpty) ...trailing,
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
