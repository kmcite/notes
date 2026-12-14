import 'package:notes/business/notes_store.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/models/note_model.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

/// Multi-select state and bulk actions on the home list.
class NotesSelection {
  NotesSelection(this._store);

  final NotesStore _store;
  final _selectedIds = signal(<String>{});

  bool get isSelecting => _selectedIds.value.isNotEmpty;
  int get selectedCount => _selectedIds.value.length;

  List<NoteModel> get selectedNotes {
    _pruneDeadIds();
    final ids = _selectedIds.value;
    return _store.notes.where((n) => ids.contains(n.id)).toList();
  }

  bool get selectedAllPinned {
    final selected = selectedNotes;
    return selected.isNotEmpty && selected.every((n) => n.pinned);
  }

  bool isNoteSelected(NoteModel note) =>
      _selectedIds.value.contains(note.id);

  void _pruneDeadIds() {
    final liveIds = _store.notes.map((n) => n.id).toSet();
    final current = _selectedIds.peek();
    if (current.every(liveIds.contains)) return;
    _selectedIds.value = current.where(liveIds.contains).toSet();
  }

  void start(NoteModel note) {
    if (!note.isPersisted) return;
    _selectedIds.value = {note.id};
  }

  void toggle(NoteModel note) {
    if (!note.isPersisted) return;
    final next = Set<String>.of(_selectedIds.peek());
    if (!next.remove(note.id)) next.add(note.id);
    _selectedIds.value = next;
  }

  void clear() {
    if (_selectedIds.peek().isEmpty) return;
    _selectedIds.value = {};
  }

  void togglePinSelected() {
    final pin = !selectedAllPinned;
    for (final note in selectedNotes.where((n) => n.canPin)) {
      if (note.pinned != pin) _store.togglePin(note);
    }
  }

  void setColorSelected(NoteColor color) {
    for (final note in selectedNotes) {
      note.color = color;
      note.touch();
      _store.put(note);
    }
  }

  void archiveSelected() {
    final notes = selectedNotes;
    clear();
    for (final note in notes) {
      _store.archive(note);
    }
  }

  void unarchiveSelected() {
    final notes = selectedNotes;
    clear();
    for (final note in notes) {
      _store.unarchive(note);
    }
  }

  void trashSelected() {
    final notes = selectedNotes;
    clear();
    for (final note in notes) {
      _store.moveToTrash(note);
    }
  }

  void restoreSelected() {
    final notes = selectedNotes;
    clear();
    for (final note in notes) {
      _store.restoreFromTrash(note);
    }
  }

  Future<void> deleteSelectedPermanently() async {
    final doomed = selectedNotes;
    clear();
    for (final note in doomed) {
      await _store.remove(note);
    }
  }
}

final notesSelectionProvider = provider(
  (f) => NotesSelection(notesStoreProvider(f)),
);
