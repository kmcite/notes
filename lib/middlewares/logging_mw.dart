import 'package:notes/actions/app_actions.dart';

void loggingMW(AppActions action) {
  print(action.runtimeType);
}
