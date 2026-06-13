import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/business/notes.dart';

import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';
import 'package:notes/actions/trashed_actions.dart';

class TrashedScreen extends UI {
  const TrashedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trashed = state.notes.trashed;
    if (trashed.isEmpty) {
      return Icon(
        FLucideIcons.delete,
        size: 96,
      );
    }
    return FScaffold(
      child: ListView.separated(
        separatorBuilder: (context, index) => Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).primaryColor,
        ),
        itemCount: trashed.length,
        itemBuilder: (context, index) {
          final trash = trashed.elementAt(index);
          return FTile(
            title: Text(trash.title),
            subtitle: Text(trash.details),
            prefix: FButton.icon(
              child: Icon(FLucideIcons.archiveRestore),
              onPress: () {
                apply(RestoreThisNote(trash));
              },
            ),
            suffix: FButton.icon(
              child: Icon(FLucideIcons.delete),
              onPress: () {
                apply(PermanentlyDeleteThisNote(trash));
              },
            ),
          );
        },
      ),
    );
  }
}
