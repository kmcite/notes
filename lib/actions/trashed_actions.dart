import 'package:notes/actions/notes_actions.dart';
import 'package:notes/models/note.dart';

sealed class TrashedActions extends NotesAction {
  const TrashedActions();
}

class RestoreThisNote extends TrashedActions {
  final Note trash;
  const RestoreThisNote(this.trash);
}

class PermanentlyDeleteThisNote extends TrashedActions {
  final Note note;
  const PermanentlyDeleteThisNote(this.note);
}

class PermanentlyDeleteAllNotesThatHasBeenTrashed extends TrashedActions {}

class RestoreAllTrashedNotes extends TrashedActions {}
