// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  userId: json['userId'] as String?,
  userName: json['userName'] as String?,
  userEmail: json['userEmail'] as String?,
  photoURL: json['photoURL'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'userId': instance.userId,
  'userName': instance.userName,
  'userEmail': instance.userEmail,
  'photoURL': instance.photoURL,
  'createdAt': instance.createdAt?.toIso8601String(),
};
