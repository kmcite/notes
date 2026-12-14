import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:notes/business/note_editor.dart';
import 'package:notes/business/theme_controller.dart';
import 'package:notes/features/notes/checklist_fields.dart';
import 'package:notes/features/notes/compose_sheets.dart';
import 'package:notes/features/notes/confirm_delete_dialog.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/models/note_pattern.dart';
import 'package:notes/utils/provider.dart';
import 'package:notes/utils/signal.dart';

class NoteComposeScreen extends StatefulWidget {
  const NoteComposeScreen({super.key});

  @override
  State<NoteComposeScreen> createState() => _NoteComposeScreenState();
}

class _NoteComposeScreenState extends State<NoteComposeScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final note = context.call(noteEditorProvider).note;
    if (note != null) {
      _titleController.text = note.title;
      _bodyController.text = note.body;
    }
    _titleController.addListener(_syncTitle);
    _bodyController.addListener(_syncBody);
    _initialized = true;
  }

  void _syncTitle() =>
      noteEditorProvider(context).updateTitle(_titleController.text);

  void _syncBody() =>
      noteEditorProvider(context).updateBody(_bodyController.text);

  @override
  void dispose() {
    _titleController.removeListener(_syncTitle);
    _bodyController.removeListener(_syncBody);
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    noteEditorProvider(context).saveOnClose();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return _ComposeBody(
      titleController: _titleController,
      bodyController: _bodyController,
      onClose: _close,
    );
  }
}

class _ComposeBody extends SignalConsumer {
  const _ComposeBody({
    required this.titleController,
    required this.bodyController,
    required this.onClose,
  });

  final TextEditingController titleController;
  final TextEditingController bodyController;
  final Future<void> Function() onClose;

  @override
  Widget build(BuildContext context) {
    final editor = context.call(noteEditorProvider);
    final themeCtrl = context.call(themeControllerProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = editor.note;

    if (note == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = themeCtrl.isDark(context);
    final bg = note.color == NoteColor.defaultColor
        ? scheme.surface
        : note.color.color(dark: isDark);
    final patternColor = scheme.onSurface.withValues(alpha: 0.06);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(onClose());
      },
      child: Scaffold(
        backgroundColor: bg,
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (note.pattern != NotePattern.none)
              CustomPaint(
                painter: NotePatternPainter(
                  pattern: note.pattern,
                  color: patternColor,
                ),
              ),
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: onClose,
                        ),
                        const Spacer(),
                        if (note.canPin)
                          IconButton(
                            tooltip: note.pinned ? 'Unpin' : 'Pin',
                            icon: Icon(
                              note.pinned
                                  ? Icons.push_pin
                                  : Icons.push_pin_outlined,
                            ),
                            onPressed: editor.togglePin,
                          ),
                        if (note.isTrashed)
                          IconButton(
                            tooltip: 'Restore',
                            icon: const Icon(Icons.restore_from_trash),
                            onPressed: () {
                              editor.restore();
                              if (context.mounted) Navigator.pop(context);
                            },
                          )
                        else if (note.isArchived)
                          IconButton(
                            tooltip: 'Unarchive',
                            icon: const Icon(Icons.unarchive_outlined),
                            onPressed: () {
                              editor.unarchive();
                              if (context.mounted) Navigator.pop(context);
                            },
                          )
                        else
                          IconButton(
                            tooltip: 'Archive',
                            icon: const Icon(Icons.archive_outlined),
                            onPressed: () {
                              editor.archive();
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    children: [
                      TextField(
                        controller: titleController,
                        style: theme.textTheme.headlineSmall,
                        decoration: const InputDecoration(
                          hintText: 'Title',
                          border: InputBorder.none,
                        ),
                        maxLines: null,
                      ),
                      const SizedBox(height: 8),
                      if (note.images.isNotEmpty)
                        ...note.images.map(
                          (path) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(path),
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox(
                                  height: 80,
                                  child: Center(
                                    child: Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (note.isChecklist)
                        ChecklistFields(
                          items: note.checklist,
                          onTextChanged: editor.updateChecklistItem,
                          onToggle: editor.toggleChecklistItem,
                          onRemove: editor.removeChecklistItem,
                          onAdd: editor.addChecklistItem,
                        )
                      else
                        TextField(
                          controller: bodyController,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.45,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Note',
                            border: InputBorder.none,
                          ),
                          minLines: 12,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                        ),
                    ],
                  ),
                ),
                Material(
                  elevation: 3,
                  color: scheme.surfaceContainerHigh,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Add',
                            icon: const Icon(Icons.add),
                            onPressed: () =>
                                showComposeAddSheet(context, editor),
                          ),
                          IconButton(
                            tooltip: 'Color & pattern',
                            icon: const Icon(Icons.palette_outlined),
                            onPressed: () => showComposeColorSheet(
                              context,
                              isDark,
                              editor,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Formatting',
                            icon: const Icon(Icons.text_fields),
                            onPressed: note.isChecklist
                                ? null
                                : () => showComposeFormatSheet(
                                      context,
                                      bodyController,
                                    ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'More',
                            icon: const Icon(Icons.more_vert),
                            onPressed: () => showComposeMenu(
                              context,
                              editor,
                              onFind: () => showFindInNoteSheet(
                                context,
                                titleController,
                                bodyController,
                              ),
                              onPop: () async {
                                if (note.isTrashed) {
                                  if (await confirmDeleteForever(context)) {
                                    editor.deletePermanently();
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                    }
                                  }
                                } else if (await confirmMoveToTrash(context)) {
                                  editor.trash();
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
