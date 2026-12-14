import 'package:material_ui/material_ui.dart';
import 'package:notes/business/home_query.dart';
import 'package:notes/business/note_editor.dart';
import 'package:notes/business/notes_selection.dart';
import 'package:notes/business/notes_store.dart';
import 'package:notes/business/theme_controller.dart';
import 'package:notes/features/notes/confirm_delete_dialog.dart';
import 'package:notes/features/notes/home_drawer.dart';
import 'package:notes/features/notes/home_toolbar.dart';
import 'package:notes/features/notes/note_compose_screen.dart';
import 'package:notes/features/notes/widgets/note_card.dart';
import 'package:notes/main.dart';
import 'package:notes/models/home_filter.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/models/note_model.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static void openEditor(BuildContext context, NoteModel note) {
    noteEditorProvider(context).open(note);
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const NoteComposeScreen()),
    );
  }

  static void openCompose(BuildContext context) {
    noteEditorProvider(context).openNew();
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const NoteComposeScreen()),
    );
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return _HomeBody(
      scaffoldKey: _scaffoldKey,
      onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
    );
  }
}

class _HomeBody extends SignalConsumer {
  const _HomeBody({
    required this.scaffoldKey,
    required this.onOpenDrawer,
  });

  final GlobalKey<ScaffoldState> scaffoldKey;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final query = context.call(homeQueryProvider);
    final selection = context.call(notesSelectionProvider);
    final store = context.call(notesStoreProvider);
    final theme = context.call(themeControllerProvider);
    final filter = query.homeFilter;
    final pinned = query.visiblePinned;
    final others = query.visibleOthers;
    final hasNotes = pinned.isNotEmpty || others.isNotEmpty;
    final isDark = theme.isDark(context);
    final selecting = selection.isSelecting;

    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selecting) selection.clear();
      },
      child: Scaffold(
        key: scaffoldKey,
        drawer: selecting ? null : const HomeDrawer(),
        body: Column(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: HomeToolbar(
                key: ValueKey(selecting),
                onOpenDrawer: onOpenDrawer,
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: filter == HomeFilter.trash && hasNotes && !selecting
                  ? Padding(
                      key: const ValueKey('empty-bin'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            if (await confirmEmptyTrash(context)) {
                              await store.emptyTrash();
                            }
                          },
                          icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                          label: const Text('Empty bin'),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no-bin')),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.02),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: !hasNotes
                    ? _EmptyState(key: ValueKey('empty-$filter'), filter: filter)
                    : _NotesSections(
                        key: ValueKey(
                          'notes-$filter-${query.gridView}-${pinned.length}-${others.length}',
                        ),
                        isDark: isDark,
                        pinned: pinned,
                        others: others,
                        gridView: query.gridView,
                        selecting: selecting,
                      ),
              ),
            ),
          ],
        ),
        floatingActionButton: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: filter == HomeFilter.notes && !selecting
              ? FloatingActionButton.extended(
                  key: const ValueKey('fab'),
                  onPressed: () => HomeScreen.openCompose(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Note'),
                )
              : const SizedBox.shrink(key: ValueKey('no-fab')),
        ),
      ),
    );
  }
}

class _EmptyState extends SignalConsumer {
  const _EmptyState({super.key, required this.filter});

  final HomeFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final message = switch (filter) {
      HomeFilter.notes => 'Notes you add appear here',
      HomeFilter.archive => 'Archived notes live here',
      HomeFilter.trash => 'Bin is empty',
    };
    final hint = switch (filter) {
      HomeFilter.notes => 'Tap + to create your first note',
      HomeFilter.archive => 'Long-press a note to archive it',
      HomeFilter.trash => 'Deleted notes show up for a while',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(filter.icon, size: 40, color: scheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesSections extends SignalConsumer {
  const _NotesSections({
    super.key,
    required this.isDark,
    required this.pinned,
    required this.others,
    required this.gridView,
    required this.selecting,
  });

  final bool isDark;
  final List<NoteModel> pinned;
  final List<NoteModel> others;
  final bool gridView;
  final bool selecting;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        if (pinned.isNotEmpty) ...[
          const _SectionHeader(label: 'Pinned'),
          _sectionBody(pinned),
        ],
        if (others.isNotEmpty) ...[
          if (pinned.isNotEmpty) const _SectionHeader(label: 'Others'),
          _sectionBody(others),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
      ],
    );
  }

  Widget _sectionBody(List<NoteModel> items) {
    if (gridView) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.92,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => _NoteRow(
              key: ValueKey('note-${items[index].id}'),
              note: items[index],
              isDark: isDark,
              compact: true,
              selecting: selecting,
            ),
            childCount: items.length,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      sliver: SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _NoteRow(
          key: ValueKey('note-${items[index].id}'),
          note: items[index],
          isDark: isDark,
          compact: false,
          selecting: selecting,
        ),
      ),
    );
  }
}

class _SectionHeader extends SignalConsumer {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 16, 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _NoteRow extends SignalConsumer {
  const _NoteRow({
    super.key,
    required this.note,
    required this.isDark,
    required this.compact,
    required this.selecting,
  });

  final NoteModel note;
  final bool isDark;
  final bool compact;
  final bool selecting;

  Color? get _cardColor {
    if (note.color == NoteColor.defaultColor) return null;
    return note.color.color(dark: isDark);
  }

  @override
  Widget build(BuildContext context) {
    final selection = context.call(notesSelectionProvider);
    final selected = selection.isNoteSelected(note);

    return NoteCard(
      title: note.title,
      subtitle: note.cardPreview,
      pinned: note.pinned,
      selected: selected,
      maxPreviewLines: compact ? 6 : 3,
      backgroundColor: _cardColor,
      onTap: () {
        if (selecting) {
          selection.toggle(note);
        } else {
          HomeScreen.openEditor(context, note);
        }
      },
      onLongPress: selecting
          ? () => selection.toggle(note)
          : () => selection.start(note),
    );
  }
}
