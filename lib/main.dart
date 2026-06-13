import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import 'package:notes/actions/objectbox_actions.dart';
import 'package:notes/middlewares/navigation_mw.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/screens/home_screen.dart';
import 'package:notes/ui/ui.dart';

void main() => runApp(ApplicationView());

class ApplicationView extends UI {
  const ApplicationView({super.key});
  @override
  void init() {
    apply(InitObjectBoxAction());
  }

  @override
  Widget build(context) {
    final loading = state.loading;
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return FTheme(
          data: state.config.effectiveTheme.touch,
          child: child!,
        );
      },
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: state.config.themeMode,
      home: loading ? CircularProgressIndicator() : HomeScreen(),
    );
  }
}
