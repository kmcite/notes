import 'package:flutter/material.dart' show Widget;
import 'package:notes/actions/app_actions.dart';

class NavigationActions extends AppActions {}

class Pop implements NavigationActions {}

class Push implements NavigationActions {
  final Widget page;
  Push(this.page);
}

class PushDialog implements NavigationActions {
  final Widget dialog;
  PushDialog(this.dialog);
}
