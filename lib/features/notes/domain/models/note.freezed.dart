// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Note {

@HiveField(0)@JsonKey(name: 'noteId') String? get noteId;@HiveField(1)@JsonKey(name: 'content') String? get content;@HiveField(2)@JsonKey(name: 'createdAt') DateTime? get createdAt;@HiveField(3)@JsonKey(name: 'updatedAt') DateTime? get updatedAt;@HiveField(4)@JsonKey(name: 'ownerId') String? get ownerId;
/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteCopyWith<Note> get copyWith => _$NoteCopyWithImpl<Note>(this as Note, _$identity);

  /// Serializes this Note to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Note&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,noteId,content,createdAt,updatedAt,ownerId);

@override
String toString() {
  return 'Note(noteId: $noteId, content: $content, createdAt: $createdAt, updatedAt: $updatedAt, ownerId: $ownerId)';
}


}

/// @nodoc
abstract mixin class $NoteCopyWith<$Res>  {
  factory $NoteCopyWith(Note value, $Res Function(Note) _then) = _$NoteCopyWithImpl;
@useResult
$Res call({
@HiveField(0)@JsonKey(name: 'noteId') String? noteId,@HiveField(1)@JsonKey(name: 'content') String? content,@HiveField(2)@JsonKey(name: 'createdAt') DateTime? createdAt,@HiveField(3)@JsonKey(name: 'updatedAt') DateTime? updatedAt,@HiveField(4)@JsonKey(name: 'ownerId') String? ownerId
});




}
/// @nodoc
class _$NoteCopyWithImpl<$Res>
    implements $NoteCopyWith<$Res> {
  _$NoteCopyWithImpl(this._self, this._then);

  final Note _self;
  final $Res Function(Note) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noteId = freezed,Object? content = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? ownerId = freezed,}) {
  return _then(_self.copyWith(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Note].
extension NotePatterns on Note {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Note value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Note() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Note value)  $default,){
final _that = this;
switch (_that) {
case _Note():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Note value)?  $default,){
final _that = this;
switch (_that) {
case _Note() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@HiveField(0)@JsonKey(name: 'noteId')  String? noteId, @HiveField(1)@JsonKey(name: 'content')  String? content, @HiveField(2)@JsonKey(name: 'createdAt')  DateTime? createdAt, @HiveField(3)@JsonKey(name: 'updatedAt')  DateTime? updatedAt, @HiveField(4)@JsonKey(name: 'ownerId')  String? ownerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Note() when $default != null:
return $default(_that.noteId,_that.content,_that.createdAt,_that.updatedAt,_that.ownerId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@HiveField(0)@JsonKey(name: 'noteId')  String? noteId, @HiveField(1)@JsonKey(name: 'content')  String? content, @HiveField(2)@JsonKey(name: 'createdAt')  DateTime? createdAt, @HiveField(3)@JsonKey(name: 'updatedAt')  DateTime? updatedAt, @HiveField(4)@JsonKey(name: 'ownerId')  String? ownerId)  $default,) {final _that = this;
switch (_that) {
case _Note():
return $default(_that.noteId,_that.content,_that.createdAt,_that.updatedAt,_that.ownerId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@HiveField(0)@JsonKey(name: 'noteId')  String? noteId, @HiveField(1)@JsonKey(name: 'content')  String? content, @HiveField(2)@JsonKey(name: 'createdAt')  DateTime? createdAt, @HiveField(3)@JsonKey(name: 'updatedAt')  DateTime? updatedAt, @HiveField(4)@JsonKey(name: 'ownerId')  String? ownerId)?  $default,) {final _that = this;
switch (_that) {
case _Note() when $default != null:
return $default(_that.noteId,_that.content,_that.createdAt,_that.updatedAt,_that.ownerId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Note implements Note {
  const _Note({@HiveField(0)@JsonKey(name: 'noteId') required this.noteId, @HiveField(1)@JsonKey(name: 'content') required this.content, @HiveField(2)@JsonKey(name: 'createdAt') this.createdAt, @HiveField(3)@JsonKey(name: 'updatedAt') this.updatedAt, @HiveField(4)@JsonKey(name: 'ownerId') this.ownerId});
  factory _Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

@override@HiveField(0)@JsonKey(name: 'noteId') final  String? noteId;
@override@HiveField(1)@JsonKey(name: 'content') final  String? content;
@override@HiveField(2)@JsonKey(name: 'createdAt') final  DateTime? createdAt;
@override@HiveField(3)@JsonKey(name: 'updatedAt') final  DateTime? updatedAt;
@override@HiveField(4)@JsonKey(name: 'ownerId') final  String? ownerId;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteCopyWith<_Note> get copyWith => __$NoteCopyWithImpl<_Note>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Note&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,noteId,content,createdAt,updatedAt,ownerId);

@override
String toString() {
  return 'Note(noteId: $noteId, content: $content, createdAt: $createdAt, updatedAt: $updatedAt, ownerId: $ownerId)';
}


}

/// @nodoc
abstract mixin class _$NoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory _$NoteCopyWith(_Note value, $Res Function(_Note) _then) = __$NoteCopyWithImpl;
@override @useResult
$Res call({
@HiveField(0)@JsonKey(name: 'noteId') String? noteId,@HiveField(1)@JsonKey(name: 'content') String? content,@HiveField(2)@JsonKey(name: 'createdAt') DateTime? createdAt,@HiveField(3)@JsonKey(name: 'updatedAt') DateTime? updatedAt,@HiveField(4)@JsonKey(name: 'ownerId') String? ownerId
});




}
/// @nodoc
class __$NoteCopyWithImpl<$Res>
    implements _$NoteCopyWith<$Res> {
  __$NoteCopyWithImpl(this._self, this._then);

  final _Note _self;
  final $Res Function(_Note) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noteId = freezed,Object? content = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? ownerId = freezed,}) {
  return _then(_Note(
noteId: freezed == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
