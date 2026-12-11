// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'post.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Post {

 String get id; String get title; String get body; Audience get audience; bool get pinned; DateTime get publishedAt; String get authorUid; String? get imageUrl;/// Événement auquel l'annonce est liée, le cas échéant.
 String? get eventId;/// Type de l'annonce (message ou annonce d'événement).
 AnnouncementType get type;/// Notifier les membres par push à la publication.
 bool get notifier;/// Date de la dernière modification du texte ou de la photo : les
/// membres voient « modifiée » sous la date (maquette AnnonceModifier).
 DateTime? get editedAt;
/// Create a copy of Post
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostCopyWith<Post> get copyWith => _$PostCopyWithImpl<Post>(this as Post, _$identity);

  /// Serializes this Post to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Post;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Post&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.audience, _this.audience) || other.audience == _this.audience)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.authorUid, _this.authorUid) || other.authorUid == _this.authorUid)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.notifier, _this.notifier) || other.notifier == _this.notifier)&&(identical(other.editedAt, _this.editedAt) || other.editedAt == _this.editedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Post;
  return Object.hash(runtimeType,_this.id,_this.title,_this.body,_this.audience,_this.pinned,_this.publishedAt,_this.authorUid,_this.imageUrl,_this.eventId,_this.type,_this.notifier,_this.editedAt);
}

@override
String toString() {
  final _this = this as Post;
  return 'Post(id: ${_this.id}, title: ${_this.title}, body: ${_this.body}, audience: ${_this.audience}, pinned: ${_this.pinned}, publishedAt: ${_this.publishedAt}, authorUid: ${_this.authorUid}, imageUrl: ${_this.imageUrl}, eventId: ${_this.eventId}, type: ${_this.type}, notifier: ${_this.notifier}, editedAt: ${_this.editedAt})';
}


}

/// @nodoc
abstract mixin class $PostCopyWith<$Res>  {
  factory $PostCopyWith(Post value, $Res Function(Post) _then) = _$PostCopyWithImpl;
@useResult
$Res call({
 String id, String title, String body, Audience audience, bool pinned, DateTime publishedAt, String authorUid, String? imageUrl, String? eventId, AnnouncementType type, bool notifier, DateTime? editedAt
});




}
/// @nodoc
class _$PostCopyWithImpl<$Res>
    implements $PostCopyWith<$Res> {
  _$PostCopyWithImpl(this._self, this._then);

  final Post _self;
  final $Res Function(Post) _then;

/// Create a copy of Post
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? body = null,Object? audience = null,Object? pinned = null,Object? publishedAt = null,Object? authorUid = null,Object? imageUrl = freezed,Object? eventId = freezed,Object? type = null,Object? notifier = null,Object? editedAt = freezed,}) {
  return _then(Post(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,audience: null == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as Audience,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AnnouncementType,notifier: null == notifier ? _self.notifier : notifier // ignore: cast_nullable_to_non_nullable
as bool,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Post].
extension PostPatterns on Post {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Post value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Post() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Post value)  $default,){
final _that = this;
switch (_that) {
case _Post():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Post value)?  $default,){
final _that = this;
switch (_that) {
case _Post() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String body,  Audience audience,  bool pinned,  DateTime publishedAt,  String authorUid,  String? imageUrl,  String? eventId,  AnnouncementType type,  bool notifier,  DateTime? editedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Post() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.audience,_that.pinned,_that.publishedAt,_that.authorUid,_that.imageUrl,_that.eventId,_that.type,_that.notifier,_that.editedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String body,  Audience audience,  bool pinned,  DateTime publishedAt,  String authorUid,  String? imageUrl,  String? eventId,  AnnouncementType type,  bool notifier,  DateTime? editedAt)  $default,) {final _that = this;
switch (_that) {
case _Post():
return $default(_that.id,_that.title,_that.body,_that.audience,_that.pinned,_that.publishedAt,_that.authorUid,_that.imageUrl,_that.eventId,_that.type,_that.notifier,_that.editedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String body,  Audience audience,  bool pinned,  DateTime publishedAt,  String authorUid,  String? imageUrl,  String? eventId,  AnnouncementType type,  bool notifier,  DateTime? editedAt)?  $default,) {final _that = this;
switch (_that) {
case _Post() when $default != null:
return $default(_that.id,_that.title,_that.body,_that.audience,_that.pinned,_that.publishedAt,_that.authorUid,_that.imageUrl,_that.eventId,_that.type,_that.notifier,_that.editedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Post implements Post {
  const _Post({required this.id, required this.title, required this.body, required this.audience, this.pinned = false, required this.publishedAt, required this.authorUid, this.imageUrl, this.eventId, this.type = AnnouncementType.message, this.notifier = false, this.editedAt});
  factory _Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);

@override final  String id;
@override final  String title;
@override final  String body;
@override final  Audience audience;
@override@JsonKey() final  bool pinned;
@override final  DateTime publishedAt;
@override final  String authorUid;
@override final  String? imageUrl;
/// Événement auquel l'annonce est liée, le cas échéant.
@override final  String? eventId;
/// Type de l'annonce (message ou annonce d'événement).
@override@JsonKey() final  AnnouncementType type;
/// Notifier les membres par push à la publication.
@override@JsonKey() final  bool notifier;
/// Date de la dernière modification du texte ou de la photo : les
/// membres voient « modifiée » sous la date (maquette AnnonceModifier).
@override final  DateTime? editedAt;

/// Create a copy of Post
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostCopyWith<_Post> get copyWith => __$PostCopyWithImpl<_Post>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Post&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.audience, audience) || other.audience == audience)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.authorUid, authorUid) || other.authorUid == authorUid)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.type, type) || other.type == type)&&(identical(other.notifier, notifier) || other.notifier == notifier)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,body,audience,pinned,publishedAt,authorUid,imageUrl,eventId,type,notifier,editedAt);
}

@override
String toString() {
    return 'Post(id: $id, title: $title, body: $body, audience: $audience, pinned: $pinned, publishedAt: $publishedAt, authorUid: $authorUid, imageUrl: $imageUrl, eventId: $eventId, type: $type, notifier: $notifier, editedAt: $editedAt)';
}


}

/// @nodoc
abstract mixin class _$PostCopyWith<$Res> implements $PostCopyWith<$Res> {
  factory _$PostCopyWith(_Post value, $Res Function(_Post) _then) = __$PostCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String body, Audience audience, bool pinned, DateTime publishedAt, String authorUid, String? imageUrl, String? eventId, AnnouncementType type, bool notifier, DateTime? editedAt
});




}
/// @nodoc
class __$PostCopyWithImpl<$Res>
    implements _$PostCopyWith<$Res> {
  __$PostCopyWithImpl(this._self, this._then);

  final _Post _self;
  final $Res Function(_Post) _then;

/// Create a copy of Post
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? body = null,Object? audience = null,Object? pinned = null,Object? publishedAt = null,Object? authorUid = null,Object? imageUrl = freezed,Object? eventId = freezed,Object? type = null,Object? notifier = null,Object? editedAt = freezed,}) {
  return _then(_Post(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,audience: null == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as Audience,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime,authorUid: null == authorUid ? _self.authorUid : authorUid // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AnnouncementType,notifier: null == notifier ? _self.notifier : notifier // ignore: cast_nullable_to_non_nullable
as bool,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
