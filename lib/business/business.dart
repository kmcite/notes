import 'package:notes/actions/note_actions.dart';
import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/business/note.dart';
import 'package:notes/actions/config_actions.dart';
import 'package:notes/business/config.dart';
import 'package:notes/actions/note_to_add_actions.dart';
import 'package:notes/business/note_to_add.dart';
import 'package:notes/actions/notes_actions.dart';
import 'package:notes/business/notes.dart';

class Business {
  ConfigState config = ConfigState();
  NoteState note = NoteState();
  NoteToAddState noteToAdd;
  NotesState notes = [];

  bool loading = true;
}

Business business(Business state, action) {
  return switch (action) {
    ConfigActions() => state..config = config(state.config, action),
    NoteActions() => state..note = note(state.note, action),
    NoteToAddActions() => state..noteToAdd = noteToAdd(state.noteToAdd, action),
    NotesAction() => state..notes = notes(state.notes, action),
    ObjectboxActions() => state..loading = false,
    _ => state,
  };
}
