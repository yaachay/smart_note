// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:smart_note/core/storage/hive_type_ids.dart';
import 'package:smart_note/core/utils/converter_utils.dart';

part 'user.freezed.dart';
part 'user.g.dart';

// Single
User userFromJson(String str) => User.fromJson(str2Map(str));

String userToJson(User data) => map2Str(data);

@Freezed(copyWith: true)
@HiveType(typeId: HiveTypeIds.user)
abstract class User with _$User {
  const factory User({
    @HiveField(0) @JsonKey(name: 'userId') required String? userId,
    @HiveField(1) @JsonKey(name: 'userName') required String? userName,
    @HiveField(2) @JsonKey(name: 'userEmail') required String? userEmail,
    @HiveField(3) @JsonKey(name: 'photoURL') required String? photoURL,
    @HiveField(4) @JsonKey(name: 'createdAt') DateTime? createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
