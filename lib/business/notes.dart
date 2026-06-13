import 'package:notes/actions/notes_actions.dart';
import 'package:notes/actions/trashed_actions.dart';
import 'package:notes/business/trashed.dart';
import 'package:notes/models/note.dart';
import 'package:notes/models/note_type.dart';

typedef NotesState = Iterable<Note>;

extension NotesExtensionsOnBusiness on NotesState {
  Iterable<Note> _byType(NoteType type) =>
      where((note) => note.noteType == type);
  Iterable<Note> get normals => _byType(.normal);
  Iterable<Note> get images => _byType(.images);
  Iterable<Note> get archives => _byType(.archives);
  Iterable<Note> get trashed => _byType(.trashed);
  Iterable<Note> get news => _byType(.news);
}

NotesState notes(NotesState state, NotesAction action) {
  return switch (action) {
    NotesRefreshed(:final notes) => notes,
    TrashedActions() => trashed(state.trashed, action),
    // SubscribeToNotes() => state,
    // PermanentlyDeleteAllNotesThatHasBeenTrashed() => state,
    _ => state,
  };
}
