import 'package:notes/business/notes.dart';
import 'package:notes/models/note.dart';
import 'package:notes/models/store.dart';
import 'package:notes/actions/trashed_actions.dart';
import 'package:notes/actions/objectbox_actions.dart';

/// [TrashedActions]

void trashedMW(action) {
  switch (action) {
    case RestoreThisNote(:var trash):
      final updatedTrash = trash..noteType = trash.wasBefore;
      apply(Put(updatedTrash));
      break;
    case PermanentlyDeleteThisNote(:Note note):
      apply(Remove(note));
      break;
    case PermanentlyDeleteAllNotesThatHasBeenTrashed():
      for (final trash in state.notes.trashed) {
        apply(Remove(trash));
      }
      break;
    case RestoreAllTrashedNotes():
      final trashed = state.notes.trashed;
      for (final trash in trashed) {
        final updatedTrash = trash..noteType = trash.wasBefore;
        apply(Put(updatedTrash));
      }
      break;
  }
}
