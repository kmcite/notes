import 'package:material_ui/material_ui.dart';
import 'package:notes/business/notes_selection.dart';
import 'package:notes/business/notes_store.dart';
import 'package:notes/models/home_filter.dart';
import 'package:notes/models/note_model.dart';
import 'package:notes/models/note_sort.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

/// Home list filter, search, sort, and layout preferences.
///
/// Depends on [NotesStore.localVersion] via [NotesStore.notes] so list rebuilds
/// stay cheap and consistent with RAM mutations.
class HomeQuery {
  HomeQuery(this._store, {this._onFilterChanged});

  final NotesStore _store;
  final VoidCallback? _onFilterChanged;

  final _homeFilter = signal(HomeFilter.notes);
  final _searchQuery = signal('');
  final _gridView = signal(true);
  final _noteSort = signal(NoteSort.date);

  HomeFilter get homeFilter => _homeFilter.value;
  String get searchQuery => _searchQuery.value;
  bool get gridView => _gridView.value;
  NoteSort get noteSort => _noteSort.value;

  List<NoteModel> get visibleNotes {
    final filter = _homeFilter.value;
    final base = switch (filter) {
      HomeFilter.notes => _store.notes.where((n) => n.isActive),
      HomeFilter.archive => _store.notes.where((n) => n.isArchived),
      HomeFilter.trash => _store.notes.where((n) => n.isTrashed),
    };
    final q = _searchQuery.value.trim().toLowerCase();
    final filtered = q.isEmpty
        ? base.toList()
        : base.where((n) => _matchesSearch(n, q)).toList();
    return filtered;
  }

  List<NoteModel> get visiblePinned =>
      _sorted(visibleNotes.where((n) => n.pinned).toList());

  List<NoteModel> get visibleOthers =>
      _sorted(visibleNotes.where((n) => !n.pinned).toList());

  void setHomeFilter(HomeFilter filter) {
    if (_homeFilter.peek() == filter) return;
    _homeFilter.value = filter;
    _onFilterChanged?.call();
  }

  void setSearchQuery(String value) {
    _searchQuery.value = value;
  }

  void toggleGridView() {
    _gridView.value = !_gridView.peek();
  }

  void setNoteSort(NoteSort sort) {
    _noteSort.value = sort;
  }

  bool _matchesSearch(NoteModel n, String q) {
    if (n.title.toLowerCase().contains(q) ||
        n.body.toLowerCase().contains(q)) {
      return true;
    }
    if (n.isChecklist) {
      return n.checklist.any((i) => i.text.toLowerCase().contains(q));
    }
    return false;
  }

  List<NoteModel> _sorted(List<NoteModel> list) {
    final sort = _noteSort.value;
    list.sort(
      (a, b) => switch (sort) {
        NoteSort.date => b.updatedAt.compareTo(a.updatedAt),
        NoteSort.title => _titleKey(a).compareTo(_titleKey(b)),
      },
    );
    return list;
  }

  static String _titleKey(NoteModel n) {
    final t = n.title.trim();
    return t.isEmpty ? 'zzz' : t.toLowerCase();
  }
}

final homeQueryProvider = provider(
  (f) => HomeQuery(
    notesStoreProvider(f),
    onFilterChanged: notesSelectionProvider(f).clear,
  ),
);
