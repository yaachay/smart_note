// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_note/core/core.dart';

part 'note.freezed.dart';
part 'note.g.dart';

// Single
Note noteFromJson(String str) => Note.fromJson(str2Map(str));

String noteToJson(Note data) => map2Str(data);

// List
List<Note> notesFromJson(String str) =>
    List<Note>.from(str2MapList(str).map(Note.fromJson));

String notesToJson(List<Note> data) => mapList2Str(data);

@Freezed(copyWith: true)
@HiveType(typeId: HiveTypeIds.note)
abstract class Note with _$Note {
  const factory Note({
    @HiveField(0) @JsonKey(name: 'noteId') required String? noteId,
    @HiveField(1) @JsonKey(name: 'content') required String? content,
    @HiveField(2) @JsonKey(name: 'createdAt') DateTime? createdAt,
    @HiveField(3) @JsonKey(name: 'updatedAt') DateTime? updatedAt,
    @HiveField(4) @JsonKey(name: 'ownerId') String? ownerId,
  }) = _Note;

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);
}
