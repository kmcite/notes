import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';
import 'package:notes/actions/config_actions.dart';
import 'package:notes/models/available_themes.dart';
import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/actions/navigation_actions.dart';
import 'package:notes/models/note.dart';

class SettingsScreen extends UI {
  SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: Text('SETTINGS'),
        prefixes: [
          FButton.icon(
            onPress: () => apply(Pop()),
            child: Icon(FLucideIcons.arrowLeft),
          ),
        ],
      ),
      child: ListView(
        padding: .all(8),
        children: [
          FTextField(
            label: Text('Enter your name'),
            control: .managed(
              initial: .new(text: state.config.userName),
              onChange: (value) => apply(UserNameAction(value.text)),
            ),
          ),
          SizedBox(height: 4),
          FTile(
            prefix: Icon(
              state.config.dark ? FLucideIcons.moon : FLucideIcons.sun,
            ),
            title: Text('${state.config.dark ? "DARK" : "LIGHT"}'),
            onPress: () => apply(ToggleDarkModeAction()),
          ),
          SizedBox(height: 4),
          FTileGroup.builder(
            count: availableThemes.length,
            divider: FItemDivider.full,
            tileBuilder: (context, index) {
              final _theme = availableThemes.elementAt(index);
              return FTile(
                suffix: _theme == state.config.currentTheme
                    ? Icon(FLucideIcons.checkCheck)
                    : null,
                title: Text(_theme.dark.desktop.debugLabel!.split(' ').first),
                onPress: () {
                  // controller.add(ThemeChanged(theme: _theme));
                  apply(ChangeThemeTypeAction(theme: _theme));
                },
              );
            },
          ),

          // ShadSelect(
          //   initialValue: 'slate',
          //   maxHeight: 200,
          //   options: shadThemeColors.map(
          //     (option) => ShadOption(
          //       value: option,
          //       child: Text(
          //         option.capitalizeFirst(),
          //       ),
          //     ),
          //   ),
          //   selectedOptionBuilder: (context, value) {
          //     return Text(value.capitalizeFirst());
          //   },
          //   onChanged: (value) {
          //     if (value != null) colorSchemeNameRM.state = value;
          //   },
          // ).pad(),
          // ShadSelect(
          //   initialValue: settingsBloc.themeMode(),
          //   maxHeight: 200,
          //   options: ThemeMode.values.map(
          //     (option) => ShadOption(
          //       value: option,
          //       child: Text(
          //         option.name.capitalizeFirst(),
          //       ),
          //     ),
          //   ),
          //   selectedOptionBuilder: (context, value) {
          //     return Text(value.name.capitalizeFirst());
          //   },
          //   onChanged: settingsBloc.themeMode,
          // ).pad(),
          // ShadSelect(
          //   initialValue: settingsBloc.viewMode(),
          //   maxHeight: 200,
          //   options: ViewMode.values.map(
          //     (option) => ShadOption(
          //       value: option,
          //       child: Text(
          //         option.name.capitalizeFirst(),
          //       ),
          //     ),
          //   ),
          //   selectedOptionBuilder: (context, value) {
          //     return Text(value.name.capitalizeFirst());
          //   },
          //   onChanged: settingsBloc.viewMode,
          // ).pad(),
          // ShadSwitch(
          //   // leading:
          //   // Icon(Icons.vertical_align_bottom, color: theme.primaryColor),
          //   // title: 'Add New Items to Bottom'.text(),
          //   value: settingsBloc.addToBottom(),
          //   onChanged: settingsBloc.addToBottom,
          //   // activeColor: theme.primaryColor,
          //   // trailing: Switch(),
          // ),
          // ShadSwitch(
          //   // leading: Icon(Icons.sort, color: theme.primaryColor),
          //   // title: 'Move Checked Items to Bottom'.text(),
          //   value: settingsBloc.moveCheckedToBottom(),
          //   onChanged: settingsBloc.moveCheckedToBottom,
          //   // activeColor: theme.primaryColor,
          // ),
          // ShadSwitch(
          //   // leading: Icon(Icons.link, color: theme.primaryColor),
          //   // title: 'Display Rich Link Previews'.text(),
          //   value: settingsBloc.showLinkPreviews(),
          //   onChanged: settingsBloc.showLinkPreviews,
          //   // activeColor: theme.primaryColor,
          //   // trailing: Switch(),
          // ),
          // ShadSwitch(
          //   // subtitle: Icon(Icons.share, color: theme.primaryColor),
          //   // title: 'Enable Sharing'.text(),
          //   value: settingsBloc.enableSharing(),
          //   onChanged: settingsBloc.enableSharing,
          //   // activeColor: theme.primaryColor,
          //   // trailing: Switch(),
          // ),
          // Column(
          //   children: [
          //     FTile(
          //       prefixIcon: Icon(Icons.restore, color: theme.colorScheme.error),
          //       title: 'Morning {reminderTimes().morning}'.text(),
          //       onPress: () async {
          //         final picked = await showTimePicker(
          //           context: context,
          //           initialTime: TimeOfDay.now(),
          //         );
          //         if (picked != null) {
          //           // reminderTimes(reminderTimes().copyWith(morning: picked));
          //         }
          //       },
          //     ),
          //     FTile(
          //       prefixIcon: Icon(Icons.restore, color: theme.colorScheme.error),
          //       title: 'Noon {reminderTimes().noon}'.text(),
          //       onPress: () async {
          //         final picked = await showTimePicker(
          //           context: context,
          //           initialTime: TimeOfDay.now(),
          //         );
          //         if (picked != null) {
          //           // reminderTimes(reminderTimes().copyWith(noon: picked));
          //         }
          //       },
          //     ),
          //     FTile(
          //       prefixIcon: Icon(Icons.restore, color: theme.colorScheme.error),
          //       title: 'Evening {reminderTimes().evening}'.text(),
          //       onPress: () async {
          //         // final picked = await showTimePicker(
          //         //   context: context,
          //         //   initialTime: TimeOfDay.now(),
          //         // );
          //         // if (picked != null) {
          //         //   reminderTimes(reminderTimes().copyWith(evening: picked));
          //         // }
          //       },
          //     ),
          //   ],
          // ),
          // ListTile(
          //   leading: Icon(Icons.restore, color: theme.colorScheme.error),
          //   title: 'Reset Settings'.text(),
          //   onTap: settingsBloc.settings() == Settings()
          //       ? null
          //       : () => settingsBloc.settings(Settings()),
          // ),
          SizedBox(height: 4),
          FTile(
            prefix: Icon(FLucideIcons.delete),
            title: Text('Clear All Notes'),
            onPress: () {
              apply(
                PushDialog(
                  PermanentlyDeleteAllNotesDialog(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class PermanentlyDeleteAllNotesDialog extends UI {
  @override
  Widget build(BuildContext context) {
    return FDialog(
      direction: Axis.horizontal,
      title: Text('DELETE ALL NOTES PERMANENTLY'),
      body: Text('ARE YOU SURE?'),
      actions: [
        FButton(
          variant: .destructive,
          onPress: () async {
            apply(RemoveAll<Note>());
            apply(Pop());
          },
          child: Text('CONFIRM'),
        ),
        FButton(
          variant: .outline,
          onPress: () => apply(Pop()),
          child: Text('CANCEL'),
        ),
      ],
    );
  }
}
