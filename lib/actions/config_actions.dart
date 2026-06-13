import 'package:notes/models/note_type.dart';
import 'package:notes/actions/app_actions.dart';
import 'package:notes/models/available_themes.dart';

class ConfigActions extends AppActions {
  const ConfigActions();
}

class PageChangedAction extends ConfigActions {
  final NoteType page;
  const PageChangedAction(this.page);
}

class UserNameAction extends ConfigActions {
  final String userName;
  const UserNameAction(this.userName);
}

class ToggleViewModeAction extends ConfigActions {
  const ToggleViewModeAction();
}

class ToggleDarkModeAction extends ConfigActions {
  const ToggleDarkModeAction();
}

class ChangeThemeTypeAction extends ConfigActions {
  final ThemeType theme;
  const ChangeThemeTypeAction({required this.theme});
}
