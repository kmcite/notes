import 'package:material_ui/material_ui.dart';
import 'package:notes/models/checklist_item.dart';
import 'package:notes/utils/signal.dart';

typedef ChecklistTextChanged = void Function(int index, String text);
typedef ChecklistToggle = void Function(int index);
typedef ChecklistRemove = void Function(int index);

class ChecklistFields extends SignalConsumer {
  const ChecklistFields({
    super.key,
    required this.items,
    required this.onTextChanged,
    required this.onToggle,
    required this.onRemove,
    required this.onAdd,
  });

  final List<ChecklistItem> items;
  final ChecklistTextChanged onTextChanged;
  final ChecklistToggle onToggle;
  final ChecklistRemove onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(items.length, (index) {
          final item = items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: item.checked,
                  onChanged: (_) => onToggle(index),
                  visualDensity: VisualDensity.compact,
                ),
                Expanded(
                  child: TextFormField(
                    initialValue: item.text,
                    key: ValueKey('checklist-$index'),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      decoration: item.checked
                          ? TextDecoration.lineThrough
                          : null,
                      color: item.checked
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'List item',
                      border: InputBorder.none,
                    ),
                    onChanged: (v) => onTextChanged(index, v),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onRemove(index),
                  icon: Icon(Icons.close, size: 18, color: scheme.outline),
                ),
              ],
            ),
          );
        }),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        ),
      ],
    );
  }
}
