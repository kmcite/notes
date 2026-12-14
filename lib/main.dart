import 'package:material_ui/material_ui.dart';
import 'package:notes/business/notes_store.dart';
import 'package:notes/business/theme_controller.dart';
import 'package:notes/features/notes/home_screen.dart';
import 'package:notes/features/notes/loading_screen.dart';
import 'package:notes/repositories/notes_repository.dart';
import 'package:notes/theme/app_theme.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = NotesRepository();
  final store = NotesStore(repository);
  await store.init();

  runApp(
    ProviderScope(
      overrides: [
        notesRepositoryProvider.overrideWithValue(repository),
        notesStoreProvider.overrideWithValue(store),
      ],
      child: const NotesApp(),
    ),
  );
}

class NotesApp extends SignalConsumer {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.call(notesStoreProvider);
    final theme = context.call(themeControllerProvider);

    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: theme.materialThemeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: store.loading
            ? const LoadingScreen(key: ValueKey('loading'))
            : const HomeScreen(key: ValueKey('home')),
      ),
    );
  }
}
