import 'package:notes/models/checklist_item.dart';
import 'package:notes/models/note_color.dart';
import 'package:notes/models/note_location.dart';
import 'package:notes/models/note_pattern.dart';

/// A single note. Serialized as JSON in shared_database (schema v2).
///
/// Location ([location]) is orthogonal to pin ([pinned]) and content
/// ([isChecklist], [images], …). Lifecycle helpers keep transitions valid.
class NoteModel {
  NoteModel({
    this.id = '',
    this.title = '',
    this.body = '',
    this.pinned = false,
    this.location = NoteLocation.notes,
    this.restoreLocation = NoteLocation.notes,
    this.color = NoteColor.defaultColor,
    this.pattern = NotePattern.none,
    this.isChecklist = false,
    List<ChecklistItem>? checklist,
    List<String>? images,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : checklist = checklist ?? <ChecklistItem>[],
        images = images ?? <String>[],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? createdAt ?? DateTime.now();

  /// Shared-database record id (UUID). Empty = not yet persisted.
  String id;

  bool get isPersisted => id.isNotEmpty;

  String title;
  String body;
  bool pinned;

  /// Current bucket: Notes / Archive / Bin.
  NoteLocation location;

  /// Where [restoreFromTrash] should return a trashed note.
  NoteLocation restoreLocation;

  NoteColor color;
  NotePattern pattern;

  bool isChecklist;
  List<ChecklistItem> checklist;
  List<String> images;

  DateTime createdAt;
  DateTime updatedAt;

  bool get isActive => location.isNotes;
  bool get isArchived => location.isArchive;
  bool get isTrashed => location.isTrash;

  /// Pinning is only meaningful outside the bin.
  bool get canPin => !isTrashed;

  bool get hasContent =>
      title.trim().isNotEmpty ||
      body.trim().isNotEmpty ||
      checklist.any((i) => i.text.trim().isNotEmpty) ||
      images.isNotEmpty;

  /// Short preview for home cards.
  String get cardPreview {
    if (isChecklist) {
      if (checklist.isEmpty) return '';
      return checklist
          .take(4)
          .map((i) => '${i.checked ? '✓' : '○'} ${i.text}')
          .join('\n');
    }
    return body;
  }

  int get checklistDoneCount => checklist.where((i) => i.checked).length;

  void touch([DateTime? at]) {
    updatedAt = at ?? DateTime.now();
  }

  void prepareForPersist() {
    if (isChecklist) {
      checklist = checklist.where((i) => i.text.trim().isNotEmpty).toList();
    }
    if (!isPersisted && isActive) {
      location = NoteLocation.notes;
      restoreLocation = NoteLocation.notes;
    }
    touch();
  }

  /// Notes → Archive.
  bool archive() {
    if (isArchived || isTrashed) return false;
    location = NoteLocation.archive;
    touch();
    return true;
  }

  /// Archive → Notes.
  bool unarchive() {
    if (!isArchived) return false;
    location = NoteLocation.notes;
    touch();
    return true;
  }

  /// Notes or Archive → Bin (remembers [restoreLocation]).
  bool moveToTrash() {
    if (isTrashed) return false;
    restoreLocation =
        location.isTrash ? NoteLocation.notes : location;
    location = NoteLocation.trash;
    touch();
    return true;
  }

  /// Bin → [restoreLocation] (Notes or Archive).
  bool restoreFromTrash() {
    if (!isTrashed) return false;
    location = restoreLocation.isTrash
        ? NoteLocation.notes
        : restoreLocation;
    touch();
    return true;
  }

  NoteModel copy() => NoteModel(
        id: id,
        title: title,
        body: body,
        pinned: pinned,
        location: location,
        restoreLocation: restoreLocation,
        color: color,
        pattern: pattern,
        isChecklist: isChecklist,
        checklist: checklist
            .map((i) => ChecklistItem(text: i.text, checked: i.checked))
            .toList(),
        images: List<String>.from(images),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  void restoreFrom(NoteModel other) {
    id = other.id;
    title = other.title;
    body = other.body;
    pinned = other.pinned;
    location = other.location;
    restoreLocation = other.restoreLocation;
    color = other.color;
    pattern = other.pattern;
    isChecklist = other.isChecklist;
    checklist = other.checklist
        .map((i) => ChecklistItem(text: i.text, checked: i.checked))
        .toList();
    images = List<String>.from(other.images);
    createdAt = other.createdAt;
    updatedAt = other.updatedAt;
  }

  bool sameContentAs(NoteModel other) =>
      title == other.title &&
      body == other.body &&
      pinned == other.pinned &&
      location == other.location &&
      restoreLocation == other.restoreLocation &&
      color == other.color &&
      pattern == other.pattern &&
      isChecklist == other.isChecklist &&
      _sameChecklist(other.checklist) &&
      _listEquals(images, other.images);

  bool _sameChecklist(List<ChecklistItem> other) {
    if (checklist.length != other.length) return false;
    for (var i = 0; i < checklist.length; i++) {
      if (checklist[i].text != other[i].text ||
          checklist[i].checked != other[i].checked) {
        return false;
      }
    }
    return true;
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: _parseId(json['id']),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      pinned: json['pinned'] as bool? ?? false,
      location: NoteLocation.fromName(json['location'] as String?),
      restoreLocation:
          NoteLocation.fromName(json['restoreLocation'] as String?),
      color: NoteColor.fromIndex(json['color'] as int? ?? 0),
      pattern: NotePattern.fromIndex(json['pattern'] as int? ?? 0),
      isChecklist: json['isChecklist'] as bool? ?? false,
      checklist: _parseChecklist(json['checklist']),
      images: _parseStringList(json['images']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']) ?? _parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'v': 3,
        'id': id,
        'title': title,
        'body': body,
        'pinned': pinned,
        'location': location.name,
        'restoreLocation': restoreLocation.name,
        'color': color.index,
        'pattern': pattern.index,
        'isChecklist': isChecklist,
        'checklist': checklist.map((e) => e.toJson()).toList(),
        'images': images,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static NoteModel fromRecord(String recordId, Map<String, dynamic> data) {
    final note = NoteModel.fromJson(data);
    if (note.id.isEmpty) note.id = recordId;
    return note;
  }

  static String _parseId(Object? raw) {
    if (raw == null) return '';
    final value = raw.toString();
    return value == '0' ? '' : value;
  }

  static List<ChecklistItem> _parseChecklist(Object? raw) {
    if (raw is! List) return <ChecklistItem>[];
    return raw
        .whereType<Map>()
        .map(
          (e) => ChecklistItem.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  static List<String> _parseStringList(Object? raw) {
    if (raw is! List) return <String>[];
    return raw.map((e) => e.toString()).toList();
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
