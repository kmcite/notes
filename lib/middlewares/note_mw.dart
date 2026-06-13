import 'package:notes/actions/navigation_actions.dart';
import 'package:notes/actions/note_actions.dart';
import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/models/store.dart';

void noteMW(action) {
  if (action is NoteActions) {
    final note = state.note.note;
    switch (action) {
      case MoveToTrashNoteAction():
        final wasBefore = note.noteType;
        note.wasBefore = wasBefore;
        note.noteType = .trashed;
        apply(Put(note));
        break;
      case DeletePermanentlyNoteAction():
        apply(Remove(note));
        apply(Pop());
        break;
      case SaveChanges():
        apply(Put(note));
        break;
      case ArchiveNoteAction():
        apply(Put(note..noteType = .archives));
        break;
      default:
        break;
    }
  }
}
