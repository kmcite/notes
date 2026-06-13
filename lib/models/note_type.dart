import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/ui/notes_screens/trashed_screen.dart';
import 'package:notes/ui/notes_screens/archives_screen.dart';
import 'package:notes/ui/notes_screens/images_screen.dart';
import 'package:notes/ui/notes_screens/news_screen.dart';
import 'package:notes/ui/notes_screens/normals_screen.dart';

enum NoteType {
  normal,
  images,
  archives,
  trashed,
  news;

  bool get isTrashedView => this == NoteType.trashed;
  bool get isNormalsView => this == NoteType.normal;

  static NoteType fromIndex(int index) => NoteType.values[index];
  String get label => switch (this) {
    NoteType.normal => 'Normals',
    NoteType.archives => 'Archives',
    NoteType.trashed => 'Deleted',
    NoteType.images => 'Images',
    NoteType.news => 'News',
  };
  IconData get icon => switch (this) {
    NoteType.normal => FLucideIcons.notebook,
    NoteType.archives => FLucideIcons.archive,
    NoteType.trashed => FLucideIcons.delete,
    NoteType.images => FLucideIcons.image,
    NoteType.news => FLucideIcons.newspaper,
  };

  Widget get screen => switch (this) {
    NoteType.normal => NormalsScreen(),
    NoteType.images => ImagesScreen(),
    NoteType.archives => ArchivesScreen(),
    NoteType.trashed => TrashedScreen(),
    NoteType.news => NewsScreen(),
  };
}
