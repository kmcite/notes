import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/business/notes.dart';
import 'package:notes/models/note_type.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';
import 'package:notes/actions/config_actions.dart';
import 'package:notes/ui/others/note_to_add_dialog.dart';
import 'package:notes/actions/trashed_actions.dart';
import 'package:notes/ui/screens/settings.dart';
import 'package:notes/actions/navigation_actions.dart';

class HomeScreen extends UI {
  @override
  Widget build(context) {
    final page = state.config.page;
    final trashed = state.notes.trashed;
    return FScaffold(
      header: FHeader(
        title: Text(page.label),
        suffixes: [
          if (page.isTrashedView)
            FButton.icon(
              child: Icon(FLucideIcons.delete),
              onPress: trashed.isEmpty
                  ? null
                  : () => apply(
                      PermanentlyDeleteAllNotesThatHasBeenTrashed(),
                    ),
            ),
          if (page.isNormalsView)
            FButton.icon(
              child: Icon(switch (state.config.viewMode) {
                .grid => FLucideIcons.grid2x2,
                .list => FLucideIcons.list,
              }),
              onPress: () {
                apply(ToggleViewModeAction());
              },
            ),
          if (page.isNormalsView)
            FButton.icon(
              child: Icon(FLucideIcons.plus),
              onPress: () => apply(PushDialog(NoteToAddDialog())),
            ),
          FButton.icon(
            child: Icon(
              state.config.dark ? FLucideIcons.moon : FLucideIcons.sun,
            ),
            onPress: () => apply(ToggleDarkModeAction()),
          ),
          FButton.icon(
            child: Icon(FLucideIcons.settings),
            onPress: () => apply(Push(SettingsScreen())),
          ),
        ],
      ),
      child: page.screen,
      footer: FBottomNavigationBar(
        index: page.index,
        onChange: (index) {
          apply(PageChangedAction(NoteType.fromIndex(index)));
        },
        children: NoteType.values.map((type) {
          return FBottomNavigationBarItem(
            label: Text(type.label),
            icon: Icon(
              type.icon,
              color: type == NoteType.trashed ? Colors.red : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}
