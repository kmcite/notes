import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/actions/navigation_actions.dart';
import 'package:notes/actions/note_actions.dart';
import 'package:notes/models/note.dart';
import 'package:notes/models/note_status.dart';
import 'package:notes/models/note_type.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';

class NoteScreen extends UI {
  final Note note;
  NoteScreen(this.note, {super.key});

  @override
  void init() {
    apply(LoadNoteAction(note));
  }

  @override
  Widget build(BuildContext context) {
    try {
      final note = state.note.note;
      final hasChanges = state.note.hasChanges;
      return FScaffold(
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FHeader.nested(
              title: Text(note.title),
              prefixes: [
                FButton.icon(
                  onPress: () {
                    apply(Pop());
                    apply(DiscardChangesNoteAction());
                  },
                  child: Icon(FLucideIcons.arrowLeft),
                ),
              ],
              suffixes: [
                FButton.icon(
                  onPress: hasChanges ? () => apply(SaveChanges()) : null,
                  child: Icon(FLucideIcons.save),
                ),
                SizedBox(width: 8),
                FButton.icon(
                  onPress: () {
                    apply(PushDialog(ConfirmDeleteDialog()));
                  },
                  child: Icon(FLucideIcons.trash2),
                ),
              ],
            ),
            FTextField(
              label: Text('Title'),
              key: ValueKey('title'),
              control: .managed(
                initial: TextEditingValue(text: note.title),
                onChange: (value) {
                  apply(SetTitleNoteAction(value.text));
                },
              ),
              maxLines: null,
            ),
            Expanded(
              child: FTextField(
                label: Text('Details'),
                key: ValueKey('details'),
                control: .managed(
                  initial: TextEditingValue(text: note.details),
                  onChange: (value) {
                    apply(SetDetailsNoteAction(value.text));
                  },
                ),
                maxLines: null,
                minLines: 4,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Status: ${note.noteStatus.name}'),
                FButton.icon(
                  onPress: () {
                    apply(ToggleStatusNoteAction());
                  },
                  child: Icon(
                    note.noteStatus == NoteStatus.Complete
                        ? FLucideIcons.check
                        : FLucideIcons.clock,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                ...NoteType.values.map((type) {
                  return Expanded(
                    child: FButton.icon(
                      variant: type == note.noteType ? .primary : .outline,
                      key: ValueKey(type),
                      onPress: () => apply(SetTypeNoteAction(type)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(type.icon, size: 36),
                          Icon(
                            type == note.noteType
                                ? FLucideIcons.checkCheck
                                : FLucideIcons.fileQuestionMark,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
            // NoteEditToolbar(),
            SizedBox(height: 4),
          ],
        ),
      );
    } catch (e) {
      return CircularProgressIndicator();
    }
  }
}

class ConfirmDeleteDialog extends UI {
  @override
  Widget build(BuildContext context) {
    return FDialog(
      title: Text('DELETE NOTE'),
      body: Text('ARE YOU SURE?'),
      direction: .horizontal,
      actions: [
        FButton(
          onPress: () {
            apply(Pop());
            apply(DeletePermanentlyNoteAction());
          },
          child: Text('Delete'),
        ),
        FButton(
          onPress: () {
            apply(Pop());
          },
          child: Text('Cancel'),
        ),
      ],
    );
  }
}

class BottomSheetMenu extends StatelessWidget {
  final List<Widget> actions;
  BottomSheetMenu({super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: actions);
  }
}
