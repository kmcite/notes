import 'package:material_ui/material_ui.dart';

enum HomeFilter {
  notes,
  archive,
  trash;

  String get label => switch (this) {
    HomeFilter.notes => 'Notes',
    HomeFilter.archive => 'Archive',
    HomeFilter.trash => 'Bin',
  };

  IconData get icon => switch (this) {
    HomeFilter.notes => Icons.lightbulb_outline,
    HomeFilter.archive => Icons.archive_outlined,
    HomeFilter.trash => Icons.delete_outline,
  };
}