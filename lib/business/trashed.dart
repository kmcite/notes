import 'package:notes/actions/trashed_actions.dart';
import 'package:notes/models/note.dart';

typedef TrashedState = Iterable<Note>;

TrashedState trashed(TrashedState state, TrashedActions action) {
  return switch (action) {
    RestoreThisNote() => state,
    PermanentlyDeleteThisNote() => state,
    RestoreAllTrashedNotes() => state,
    PermanentlyDeleteAllNotesThatHasBeenTrashed() => state,
  };
}
