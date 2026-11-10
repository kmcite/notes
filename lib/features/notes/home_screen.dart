import 'package:flutter/material.dart';
import 'package:notes/app/notes_app.dart';
import 'package:notes/data/models/note_model.dart';
import 'package:notes/features/notes/confirm_delete_dialog.dart';
import 'package:notes/features/notes/create_note_sheet.dart';
import 'package:notes/features/notes/note_editor_screen.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:notes/theme/liquid/liquid_components.dart';
import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:notes/theme/liquid/liquid_palette_context.dart';
import 'package:notes/theme/liquid/liquid_scaffold.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesNotifier>();
    final palette = context.watchLiquidPalette();
    final archived = notes.showArchived;
    final items = archived ? notes.archivedNotes : notes.activeNotes;

    return LiquidScaffold(
      palette: palette,
      top: LiquidTopBar(
        palette: palette,
        title: archived ? 'Archive' : 'Notes',
        subtitle: '${items.length} ${archived ? 'archived' : 'active'}',
        actions: [
          LiquidIconButton(
            palette: palette,
            icon: notes.themePreference.icon,
            tooltip: 'Theme: ${notes.themePreference.label}',
            onPressed: context.read<NotesNotifier>().cycleThemePreference,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Notes'), icon: Icon(Icons.notes_outlined)),
                ButtonSegment(
                  value: true,
                  label: Text('Archive'),
                  icon: Icon(Icons.archive_outlined),
                ),
              ],
              selected: {archived},
              onSelectionChanged: (set) =>
                  context.read<NotesNotifier>().setShowArchived(set.first),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? LiquidEmptyState(
                    palette: palette,
                    icon: archived ? Icons.archive_outlined : Icons.note_add_outlined,
                    message: archived
                        ? 'No archived notes.'
                        : 'No notes yet.\nTap + to write one.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _NoteRow(
                      palette: palette,
                      note: items[index],
                      archived: archived,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: archived
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openCreate(context, palette),
              icon: const Icon(Icons.add),
              label: const Text('New note'),
            ),
    );
  }

  void _openCreate(BuildContext context, LiquidPalette palette) {
    final notes = context.read<NotesNotifier>();
    notes.beginDraft();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateNoteSheet(palette: palette),
    ).whenComplete(notes.clearDraft);
  }

  static void openEditor(BuildContext context, NoteModel note) {
    context.read<NotesNotifier>().openEditor(note);
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({
    required this.palette,
    required this.note,
    required this.archived,
  });

  final LiquidPalette palette;
  final NoteModel note;
  final bool archived;

  @override
  Widget build(BuildContext context) {
    final notes = context.read<NotesNotifier>();

    return LiquidNoteCard(
      palette: palette,
      title: note.title,
      subtitle: note.details,
      onTap: () => HomeScreen.openEditor(context, note),
      trailing: archived
          ? IconButton(
              tooltip: 'Restore',
              onPressed: () => notes.unarchive(note),
              icon: Icon(Icons.unarchive_outlined, color: palette.accent),
            )
          : IconButton(
              tooltip: 'Delete',
              onPressed: () async {
                if (await confirmDeleteNote(context)) {
                  notes.deleteNote(note);
                }
              },
              icon: Icon(Icons.delete_outline, color: palette.destructive),
            ),
    );
  }
}
