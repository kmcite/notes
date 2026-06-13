import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/actions/navigation_actions.dart';
import 'package:notes/business/notes.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/others/note_screen.dart';
import 'package:notes/ui/ui.dart';

class NormalsScreen extends UI {
  const NormalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (state.config.viewMode) {
      .list => NotesListView(),
      .grid => NotesGridView(),
    };
  }
}

class NotesListView extends UI {
  const NotesListView({super.key});

  @override
  Widget build(BuildContext context) {
    final normals = state.notes.normals;
    if (normals.isEmpty) {
      return const Icon(
        FLucideIcons.notebook,
        size: 96,
      );
    }
    return Column(
      children: List.generate(
        normals.length,
        (i) {
          final normal = normals.elementAt(i);
          return FTile(
            title: Text(normal.title),
            subtitle: Text(normal.details),
            onPress: () {
              apply(PushDialog(NoteScreen(normal)));
            },
          );
        },
      ),
    );
  }
}

class NotesGridView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final normals = state.notes.normals;
    if (normals.isEmpty) {
      return Icon(
        FLucideIcons.notebookPen,
        size: 96,
      );
    }
    return GridView.builder(
      itemCount: normals.length,
      itemBuilder: (context, index) {
        final normal = normals.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(normal.title),
            Text(normal.details),
            FButton.icon(
              onPress: () async {
                apply(PushDialog(NoteScreen(normal)));
              },
              child: Icon(FLucideIcons.info),
            ),
          ],
        );
      },
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
    );
  }
}
