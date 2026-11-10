import 'package:flutter/material.dart';
import 'package:notes/data/models/note_status.dart';
import 'package:notes/features/notes/confirm_delete_dialog.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:notes/theme/liquid/liquid_components.dart';
import 'package:notes/theme/liquid/liquid_palette_context.dart';
import 'package:notes/theme/liquid/liquid_scaffold.dart';
import 'package:provider/provider.dart';

class NoteEditorScreen extends StatelessWidget {
  const NoteEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesNotifier>();
    final palette = context.watchLiquidPalette();
    final note = notes.editorNote;

    if (note == null) {
      return LiquidScaffold(
        palette: palette,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final dirty = notes.editorDirty;
    final read = context.read<NotesNotifier>();

    return LiquidScaffold(
      palette: palette,
      top: LiquidTopBar(
        palette: palette,
        title: 'Edit note',
        subtitle: dirty ? 'Unsaved changes' : null,
        actions: [
          LiquidIconButton(
            palette: palette,
            icon: Icons.close,
            tooltip: 'Close',
            onPressed: () {
              read.closeEditor();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          LiquidTextField(
            key: ValueKey('editor-title-${note.id}'),
            palette: palette,
            label: 'Title',
            initialValue: note.title,
            onChanged: read.updateEditorTitle,
          ),
          const SizedBox(height: 12),
          LiquidTextField(
            key: ValueKey('editor-details-${note.id}'),
            palette: palette,
            label: 'Details',
            initialValue: note.details,
            minLines: 10,
            maxLines: null,
            onChanged: read.updateEditorDetails,
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Mark complete', style: palette.body),
            value: note.noteStatus == NoteStatus.complete,
            onChanged: (_) => read.toggleEditorStatus(),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: dirty ? read.saveEditor : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              read.archiveEditor();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.archive_outlined),
            label: const Text('Archive'),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () async {
              if (!await confirmDeleteNote(context)) return;
              if (!context.mounted) return;
              read.deleteEditor();
              Navigator.pop(context);
            },
            icon: Icon(Icons.delete_outline, color: palette.destructive),
            label: Text('Delete', style: TextStyle(color: palette.destructive)),
          ),
        ],
      ),
    );
  }
}
