import 'package:notes/models/note.dart';
import 'package:notes/actions/note_to_add_actions.dart';

typedef NoteToAddState = Note?;

NoteToAddState noteToAdd(NoteToAddState state, NoteToAddActions action) {
  return switch (action) {
    CreateNoteToAdd() => Note(),
    ClearNoteToAdd() => null,
    SetTitleNoteToAdd(:final title) => state?..title = title,
    SetDetailsNoteToAdd(:final details) => state?..details = details,
    SetTypeNoteToAdd(:final noteType) => state?..noteType = noteType,
  };
}
