import 'package:material_ui/material_ui.dart';
import 'package:notes/business/home_query.dart';
import 'package:notes/business/notes_selection.dart';
import 'package:notes/business/theme_controller.dart';
import 'package:notes/features/notes/confirm_delete_dialog.dart';
import 'package:notes/features/notes/home_search_field.dart';
import 'package:notes/features/notes/note_color_picker.dart';
import 'package:notes/features/notes/settings_sheet.dart';
import 'package:notes/features/notes/sort_sheet.dart';
import 'package:notes/models/home_filter.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

class HomeToolbar extends SignalConsumer {
  const HomeToolbar({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  static const double _barHeight = HomeSearchField.toolbarHeight;
  static const double _sideTap = 40;
  static const double _inlineTap = 36;

  @override
  Widget build(BuildContext context) {
    final selection = context.call(notesSelectionProvider);
    if (selection.isSelecting) {
      return const _SelectionToolbar();
    }
    return _SearchToolbar(onOpenDrawer: onOpenDrawer);
  }
}

class _SearchToolbar extends SignalConsumer {
  const _SearchToolbar({required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final query = context.call(homeQueryProvider);
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: SizedBox(
          height: HomeToolbar._barHeight,
          child: Row(
            children: [
              _ToolbarIcon(
                size: HomeToolbar._sideTap,
                tooltip: 'Menu',
                icon: Icons.menu,
                color: scheme.onSurface,
                onPressed: onOpenDrawer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HomeSearchField(
                  onChanged: query.setSearchQuery,
                  trailing: [
                    _ToolbarIcon(
                      size: HomeToolbar._inlineTap,
                      tooltip: query.gridView ? 'List view' : 'Grid view',
                      icon: query.gridView ? Icons.view_list : Icons.grid_view,
                      color: scheme.onSurface,
                      onPressed: query.toggleGridView,
                    ),
                    _ToolbarIcon(
                      size: HomeToolbar._inlineTap,
                      tooltip: 'Sort: ${query.noteSort.label}',
                      icon: Icons.sort,
                      color: scheme.onSurface,
                      onPressed: () => showSortSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ToolbarIcon(
                size: HomeToolbar._sideTap,
                tooltip: 'Settings',
                icon: Icons.account_circle_outlined,
                color: scheme.onSurface,
                onPressed: () => showSettingsSheet(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionToolbar extends SignalConsumer {
  const _SelectionToolbar();

  @override
  Widget build(BuildContext context) {
    final selection = context.call(notesSelectionProvider);
    final query = context.call(homeQueryProvider);
    final theme = context.call(themeControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final filter = query.homeFilter;
    final pinned = selection.selectedAllPinned;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Material(
          color: scheme.secondaryContainer.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: HomeToolbar._barHeight,
            child: Row(
              children: [
                _ToolbarIcon(
                  size: HomeToolbar._sideTap,
                  tooltip: 'Clear selection',
                  icon: Icons.close,
                  color: scheme.onSecondaryContainer,
                  onPressed: selection.clear,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${selection.selectedCount} selected',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (filter != HomeFilter.trash)
                  _ToolbarIcon(
                    size: HomeToolbar._sideTap,
                    tooltip: pinned ? 'Unpin' : 'Pin',
                    icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
                    color: scheme.onSecondaryContainer,
                    onPressed: selection.togglePinSelected,
                  ),
                if (filter != HomeFilter.trash)
                  _ToolbarIcon(
                    size: HomeToolbar._sideTap,
                    tooltip: 'Color',
                    icon: Icons.palette_outlined,
                    color: scheme.onSecondaryContainer,
                    onPressed: () => _showColorSheet(
                      context,
                      selection,
                      theme.isDark(context),
                    ),
                  ),
                ..._filterActions(
                  context,
                  selection,
                  scheme.onSecondaryContainer,
                  scheme.error,
                  filter,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _filterActions(
    BuildContext context,
    NotesSelection selection,
    Color foreground,
    Color danger,
    HomeFilter filter,
  ) {
    return switch (filter) {
      HomeFilter.notes => [
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Archive',
          icon: Icons.archive_outlined,
          color: foreground,
          onPressed: selection.archiveSelected,
        ),
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Move to bin',
          icon: Icons.delete_outline,
          color: danger,
          onPressed: () async {
            if (await confirmMoveToTrash(context)) {
              selection.trashSelected();
            }
          },
        ),
      ],
      HomeFilter.archive => [
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Unarchive',
          icon: Icons.unarchive_outlined,
          color: foreground,
          onPressed: selection.unarchiveSelected,
        ),
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Move to bin',
          icon: Icons.delete_outline,
          color: danger,
          onPressed: () async {
            if (await confirmMoveToTrash(context)) {
              selection.trashSelected();
            }
          },
        ),
      ],
      HomeFilter.trash => [
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Restore',
          icon: Icons.restore,
          color: foreground,
          onPressed: selection.restoreSelected,
        ),
        _ToolbarIcon(
          size: HomeToolbar._sideTap,
          tooltip: 'Delete forever',
          icon: Icons.delete_forever,
          color: danger,
          onPressed: () async {
            if (await confirmDeleteForever(context)) {
              await selection.deleteSelectedPermanently();
            }
          },
        ),
      ],
    };
  }

  Future<void> _showColorSheet(
    BuildContext context,
    NotesSelection selection,
    bool isDark,
  ) async {
    final selected = selection.selectedNotes;
    final current = selected.length == 1
        ? selected.first.color
        : NoteColor.defaultColor;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => _SelectionColorSheet(
        selected: current,
        isDark: isDark,
        onSelected: (color) {
          selection.setColorSelected(color);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _SelectionColorSheet extends SignalConsumer {
  const _SelectionColorSheet({
    required this.selected,
    required this.isDark,
    required this.onSelected,
  });

  final NoteColor selected;
  final bool isDark;
  final ValueChanged<NoteColor> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Color', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          NoteColorPicker(
            selected: selected,
            isDark: isDark,
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }
}

class _ToolbarIcon extends SignalConsumer {
  const _ToolbarIcon({
    required this.size,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final double size;
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: HomeToolbar._barHeight,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(
          width: size,
          height: HomeToolbar._barHeight,
        ),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: HomeSearchField.iconSize, color: color),
      ),
    );
  }
}
