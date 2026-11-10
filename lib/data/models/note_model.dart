import 'package:notes/data/models/note_status.dart';
import 'package:notes/data/models/note_type.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox entity. UIDs match the original `Note` schema for in-place upgrades.
@Entity(uid: 6080516527894194749)
class NoteModel {
  @Id()
  @Property(uid: 4742901106789286176)
  int id;

  @Property(uid: 534990405094751321)
  String title;

  @Property(uid: 8775641030859732068)
  String details;

  @Property(uid: 7183216039681155326)
  bool editing;

  @Property(uid: 762996658688384107)
  int statusIndex = 0;

  @Property(uid: 2969041486344561531)
  int typeIndex = 0;

  @Property(uid: 3835512858604430729)
  int wasBeforeIndex = 0;

  @Transient()
  NoteStatus get noteStatus => NoteStatus.values[statusIndex];
  set noteStatus(NoteStatus value) => statusIndex = value.index;

  @Transient()
  NoteType get noteType => NoteType.values[typeIndex];
  set noteType(NoteType value) => typeIndex = value.index;

  @Transient()
  NoteType get wasBefore => NoteType.values[wasBeforeIndex];
  set wasBefore(NoteType value) => wasBeforeIndex = value.index;

  @Property(type: PropertyType.date, uid: 5337529481251879145)
  DateTime timeCreated;

  NoteModel({
    this.id = 0,
    this.title = '',
    this.details = '',
    this.editing = false,
  }) : timeCreated = DateTime.now();
}
