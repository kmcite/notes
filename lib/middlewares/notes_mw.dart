import 'dart:async';

import 'package:notes/models/note.dart';
import 'package:notes/models/store.dart';
import 'package:notes/actions/notes_actions.dart';
import 'package:notes/middlewares/objectbox_mw.dart';

// ignore: unused_element
StreamSubscription<List<Note>>? _subscription;

notesMW(action) {
  if (action is NotesAction) {
    if (action is SubscribeToNotes) {
      _subscription = db
          .box<Note>()
          .query()
          .watch(triggerImmediately: true)
          .map((query) => query.find())
          .listen((notes) => apply(NotesRefreshed(notes)));
    } else {
      print(action.runtimeType);
    }
  }
}
