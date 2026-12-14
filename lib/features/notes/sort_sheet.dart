import 'package:material_ui/material_ui.dart';
import 'package:notes/business/home_query.dart';
import 'package:notes/models/note_sort.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

void showSortSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => const _SortSheet(),
  );
}

class _SortSheet extends SignalConsumer {
  const _SortSheet();

  @override
  Widget build(BuildContext context) {
    final query = context(homeQueryProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Sort by',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ...NoteSort.values.map((sort) {
            final selected = query.noteSort == sort;
            return ListTile(
              leading: Icon(
                sort == NoteSort.date ? Icons.schedule : Icons.sort_by_alpha,
                color: selected ? Theme.of(context).colorScheme.primary : null,
              ),
              title: Text(sort.label),
              subtitle: Text(sort.sheetSubtitle),
              trailing: selected
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () {
                query.setNoteSort(sort);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}
