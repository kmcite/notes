enum NoteSort {
  date,
  title;

  String get label => switch (this) {
    NoteSort.date => 'Date',
    NoteSort.title => 'A–Z',
  };

  String get sheetSubtitle => switch (this) {
    NoteSort.date => 'Newest first',
    NoteSort.title => 'By title',
  };
}