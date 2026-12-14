import 'package:notes/models/note_model.dart';
import 'package:notes/repositories/global_version_store.dart';
import 'package:notes/utils/provider.dart';
import 'package:shared_database/shared_database.dart';

enum DbCollection { notes }

/// Shared-database note CRUD.
///
/// Schema v3 uses string UUID record ids (matching shared_database). On a
/// schema mismatch the notes collection is wiped — no migrations.
class NotesRepository {
  NotesRepository({GlobalVersionStore? versions})
      : _versions = versions ?? GlobalVersionStore();

  final GlobalVersionStore _versions;

  static const _schemaKey = 'notes.schema';
  static const schemaVersion = 3;

  Future<void> init() async {
    await SharedDatabase.ensureCollection(DbCollection.notes.name);
    final raw = await SharedDatabase.getPreference(_schemaKey);
    final current = int.tryParse(raw ?? '') ?? 0;
    if (current != schemaVersion) {
      await SharedDatabase.removeAll(DbCollection.notes.name);
      await SharedDatabase.setPreference(_schemaKey, '$schemaVersion');
      await _versions.bump(VersionScope.notes);
    }
  }

  Future<int> version() => _versions.read(VersionScope.notes);

  Future<List<NoteModel>> fetchAll() async {
    final records = await SharedDatabase.getAll(DbCollection.notes.name);
    return records
        .map((r) => NoteModel.fromRecord(r.id, r.data))
        .toList(growable: false);
  }

  Future<int> put(NoteModel note) async {
    if (!note.isPersisted) {
      note.id =
          await SharedDatabase.put(DbCollection.notes.name, note.toJson());
    } else {
      await SharedDatabase.put(
        DbCollection.notes.name,
        note.toJson(),
        id: note.id,
      );
    }
    return _versions.bump(VersionScope.notes);
  }

  Future<int> remove(NoteModel note) async {
    if (!note.isPersisted) return version();
    await SharedDatabase.removeById(DbCollection.notes.name, note.id);
    return _versions.bump(VersionScope.notes);
  }
}

final notesRepositoryProvider = provider((f) => NotesRepository());
