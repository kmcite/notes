import 'package:material_ui/material_ui.dart';
import 'package:notes/business/home_query.dart';
import 'package:notes/business/theme_controller.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends SignalConsumer {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final theme = context.call(themeControllerProvider);
    final query = context.call(homeQueryProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final followsSystem = theme.followsSystem;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 28,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.person, color: scheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Settings', style: textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            secondary: Icon(
              followsSystem
                  ? Icons.brightness_auto
                  : Icons.brightness_auto_outlined,
            ),
            title: const Text('Use system theme'),
            subtitle: Text(
              followsSystem
                  ? 'Matches your device light / dark setting'
                  : 'Choose light or dark below',
            ),
            value: followsSystem,
            onChanged: (enabled) =>
                theme.setFollowsSystem(enabled, context: context),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: followsSystem
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined, size: 18),
                        ),
                      ],
                      selected: {theme.manualMode},
                      onSelectionChanged: (selected) {
                        theme.setManual(selected.first);
                      },
                    ),
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.view_module_outlined),
            title: const Text('Default layout'),
            subtitle: Text(query.gridView ? 'Grid' : 'List'),
            onTap: query.toggleGridView,
          ),
        ],
      ),
    );
  }
}
