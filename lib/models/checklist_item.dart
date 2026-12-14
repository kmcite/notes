class ChecklistItem {
  ChecklistItem({required this.text, this.checked = false});

  String text;
  bool checked;

  Map<String, dynamic> toJson() => {'text': text, 'checked': checked};

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
    text: json['text'] as String? ?? '',
    checked: json['checked'] as bool? ?? false,
  );
}