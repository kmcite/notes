import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:notes/business/notes.dart';
import 'package:notes/models/note.dart';
import 'package:notes/models/store.dart';
import 'package:notes/ui/ui.dart';

class ImagesScreen extends UI {
  const ImagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final images = state.notes.images;
    if (images.isEmpty) {
      return Icon(
        FLucideIcons.image,
        size: 96,
      );
    }
    return ListView.builder(
      itemCount: images.length,
      itemBuilder: (context, index) {
        final image = images.elementAt(index);
        return ImageNoteTile(note: image);
      },
    );
  }
}

class ImageNoteTile extends StatelessWidget {
  final Note note;
  const ImageNoteTile({super.key, required this.note});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            FAvatar.raw(),
          ],
        ),
        FButton.icon(
          onPress: () {
            // navigator.to(ImageNoteView(note: note));
          },
          child: Text('Show image'),
        ),
      ],
    );
  }
}
