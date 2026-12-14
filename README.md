# Notes

Keep-style Flutter notes app with **shared_database** storage. DI via `provider` / `ProviderScope`; reactivity via `signal` / `SignalConsumer`. UI is **Material 3** via `ThemeData`.

## Quick start

```bash
flutter pub get
flutter run
```

## Layout

```
lib/
  main.dart
  app/notes_app.dart          # MaterialApp + themes
  theme/app_theme.dart        # Light / dark M3 themes
  business/                   # NotesStore, HomeQuery, Selection, Editor, Theme
  models/                     # Note models + enums
  repositories/               # NotesRepository + GlobalVersionStore
  features/notes/             # Screens, sheets, widgets
```

## Signals

Fine-grained rebuilds via `lib/utils/signal.dart`:

```dart
final count = signal(0);

class CounterText extends SignalConsumer {
  const CounterText({super.key});
  @override
  Widget build(BuildContext context) => Text('${count.value}'); // auto-tracked
}

// count.value++; or count.set(1); or batch(() { ... });
```

## Sync

- Writes bump a global preference revision (`app.version.notes`)
- `NotesNotifier` polls that revision every 2s and refetches via `getAll` when it changes (no `watchCollection`)

## Theming

- `AppTheme.light()` / `AppTheme.dark()` — `ColorScheme.fromSeed`, M3 components
- Theme cycle in Settings (system / light / dark)