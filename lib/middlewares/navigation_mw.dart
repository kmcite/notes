import 'package:flutter/material.dart';
import 'package:notes/actions/navigation_actions.dart';

final navigatorKey = GlobalKey<NavigatorState>();

navigationMW(action) {
  if (action is NavigationActions) {
    switch (action) {
      case Pop():
        navigatorKey.currentState?.pop();
        break;
      case Push(:final page):
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (context) => page),
        );
        break;
      case PushDialog(:final dialog):
        if (navigatorKey.currentContext != null)
          showDialog(
            context: navigatorKey.currentContext!,
            builder: (context) => dialog,
          );
        break;
    }
  }
}
