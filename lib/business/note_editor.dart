import 'dart:async';

import 'package:notes/business/notes_store.dart';
import 'package:notes/models/checklist_item.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/models/note_location.dart';
import 'package:notes/models/note_model.dart';
import 'package:notes/models/note_pattern.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

/// Compose / edit session for a single note (works on a copy).
class NoteEditor {
  NoteEditor(this._store);

  final NotesStore _store;

  final _note = signal<NoteModel?>(null);
  final _revision = signal(0);
  NoteModel? _baseline;

  NoteModel? get note {
    _revision.value;
    return _note.value;
  }

  void _bump() => _revision.value++;

  bool get dirty {
    final current = note;
    final baseline = _baseline;
    if (current == null || baseline == null) return false;
    return !current.sameContentAs(baseline);
  }

  void open(NoteModel note) {
    _note.value = note.copy();
    _baseline = note.copy();
    _bump();
  }

  void openNew({bool checklist = false}) {
    final note = NoteModel(isChecklist: checklist);
    if (checklist) {
      note.checklist = [ChecklistItem(text: '')];
    }
    _note.value = note;
    _baseline = note.copy();
    _bump();
  }

  void close() {
    _note.value = null;
    _baseline = null;
    _bump();
  }

  void saveOnClose() {
    final note = _note.peek();
    if (note == null) return;
    if (!note.hasContent && !note.isPersisted) {
      close();
      return;
    }
    if (!dirty && note.isPersisted) {
      close();
      return;
    }
    save();
    close();
  }

  void updateTitle(String title) {
    _note.peek()?.title = title;
    _bump();
  }

  void updateBody(String body) {
    _note.peek()?.body = body;
    _bump();
  }

  void togglePin() {
    final note = _note.peek();
    if (note == null || !note.canPin) return;
    note.pinned = !note.pinned;
    _bump();
  }

  void setColor(NoteColor color) {
    final note = _note.peek();
    if (note == null) return;
    note.color = color;
    _bump();
  }

  void setPattern(NotePattern pattern) {
    final note = _note.peek();
    if (note == null) return;
    note.pattern = pattern;
    _bump();
  }

  void convertToChecklist() {
    final note = _note.peek();
    if (note == null || note.isChecklist) return;
    note.isChecklist = true;
    final lines = note.body
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .map((l) => ChecklistItem(text: l.trim()))
        .toList();
    note.checklist = lines.isEmpty ? [ChecklistItem(text: '')] : lines;
    note.body = '';
    _bump();
  }

  void addImagePath(String path) {
    final note = _note.peek();
    if (note == null) return;
    note.images = [...note.images, path];
    _bump();
  }

  Future<void> duplicate() async {
    final note = _note.peek();
    if (note == null) return;
    note.prepareForPersist();
    if (dirty || !note.isPersisted) {
      await _store.put(note);
      _baseline = note.copy();
    }
    final now = DateTime.now();
    final copy = note.copy()
      ..id = ''
      ..title = note.title.isEmpty ? 'Copy' : '${note.title} (copy)'
      ..location = NoteLocation.notes
      ..restoreLocation = NoteLocation.notes
      ..createdAt = now
      ..updatedAt = now;
    await _store.put(copy);
    _note.value = copy;
    _baseline = copy.copy();
    _bump();
  }

  void updateChecklistItem(int index, String text) {
    final note = _note.peek();
    if (note == null || !note.isChecklist) return;
    final items = List<ChecklistItem>.from(note.checklist);
    if (index < 0 || index >= items.length) return;
    items[index].text = text;
    note.checklist = items;
    _bump();
  }

  void toggleChecklistItem(int index) {
    final note = _note.peek();
    if (note == null || !note.isChecklist) return;
    final items = List<ChecklistItem>.from(note.checklist);
    if (index < 0 || index >= items.length) return;
    items[index].checked = !items[index].checked;
    note.checklist = items;
    _bump();
  }

  void addChecklistItem() {
    final note = _note.peek();
    if (note == null || !note.isChecklist) return;
    note.checklist = List<ChecklistItem>.from(note.checklist)
      ..add(ChecklistItem(text: ''));
    _bump();
  }

  void removeChecklistItem(int index) {
    final note = _note.peek();
    if (note == null || !note.isChecklist) return;
    final items = List<ChecklistItem>.from(note.checklist);
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    note.checklist = items;
    _bump();
  }

  void save() {
    final note = _note.peek();
    if (note == null) return;
    note.prepareForPersist();
    unawaited(_store.put(note));
    _baseline = note.copy();
    _bump();
  }

  void archive() => _lifecyclePersist((n) => n.archive());

  void unarchive() => _lifecyclePersist((n) => n.unarchive());

  void trash() => _lifecyclePersist((n) => n.moveToTrash());

  void restore() => _lifecyclePersist((n) => n.restoreFromTrash());

  void _lifecyclePersist(bool Function(NoteModel n) transition) {
    final note = _note.peek();
    if (note == null) return;
    note.prepareForPersist();
    final moved = transition(note);
    unawaited(_store.put(note));
    if (moved) {
      close();
    } else {
      _baseline = note.copy();
      _bump();
    }
  }

  void deletePermanently() {
    final note = _note.peek();
    if (note == null) return;
    unawaited(_store.remove(note));
    close();
  }
}

final noteEditorProvider = provider(
  (f) => NoteEditor(notesStoreProvider(f)),
);
