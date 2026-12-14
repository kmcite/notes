import 'package:material_ui/material_ui.dart';

enum ComposeTextStyle {
  h1,
  h2,
  bold,
  italic,
  underline;

  String get insertPrefix => switch (this) {
    ComposeTextStyle.h1 => '# ',
    ComposeTextStyle.h2 => '## ',
    ComposeTextStyle.bold => '**',
    ComposeTextStyle.italic => '_',
    ComposeTextStyle.underline => '<u>',
  };

  String get insertSuffix => switch (this) {
    ComposeTextStyle.bold => '**',
    ComposeTextStyle.italic => '_',
    ComposeTextStyle.underline => '</u>',
    _ => '',
  };
}

void applyComposeFormat(
  TextEditingController controller,
  ComposeTextStyle style,
) {
  final text = controller.text;
  final sel = controller.selection;
  final start = sel.start.clamp(0, text.length);
  final end = sel.end.clamp(0, text.length);

  if (start == end) {
    final insertion = '${style.insertPrefix}${style.insertSuffix}';
    final next = text.replaceRange(start, end, insertion);
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(
        offset: start + style.insertPrefix.length,
      ),
    );
    return;
  }

  final selected = text.substring(start, end);
  final wrapped =
      '${style.insertPrefix}$selected${style.insertSuffix}';
  final next = text.replaceRange(start, end, wrapped);
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection(
      baseOffset: start,
      extentOffset: start + wrapped.length,
    ),
  );
}