import 'dart:async';

import 'package:flutter/material.dart';
import 'package:notes/data/local/notes_service.dart';
import 'package:notes/data/models/note_model.dart';
import 'package:notes/data/models/note_status.dart';
import 'package:notes/data/models/note_type.dart';
import 'package:notes/state/theme_preference.dart';

/// App-wide note list, editor, draft, and theme preference state.
class NotesNotifier extends ChangeNotifier {
  NotesNotifier(this._service);

  final NotesService _service;

  bool _loading = true;
  List<NoteModel> _notes = <NoteModel>[];
  ThemePreference _themePreference = ThemePreference.system;
  bool _showArchived = false;

  NoteModel? _draftNote;
  NoteModel? _editorNote;
  NoteModel? _editorBaseline;

  StreamSubscription<List<NoteModel>>? _subscription;

  bool get loading => _loading;
  ThemePreference get themePreference => _themePreference;
  bool get showArchived => _showArchived;
  NoteModel? get draftNote => _draftNote;
  NoteModel? get editorNote => _editorNote;

  List<NoteModel> get activeNotes =>
      _sortedWhere((n) => n.noteType == NoteType.normal);

  List<NoteModel> get archivedNotes =>
      _sortedWhere((n) => n.noteType == NoteType.archives);

  bool get editorDirty {
    final current = _editorNote;
    final baseline = _editorBaseline;
    if (current == null || baseline == null) return false;
    return current.title != baseline.title ||
        current.details != baseline.details ||
        current.noteStatus != baseline.noteStatus;
  }

  List<NoteModel> _sortedWhere(bool Function(NoteModel n) test) {
    return _notes.where(test).toList()
      ..sort((a, b) => b.timeCreated.compareTo(a.timeCreated));
  }

  ThemeMode get materialThemeMode => _themePreference.themeMode;

  bool isDark(BuildContext context) => _themePreference.isDark(context);

  void cycleThemePreference() {
    _themePreference = _themePreference.next;
    notifyListeners();
  }

  Future<void> init() async {
    await _service.init();
    _subscription = _service.watchAll().listen((items) {
      _notes = items;
      notifyListeners();
    });
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void setShowArchived(bool value) {
    if (_showArchived == value) return;
    _showArchived = value;
    notifyListeners();
  }

  void beginDraft() {
    _draftNote = NoteModel();
    notifyListeners();
  }

  void clearDraft() {
    _draftNote = null;
    notifyListeners();
  }

  void updateDraftTitle(String title) => _draftNote?.title = title;

  void updateDraftDetails(String details) => _draftNote?.details = details;

  void saveDraft() {
    final draft = _draftNote;
    if (draft == null) return;
    draft.noteType = NoteType.normal;
    _service.put(draft);
    clearDraft();
  }

  void openEditor(NoteModel note) {
    _editorNote = _snapshot(note);
    _editorBaseline = _snapshot(note);
    notifyListeners();
  }

  void closeEditor() {
    _editorNote = null;
    _editorBaseline = null;
    notifyListeners();
  }

  void updateEditorTitle(String title) {
    final note = _editorNote;
    if (note == null) return;
    note.title = title;
    notifyListeners();
  }

  void updateEditorDetails(String details) {
    final note = _editorNote;
    if (note == null) return;
    note.details = details;
    notifyListeners();
  }

  void toggleEditorStatus() {
    final note = _editorNote;
    if (note == null) return;
    note.noteStatus =
        note.noteStatus == NoteStatus.complete
            ? NoteStatus.incomplete
            : NoteStatus.complete;
    notifyListeners();
  }

  void saveEditor() {
    final note = _editorNote;
    if (note == null) return;
    _service.put(note);
    _editorBaseline = _snapshot(note);
    notifyListeners();
  }

  void deleteEditor() {
    final note = _editorNote;
    if (note == null) return;
    _service.remove(note);
    closeEditor();
  }

  void archiveEditor() {
    final note = _editorNote;
    if (note == null) return;
    note.noteType = NoteType.archives;
    _service.put(note);
    closeEditor();
  }

  void unarchive(NoteModel note) {
    note.noteType = NoteType.normal;
    _service.put(note);
  }

  void deleteNote(NoteModel note) => _service.remove(note);

  static NoteModel _snapshot(NoteModel source) => NoteModel(
    id: source.id,
    title: source.title,
    details: source.details,
  )
    ..noteStatus = source.noteStatus
    ..noteType = source.noteType
    ..timeCreated = source.timeCreated;
}
