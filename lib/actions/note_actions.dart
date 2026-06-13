import 'package:notes/actions/app_actions.dart';
import 'package:notes/models/note.dart';
import 'package:notes/models/note_type.dart';

class DiscardableInterface extends AppActions {}

sealed class NoteActions extends AppActions {
  const NoteActions();
}

/// STATE
class LoadNoteAction extends NoteActions {
  final Note note;
  const LoadNoteAction(this.note);
}

class SetTitleNoteAction implements NoteActions, DiscardableInterface {
  final String title;
  const SetTitleNoteAction(this.title);
}

class SetDetailsNoteAction implements NoteActions, DiscardableInterface {
  final String details;
  const SetDetailsNoteAction(this.details);
}

class SetTypeNoteAction implements NoteActions, DiscardableInterface {
  final NoteType type;
  const SetTypeNoteAction(this.type);
}

class ToggleStatusNoteAction implements NoteActions, DiscardableInterface {}

class DiscardChangesNoteAction implements NoteActions, DiscardableInterface {}

/// EFFECTS
class MoveToTrashNoteAction implements NoteActions {
  final Note note;
  const MoveToTrashNoteAction(this.note);
}

class DeletePermanentlyNoteAction implements NoteActions {
  const DeletePermanentlyNoteAction();
}

class SaveChanges implements NoteActions {}

class ArchiveNoteAction implements NoteActions {}
