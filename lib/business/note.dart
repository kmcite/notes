import 'package:notes/actions/note_actions.dart';
import 'package:notes/models/note.dart';

class NoteState {
  late Note note;
  late Note initialState;
  bool hasChanges = false;
}

NoteState note(NoteState state, NoteActions action) {
  if (action is DiscardableInterface) {
    state..hasChanges = true;
  } else {
    state..hasChanges = false;
  }
  return switch (action) {
    LoadNoteAction(:var note) =>
      state
        ..note = note
        ..initialState = note,
    SetTitleNoteAction(:var title) => state..note = (state.note..title = title),
    SetDetailsNoteAction(:var details) =>
      state..note = (state.note..details = details),
    SetTypeNoteAction(:var type) => state..note = (state.note..noteType = type),
    DiscardChangesNoteAction() =>
      state
        ..note = state.initialState
        ..hasChanges = false,
    ToggleStatusNoteAction() =>
      state
        ..note = (state.note
          ..noteStatus = state.note.noteStatus == .Complete
              ? .Incomplete
              : .Complete),
    _ => state,
  };
}
