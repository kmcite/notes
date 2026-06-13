import 'package:notes/actions/app_actions.dart';
import 'package:notes/models/note.dart';

class NotesAction extends AppActions {
  const NotesAction();
}

/// state
class NotesRefreshed extends NotesAction {
  final List<Note> notes;

  const NotesRefreshed(this.notes);
}

/// effect

class SubscribeToNotes extends NotesAction {}
