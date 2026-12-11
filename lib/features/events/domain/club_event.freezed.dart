// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'club_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClubEvent {

 String get id; String get title; EventType get type; Audience get audience; DateTime get startsAt; String get location;/// Nombre de places ; 0 = sans limite.
 int get capacity;/// Prix en FCFA ; 0 = gratuit.
 int get priceXof; String? get description; String? get imageUrl; String? get matchId; DateTime? get createdAt;/// Renseigné quand la présidence ou le super admin annule l'événement.
 DateTime? get cancelledAt; String? get cancelReason;
/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClubEventCopyWith<ClubEvent> get copyWith => _$ClubEventCopyWithImpl<ClubEvent>(this as ClubEvent, _$identity);

  /// Serializes this ClubEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClubEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClubEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.audience, _this.audience) || other.audience == _this.audience)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.priceXof, _this.priceXof) || other.priceXof == _this.priceXof)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.matchId, _this.matchId) || other.matchId == _this.matchId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClubEvent;
  return Object.hash(runtimeType,_this.id,_this.title,_this.type,_this.audience,_this.startsAt,_this.location,_this.capacity,_this.priceXof,_this.description,_this.imageUrl,_this.matchId,_this.createdAt,_this.cancelledAt,_this.cancelReason);
}

@override
String toString() {
  final _this = this as ClubEvent;
  return 'ClubEvent(id: ${_this.id}, title: ${_this.title}, type: ${_this.type}, audience: ${_this.audience}, startsAt: ${_this.startsAt}, location: ${_this.location}, capacity: ${_this.capacity}, priceXof: ${_this.priceXof}, description: ${_this.description}, imageUrl: ${_this.imageUrl}, matchId: ${_this.matchId}, createdAt: ${_this.createdAt}, cancelledAt: ${_this.cancelledAt}, cancelReason: ${_this.cancelReason})';
}


}

/// @nodoc
abstract mixin class $ClubEventCopyWith<$Res>  {
  factory $ClubEventCopyWith(ClubEvent value, $Res Function(ClubEvent) _then) = _$ClubEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, EventType type, Audience audience, DateTime startsAt, String location, int capacity, int priceXof, String? description, String? imageUrl, String? matchId, DateTime? createdAt, DateTime? cancelledAt, String? cancelReason
});




}
/// @nodoc
class _$ClubEventCopyWithImpl<$Res>
    implements $ClubEventCopyWith<$Res> {
  _$ClubEventCopyWithImpl(this._self, this._then);

  final ClubEvent _self;
  final $Res Function(ClubEvent) _then;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? type = null,Object? audience = null,Object? startsAt = null,Object? location = null,Object? capacity = null,Object? priceXof = null,Object? description = freezed,Object? imageUrl = freezed,Object? matchId = freezed,Object? createdAt = freezed,Object? cancelledAt = freezed,Object? cancelReason = freezed,}) {
  return _then(ClubEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as EventType,audience: null == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as Audience,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,priceXof: null == priceXof ? _self.priceXof : priceXof // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClubEvent].
extension ClubEventPatterns on ClubEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClubEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClubEvent value)  $default,){
final _that = this;
switch (_that) {
case _ClubEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClubEvent value)?  $default,){
final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  EventType type,  Audience audience,  DateTime startsAt,  String location,  int capacity,  int priceXof,  String? description,  String? imageUrl,  String? matchId,  DateTime? createdAt,  DateTime? cancelledAt,  String? cancelReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
return $default(_that.id,_that.title,_that.type,_that.audience,_that.startsAt,_that.location,_that.capacity,_that.priceXof,_that.description,_that.imageUrl,_that.matchId,_that.createdAt,_that.cancelledAt,_that.cancelReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  EventType type,  Audience audience,  DateTime startsAt,  String location,  int capacity,  int priceXof,  String? description,  String? imageUrl,  String? matchId,  DateTime? createdAt,  DateTime? cancelledAt,  String? cancelReason)  $default,) {final _that = this;
switch (_that) {
case _ClubEvent():
return $default(_that.id,_that.title,_that.type,_that.audience,_that.startsAt,_that.location,_that.capacity,_that.priceXof,_that.description,_that.imageUrl,_that.matchId,_that.createdAt,_that.cancelledAt,_that.cancelReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  EventType type,  Audience audience,  DateTime startsAt,  String location,  int capacity,  int priceXof,  String? description,  String? imageUrl,  String? matchId,  DateTime? createdAt,  DateTime? cancelledAt,  String? cancelReason)?  $default,) {final _that = this;
switch (_that) {
case _ClubEvent() when $default != null:
return $default(_that.id,_that.title,_that.type,_that.audience,_that.startsAt,_that.location,_that.capacity,_that.priceXof,_that.description,_that.imageUrl,_that.matchId,_that.createdAt,_that.cancelledAt,_that.cancelReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClubEvent extends ClubEvent {
  const _ClubEvent({required this.id, required this.title, required this.type, required this.audience, required this.startsAt, required this.location, this.capacity = 0, this.priceXof = 0, this.description, this.imageUrl, this.matchId, this.createdAt, this.cancelledAt, this.cancelReason}): super._();
  factory _ClubEvent.fromJson(Map<String, dynamic> json) => _$ClubEventFromJson(json);

@override final  String id;
@override final  String title;
@override final  EventType type;
@override final  Audience audience;
@override final  DateTime startsAt;
@override final  String location;
/// Nombre de places ; 0 = sans limite.
@override@JsonKey() final  int capacity;
/// Prix en FCFA ; 0 = gratuit.
@override@JsonKey() final  int priceXof;
@override final  String? description;
@override final  String? imageUrl;
@override final  String? matchId;
@override final  DateTime? createdAt;
/// Renseigné quand la présidence ou le super admin annule l'événement.
@override final  DateTime? cancelledAt;
@override final  String? cancelReason;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClubEventCopyWith<_ClubEvent> get copyWith => __$ClubEventCopyWithImpl<_ClubEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClubEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClubEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.audience, audience) || other.audience == audience)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.location, location) || other.location == location)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.priceXof, priceXof) || other.priceXof == priceXof)&&(identical(other.description, description) || other.description == description)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,type,audience,startsAt,location,capacity,priceXof,description,imageUrl,matchId,createdAt,cancelledAt,cancelReason);
}

@override
String toString() {
    return 'ClubEvent(id: $id, title: $title, type: $type, audience: $audience, startsAt: $startsAt, location: $location, capacity: $capacity, priceXof: $priceXof, description: $description, imageUrl: $imageUrl, matchId: $matchId, createdAt: $createdAt, cancelledAt: $cancelledAt, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class _$ClubEventCopyWith<$Res> implements $ClubEventCopyWith<$Res> {
  factory _$ClubEventCopyWith(_ClubEvent value, $Res Function(_ClubEvent) _then) = __$ClubEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, EventType type, Audience audience, DateTime startsAt, String location, int capacity, int priceXof, String? description, String? imageUrl, String? matchId, DateTime? createdAt, DateTime? cancelledAt, String? cancelReason
});




}
/// @nodoc
class __$ClubEventCopyWithImpl<$Res>
    implements _$ClubEventCopyWith<$Res> {
  __$ClubEventCopyWithImpl(this._self, this._then);

  final _ClubEvent _self;
  final $Res Function(_ClubEvent) _then;

/// Create a copy of ClubEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? type = null,Object? audience = null,Object? startsAt = null,Object? location = null,Object? capacity = null,Object? priceXof = null,Object? description = freezed,Object? imageUrl = freezed,Object? matchId = freezed,Object? createdAt = freezed,Object? cancelledAt = freezed,Object? cancelReason = freezed,}) {
  return _then(_ClubEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as EventType,audience: null == audience ? _self.audience : audience // ignore: cast_nullable_to_non_nullable
as Audience,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,priceXof: null == priceXof ? _self.priceXof : priceXof // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
