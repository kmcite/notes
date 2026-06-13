import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/business/notes.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';

class ArchivesScreen extends UI {
  const ArchivesScreen({super.key});
  @override
  Widget build(context) {
    final archives = state.notes.archives;
    if (archives.isEmpty) {
      return Icon(
        FLucideIcons.archive,
        size: 96,
      );
    }
    return FScaffold(
      child: ListView.builder(
        itemCount: archives.length,
        itemBuilder: (context, index) {
          final archive = archives.elementAt(index);
          return FTile(
            title: Text(archive.title),
            suffix: IconButton(
              icon: Icon(Icons.unarchive),
              onPressed: () {
                // controller.unArchiveNote(note);
              },
            ),
          );
        },
      ),
    );
  }
}
