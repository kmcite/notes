import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/actions/config_actions.dart';
import 'package:notes/models/note_type.dart';
import 'package:notes/models/available_themes.dart';
import 'package:notes/models/view_mode.dart';

class ConfigState {
  /// STATE
  NoteType page = .normal;
  String userName = '';
  ViewMode viewMode = .grid;
  bool dark = false;
  ThemeType currentTheme = availableThemes.first;

  /// COMPUTED
  FPlatformThemeData get effectiveTheme =>
      dark ? currentTheme.dark : currentTheme.light;
  ThemeMode get themeMode => dark ? .dark : .light;
  int get index => page.index;
}

ConfigState config(ConfigState state, action) {
  return switch (action) {
    PageChangedAction(:var page) => state..page = page,
    UserNameAction(:var userName) => state..userName = userName,
    ToggleViewModeAction() =>
      state
        ..viewMode = state.viewMode == ViewMode.list
            ? ViewMode.grid
            : ViewMode.list,
    ToggleDarkModeAction() => state..dark = !state.dark,
    ChangeThemeTypeAction(:var theme) => state..currentTheme = theme,
    _ => state,
  };
}
