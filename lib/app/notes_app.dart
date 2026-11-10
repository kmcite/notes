import 'package:flutter/material.dart';
import 'package:notes/features/notes/home_screen.dart';
import 'package:notes/features/notes/loading_screen.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:notes/theme/liquid/liquid_components.dart';
import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:notes/theme/liquid/liquid_palette_context.dart';
import 'package:provider/provider.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesNotifier>();

    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: LiquidPalette.light.toMaterialTheme(),
      darkTheme: LiquidPalette.dark.toMaterialTheme(),
      themeMode: notes.materialThemeMode,
      builder: (context, child) => LiquidCanvas(
        palette: context.watchLiquidPalette(),
        child: child ?? const SizedBox.shrink(),
      ),
      home: notes.loading
          ? LoadingScreen(palette: context.watchLiquidPalette())
          : const HomeScreen(),
    );
  }
}
