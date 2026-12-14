/// Where a note currently lives in the app.
enum NoteLocation {
  notes,
  archive,
  trash;

  static NoteLocation fromName(String? name) {
    if (name == null || name.isEmpty) return NoteLocation.notes;
    for (final value in NoteLocation.values) {
      if (value.name == name) return value;
    }
    return NoteLocation.notes;
  }

  bool get isNotes => this == NoteLocation.notes;
  bool get isArchive => this == NoteLocation.archive;
  bool get isTrash => this == NoteLocation.trash;
}
