import 'package:flutter/material.dart';
import 'package:notes/app/notes_app.dart';
import 'package:notes/data/local/notes_service.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notifier = NotesNotifier(NotesService());
  await notifier.init();
  runApp(
    ChangeNotifierProvider.value(
      value: notifier,
      child: const NotesApp(),
    ),
  );
}
