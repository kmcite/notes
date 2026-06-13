import 'package:notes/models/note_type.dart';
import 'package:notes/actions/app_actions.dart';

sealed class NoteToAddActions extends AppActions {}

class CreateNoteToAdd extends NoteToAddActions {}

class ClearNoteToAdd extends NoteToAddActions {}

class SetTitleNoteToAdd extends NoteToAddActions {
  final String title;
  SetTitleNoteToAdd(this.title);
}

class SetDetailsNoteToAdd extends NoteToAddActions {
  final String details;
  SetDetailsNoteToAdd(this.details);
}

class SetTypeNoteToAdd extends NoteToAddActions {
  final NoteType noteType;
  SetTypeNoteToAdd(this.noteType);
}
