import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notes/business/note_editor.dart';
import 'package:notes/features/notes/compose_text_format.dart';
import 'package:notes/features/notes/note_color_picker.dart';
import 'package:notes/models/note_pattern.dart';
import 'package:notes/utils/signal.dart';
import 'package:share_plus/share_plus.dart';

Future<void> showComposeAddSheet(
  BuildContext context,
  NoteEditor editor,
) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _ComposeAddSheet(editor: editor, parentContext: context),
  );
}

Future<void> showComposeColorSheet(
  BuildContext context,
  bool isDark,
  NoteEditor editor,
) async {
  final note = editor.note;
  if (note == null) return;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _ComposeColorSheet(editor: editor, isDark: isDark),
  );
}

Future<void> showComposeFormatSheet(
  BuildContext context,
  TextEditingController bodyController,
) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _ComposeFormatSheet(bodyController: bodyController),
  );
}

Future<void> showComposeMenu(
  BuildContext context,
  NoteEditor editor, {
  required VoidCallback onFind,
  required VoidCallback onPop,
}) async {
  final note = editor.note;
  if (note == null) return;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _ComposeMenuSheet(
      editor: editor,
      parentContext: context,
      onFind: onFind,
      onPop: onPop,
    ),
  );
}

Future<void> showFindInNoteSheet(
  BuildContext context,
  TextEditingController titleController,
  TextEditingController bodyController,
) async {
  final queryController = TextEditingController();
  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _FindInNoteSheet(
        parentContext: context,
        titleController: titleController,
        bodyController: bodyController,
        queryController: queryController,
      ),
    );
  } finally {
    queryController.dispose();
  }
}

class _ComposeAddSheet extends SignalConsumer {
  const _ComposeAddSheet({
    required this.editor,
    required this.parentContext,
  });

  final NoteEditor editor;
  final BuildContext parentContext;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetTile(
          icon: Icons.checklist,
          label: 'Checkboxes',
          onTap: () {
            editor.convertToChecklist();
            Navigator.pop(context);
          },
        ),
        _SheetTile(
          icon: Icons.image_outlined,
          label: 'Photo',
          onTap: () async {
            Navigator.pop(context);
            final picker = ImagePicker();
            final file = await picker.pickImage(source: ImageSource.gallery);
            if (file != null) editor.addImagePath(file.path);
          },
        ),
        _SheetTile(
          icon: Icons.mic_none,
          label: 'Voice note',
          onTap: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(parentContext).showSnackBar(
              const SnackBar(content: Text('Voice notes coming soon')),
            );
          },
        ),
        _SheetTile(
          icon: Icons.draw_outlined,
          label: 'Drawing',
          onTap: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(parentContext).showSnackBar(
              const SnackBar(content: Text('Drawing coming soon')),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ComposeColorSheet extends SignalConsumer {
  const _ComposeColorSheet({
    required this.editor,
    required this.isDark,
  });

  final NoteEditor editor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final note = editor.note;
    if (note == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Color', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          NoteColorPicker(
            selected: note.color,
            isDark: isDark,
            onSelected: editor.setColor,
          ),
          const SizedBox(height: 20),
          Text(
            'Background pattern',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: NotePattern.values.map((p) {
              final selected = note.pattern == p;
              return ChoiceChip(
                label: Text(p.label),
                selected: selected,
                onSelected: (_) => editor.setPattern(p),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ComposeFormatSheet extends SignalConsumer {
  const _ComposeFormatSheet({required this.bodyController});

  final TextEditingController bodyController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Text style', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final entry in const [
                ('H1', ComposeTextStyle.h1),
                ('H2', ComposeTextStyle.h2),
                ('B', ComposeTextStyle.bold),
                ('I', ComposeTextStyle.italic),
                ('U', ComposeTextStyle.underline),
              ])
                ActionChip(
                  label: Text(entry.$1),
                  onPressed: () {
                    applyComposeFormat(bodyController, entry.$2);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposeMenuSheet extends SignalConsumer {
  const _ComposeMenuSheet({
    required this.editor,
    required this.parentContext,
    required this.onFind,
    required this.onPop,
  });

  final NoteEditor editor;
  final BuildContext parentContext;
  final VoidCallback onFind;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final note = editor.note;
    if (note == null) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetTile(
          icon: Icons.search,
          label: 'Find in note',
          onTap: () {
            Navigator.pop(context);
            onFind();
          },
        ),
        _SheetTile(
          icon: Icons.content_copy,
          label: 'Make a copy',
          onTap: () async {
            Navigator.pop(context);
            await editor.duplicate();
            if (parentContext.mounted) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(content: Text('Created a copy')),
              );
            }
          },
        ),
        _SheetTile(
          icon: Icons.send_outlined,
          label: 'Send',
          onTap: () {
            Navigator.pop(context);
            final body = note.isChecklist
                ? note.checklist.map((i) => '• ${i.text}').join('\n')
                : note.body;
            SharePlus.instance.share(
              ShareParams(text: '${note.title}\n\n$body'),
            );
          },
        ),
        _SheetTile(
          icon: Icons.delete_outline,
          label: 'Delete',
          destructive: true,
          onTap: () {
            Navigator.pop(context);
            onPop();
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _FindInNoteSheet extends SignalConsumer {
  const _FindInNoteSheet({
    required this.parentContext,
    required this.titleController,
    required this.bodyController,
    required this.queryController,
  });

  final BuildContext parentContext;
  final TextEditingController titleController;
  final TextEditingController bodyController;
  final TextEditingController queryController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Find in note', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: queryController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search…',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (q) {
              final title = titleController.text;
              final body = bodyController.text;
              final haystack = '$title\n$body'.toLowerCase();
              final needle = q.toLowerCase();
              final count = needle.isEmpty
                  ? 0
                  : haystack.split(needle).length - 1;
              ScaffoldMessenger.of(parentContext).showSnackBar(
                SnackBar(
                  content: Text(
                    count == 0
                        ? 'No matches'
                        : '$count match${count == 1 ? '' : 'es'}',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SheetTile extends SignalConsumer {
  const _SheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      onTap: onTap,
    );
  }
}
