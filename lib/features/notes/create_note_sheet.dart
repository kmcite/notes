import 'package:flutter/material.dart';
import 'package:notes/state/notes_notifier.dart';
import 'package:notes/theme/liquid/liquid_components.dart';
import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:notes/theme/liquid/liquid_surface.dart';
import 'package:provider/provider.dart';

class CreateNoteSheet extends StatelessWidget {
  const CreateNoteSheet({super.key, required this.palette});

  final LiquidPalette palette;

  @override
  Widget build(BuildContext context) {
    final notes = context.read<NotesNotifier>();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
      child: LiquidSurface(
        palette: palette,
        blur: true,
        borderRadius: 24,
        elevation: LiquidElevation.high,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('New note', style: palette.title),
              const SizedBox(height: 16),
              LiquidTextField(
                key: const ValueKey('create-title'),
                palette: palette,
                label: 'Title',
                initialValue: '',
                onChanged: notes.updateDraftTitle,
              ),
              const SizedBox(height: 12),
              LiquidTextField(
                key: const ValueKey('create-details'),
                palette: palette,
                label: 'Details',
                initialValue: '',
                minLines: 4,
                maxLines: 8,
                onChanged: notes.updateDraftDetails,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: LiquidPrimaryButton(
                      palette: palette,
                      label: 'Cancel',
                      filled: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LiquidPrimaryButton(
                      palette: palette,
                      label: 'Save',
                      onPressed: () {
                        notes.saveDraft();
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
