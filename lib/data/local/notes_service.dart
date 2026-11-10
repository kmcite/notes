import 'dart:async';

import 'package:notes/data/models/note_model.dart';
import 'package:notes/objectbox.g.dart' show openStore;
import 'package:objectbox/objectbox.dart';
import 'package:path/path.dart' show join;
import 'package:path_provider/path_provider.dart';

/// ObjectBox store and note CRUD.
class NotesService {
  late final Store _store;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _store = await openStore(directory: join(dir.path, 'notes'));
  }

  Box<NoteModel> get _box => _store.box<NoteModel>();

  Stream<List<NoteModel>> watchAll() {
    return _box
        .query()
        .watch(triggerImmediately: true)
        .map((query) => query.find());
  }

  void put(NoteModel note) => _box.put(note);

  void remove(NoteModel note) => _box.remove(note.id);
}
