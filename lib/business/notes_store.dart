import 'dart:async';

import 'package:notes/models/note_model.dart';
import 'package:notes/repositories/notes_repository.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

/// Owns the note list in RAM, optimistic mutations, and DB sync.
///
/// Versioning:
/// - [localVersion] — RAM counter, bumps on every local change (instant UI)
/// - [dbVersion] — last known shared-DB revision (cross-process poll)
///
/// UI reads [notes] (depends on [localVersion]). Writes update RAM first,
/// persist async, and revert the snapshot if the DB call fails. Polling
/// skips while writes are in flight so a stale fetch cannot clobber state.
class NotesStore {
  NotesStore(this._repository);

  final NotesRepository _repository;

  static const _pollInterval = Duration(seconds: 2);

  final _loading = signal(true);
  final _localVersion = signal(0);
  List<NoteModel> _notes = <NoteModel>[];
  Timer? _pollTimer;
  int _dbVersion = -1;
  bool _syncing = false;
  int _pendingWrites = 0;

  bool get loading => _loading.value;

  /// In-memory revision. Increments on every local mutation.
  int get localVersion => _localVersion.value;

  /// Last known persistent (shared DB) revision.
  int get dbVersion => _dbVersion;

  List<NoteModel> get notes {
    _localVersion.value;
    return _notes;
  }

  void _bumpLocal() => _localVersion.value++;

  Future<void> init() async {
    await _repository.init();
    await _syncFromStore(force: true);
    _loading.value = false;
    _pollTimer = Timer.periodic(_pollInterval, (_) => unawaited(_poll()));
  }

  void dispose() {
    _pollTimer?.cancel();
  }

  Future<void> _poll() async {
    if (_syncing || _pendingWrites > 0) return;
    final version = await _repository.version();
    if (version == _dbVersion) return;
    await _syncFromStore(version: version);
  }

  Future<void> _syncFromStore({bool force = false, int? version}) async {
    if (_syncing || (!force && _pendingWrites > 0)) return;
    _syncing = true;
    try {
      final v = version ?? await _repository.version();
      if (!force && v == _dbVersion) return;
      _notes = List<NoteModel>.of(await _repository.fetchAll());
      _dbVersion = v;
      _bumpLocal();
    } finally {
      _syncing = false;
    }
  }

  void _upsertLocal(NoteModel note) {
    if (note.isPersisted) {
      final i = _notes.indexWhere((n) => n.id == note.id);
      if (i >= 0) {
        if (!identical(_notes[i], note)) {
          _notes[i] = note;
        }
        return;
      }
    } else {
      final i = _notes.indexWhere((n) => identical(n, note));
      if (i >= 0) return;
    }
    _notes.add(note);
  }

  void _removeLocal(NoteModel note) {
    _notes.removeWhere(
      (n) => identical(n, note) || (note.isPersisted && n.id == note.id),
    );
  }

  NoteModel? _findById(String id) {
    if (id.isEmpty) return null;
    for (final n in _notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  /// Optimistic upsert: RAM + [localVersion] first, then DB.
  Future<bool> put(NoteModel note) async {
    final existed = note.isPersisted ? _findById(note.id) : null;
    final backup = existed?.copy();
    final wasNew = !note.isPersisted && !_notes.any((n) => identical(n, note));

    note.touch();
    _upsertLocal(note);
    _bumpLocal();

    _pendingWrites++;
    try {
      _dbVersion = await _repository.put(note);
      // New notes receive a UUID from the DB — refresh RAM entry / replace.
      if (wasNew || (existed != null && !identical(existed, note))) {
        _upsertLocal(note);
        _bumpLocal();
      }
      return true;
    } catch (_) {
      if (backup == null) {
        _removeLocal(note);
      } else {
        final current = _findById(backup.id);
        if (current != null) {
          current.restoreFrom(backup);
        } else {
          _notes.add(backup);
        }
      }
      _bumpLocal();
      return false;
    } finally {
      _pendingWrites--;
    }
  }

  Future<bool> remove(NoteModel note) async {
    final backup =
        note.isPersisted ? (_findById(note.id) ?? note).copy() : note.copy();
    final index = _notes.indexWhere(
      (n) => identical(n, note) || (note.isPersisted && n.id == note.id),
    );
    _removeLocal(note);
    _bumpLocal();

    if (!note.isPersisted) return true;

    _pendingWrites++;
    try {
      _dbVersion = await _repository.remove(note);
      return true;
    } catch (_) {
      if (index >= 0 && index <= _notes.length) {
        _notes.insert(index.clamp(0, _notes.length), backup);
      } else {
        _notes.add(backup);
      }
      _bumpLocal();
      return false;
    } finally {
      _pendingWrites--;
    }
  }

  void togglePin(NoteModel note) {
    final target = note.isPersisted ? (_findById(note.id) ?? note) : note;
    if (!target.canPin) return;
    final next = !target.pinned;
    unawaited(
      _mutate(
        note,
        (n) {
          if (!n.canPin) return false;
          n.pinned = next;
          n.touch();
          return true;
        },
        revert: (n, b) {
          n.pinned = b.pinned;
          n.updatedAt = b.updatedAt;
        },
      ),
    );
  }

  void archive(NoteModel note) {
    unawaited(
      _mutate(
        note,
        (n) => n.archive(),
        revert: (n, b) {
          n.location = b.location;
          n.updatedAt = b.updatedAt;
        },
      ),
    );
  }

  void unarchive(NoteModel note) {
    unawaited(
      _mutate(
        note,
        (n) => n.unarchive(),
        revert: (n, b) {
          n.location = b.location;
          n.updatedAt = b.updatedAt;
        },
      ),
    );
  }

  void moveToTrash(NoteModel note) {
    unawaited(
      _mutate(
        note,
        (n) => n.moveToTrash(),
        revert: (n, b) {
          n.location = b.location;
          n.restoreLocation = b.restoreLocation;
          n.pinned = b.pinned;
          n.updatedAt = b.updatedAt;
        },
      ),
    );
  }

  void restoreFromTrash(NoteModel note) {
    unawaited(
      _mutate(
        note,
        (n) => n.restoreFromTrash(),
        revert: (n, b) {
          n.location = b.location;
          n.restoreLocation = b.restoreLocation;
          n.updatedAt = b.updatedAt;
        },
      ),
    );
  }

  void deletePermanently(NoteModel note) => unawaited(remove(note));

  Future<void> emptyTrash() async {
    final trashed = _notes.where((n) => n.isTrashed).toList();
    for (final note in trashed) {
      await remove(note);
    }
  }

  /// Applies [apply]; skips DB write when it returns false (idempotent no-op).
  Future<bool> _mutate(
    NoteModel note,
    bool Function(NoteModel n) apply, {
    required void Function(NoteModel n, NoteModel backup) revert,
  }) async {
    final target = note.isPersisted ? (_findById(note.id) ?? note) : note;
    final backup = target.copy();
    if (!apply(target)) return false;
    if (!identical(target, note)) {
      note.restoreFrom(target);
    }
    _upsertLocal(target);
    _bumpLocal();

    _pendingWrites++;
    try {
      _dbVersion = await _repository.put(target);
      return true;
    } catch (_) {
      revert(target, backup);
      if (!identical(target, note)) {
        note.restoreFrom(backup);
      }
      _bumpLocal();
      return false;
    } finally {
      _pendingWrites--;
    }
  }
}

final notesStoreProvider = provider(
  (f) => NotesStore(notesRepositoryProvider(f)),
);
