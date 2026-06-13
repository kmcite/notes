import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/models/note_type.dart';

import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';
import 'package:notes/actions/navigation_actions.dart';
import 'package:notes/actions/note_to_add_actions.dart';

class NoteToAddDialog extends UI {
  @override
  void init() {
    apply(CreateNoteToAdd());
  }

  @override
  void dispose() {
    apply(ClearNoteToAdd());
  }

  @override
  Widget build(BuildContext context) {
    final noteToAdd = state.noteToAdd;
    return FDialog(
      direction: Axis.horizontal,
      title: Text('Note To Add'),
      body: Column(
        mainAxisSize: .min,
        spacing: 8,
        children: [
          FTextField(
            label: Text('Title'),
            control: .managed(
              initial: .new(text: noteToAdd?.title ?? ''),
              onChange: (value) => apply(SetTitleNoteToAdd(value.text)),
            ),
            maxLines: 2,
          ),
          FTextField(
            label: Text('Details'),
            control: .managed(
              initial: .new(text: noteToAdd?.details ?? ''),
              onChange: (value) => apply(SetDetailsNoteToAdd(value.text)),
            ),
            minLines: 4,
            maxLines: null,
          ),
          Column(
            spacing: 4,
            children: [
              for (final type in NoteType.values)
                FTile(
                  prefix: type == noteToAdd?.noteType
                      ? Icon(FLucideIcons.checkCheck)
                      : null,
                  title: Text(type.label),
                  suffix: Icon(type.icon),
                  onPress: () => apply(SetTypeNoteToAdd(type)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        FButton(
          variant: .primary,
          onPress: () {
            apply(Put(noteToAdd!));
            apply(Pop());
          },
          child: Text('Okay'),
        ),
        FButton(
          variant: .destructive,
          onPress: () => apply(Pop()),
          child: Text('Cancel'),
        ),
      ],
    );
  }
}
