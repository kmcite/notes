import 'package:material_ui/material_ui.dart';
import 'package:notes/business/home_query.dart';
import 'package:notes/models/home_filter.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

class HomeDrawer extends SignalConsumer {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final query = context.call(homeQueryProvider);
    final filter = query.homeFilter;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Notes',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            ...HomeFilter.values.map((f) {
              final selected = filter == f;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Material(
                  color: selected
                      ? scheme.secondaryContainer.withValues(alpha: 0.85)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(28),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    leading: Icon(
                      f.icon,
                      color: selected
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    title: Text(
                      f.label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    selected: selected,
                    onTap: () {
                      homeQueryProvider(context).setHomeFilter(f);
                      Navigator.pop(context);
                    },
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}