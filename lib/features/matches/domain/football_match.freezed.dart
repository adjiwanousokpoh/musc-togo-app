// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'football_match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FootballMatch {

 String get id; String get competition; String get opponent; bool get home; DateTime get kickoffAt; MatchStatus get status; int? get goalsFor; int? get goalsAgainst; String? get venue; String? get opponentCrest;
/// Create a copy of FootballMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FootballMatchCopyWith<FootballMatch> get copyWith => _$FootballMatchCopyWithImpl<FootballMatch>(this as FootballMatch, _$identity);

  /// Serializes this FootballMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FootballMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FootballMatch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.competition, _this.competition) || other.competition == _this.competition)&&(identical(other.opponent, _this.opponent) || other.opponent == _this.opponent)&&(identical(other.home, _this.home) || other.home == _this.home)&&(identical(other.kickoffAt, _this.kickoffAt) || other.kickoffAt == _this.kickoffAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.goalsFor, _this.goalsFor) || other.goalsFor == _this.goalsFor)&&(identical(other.goalsAgainst, _this.goalsAgainst) || other.goalsAgainst == _this.goalsAgainst)&&(identical(other.venue, _this.venue) || other.venue == _this.venue)&&(identical(other.opponentCrest, _this.opponentCrest) || other.opponentCrest == _this.opponentCrest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FootballMatch;
  return Object.hash(runtimeType,_this.id,_this.competition,_this.opponent,_this.home,_this.kickoffAt,_this.status,_this.goalsFor,_this.goalsAgainst,_this.venue,_this.opponentCrest);
}

@override
String toString() {
  final _this = this as FootballMatch;
  return 'FootballMatch(id: ${_this.id}, competition: ${_this.competition}, opponent: ${_this.opponent}, home: ${_this.home}, kickoffAt: ${_this.kickoffAt}, status: ${_this.status}, goalsFor: ${_this.goalsFor}, goalsAgainst: ${_this.goalsAgainst}, venue: ${_this.venue}, opponentCrest: ${_this.opponentCrest})';
}


}

/// @nodoc
abstract mixin class $FootballMatchCopyWith<$Res>  {
  factory $FootballMatchCopyWith(FootballMatch value, $Res Function(FootballMatch) _then) = _$FootballMatchCopyWithImpl;
@useResult
$Res call({
 String id, String competition, String opponent, bool home, DateTime kickoffAt, MatchStatus status, int? goalsFor, int? goalsAgainst, String? venue, String? opponentCrest
});




}
/// @nodoc
class _$FootballMatchCopyWithImpl<$Res>
    implements $FootballMatchCopyWith<$Res> {
  _$FootballMatchCopyWithImpl(this._self, this._then);

  final FootballMatch _self;
  final $Res Function(FootballMatch) _then;

/// Create a copy of FootballMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? competition = null,Object? opponent = null,Object? home = null,Object? kickoffAt = null,Object? status = null,Object? goalsFor = freezed,Object? goalsAgainst = freezed,Object? venue = freezed,Object? opponentCrest = freezed,}) {
  return _then(FootballMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competition: null == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as String,opponent: null == opponent ? _self.opponent : opponent // ignore: cast_nullable_to_non_nullable
as String,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as bool,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,goalsFor: freezed == goalsFor ? _self.goalsFor : goalsFor // ignore: cast_nullable_to_non_nullable
as int?,goalsAgainst: freezed == goalsAgainst ? _self.goalsAgainst : goalsAgainst // ignore: cast_nullable_to_non_nullable
as int?,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,opponentCrest: freezed == opponentCrest ? _self.opponentCrest : opponentCrest // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FootballMatch].
extension FootballMatchPatterns on FootballMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FootballMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FootballMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FootballMatch value)  $default,){
final _that = this;
switch (_that) {
case _FootballMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FootballMatch value)?  $default,){
final _that = this;
switch (_that) {
case _FootballMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String competition,  String opponent,  bool home,  DateTime kickoffAt,  MatchStatus status,  int? goalsFor,  int? goalsAgainst,  String? venue,  String? opponentCrest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FootballMatch() when $default != null:
return $default(_that.id,_that.competition,_that.opponent,_that.home,_that.kickoffAt,_that.status,_that.goalsFor,_that.goalsAgainst,_that.venue,_that.opponentCrest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String competition,  String opponent,  bool home,  DateTime kickoffAt,  MatchStatus status,  int? goalsFor,  int? goalsAgainst,  String? venue,  String? opponentCrest)  $default,) {final _that = this;
switch (_that) {
case _FootballMatch():
return $default(_that.id,_that.competition,_that.opponent,_that.home,_that.kickoffAt,_that.status,_that.goalsFor,_that.goalsAgainst,_that.venue,_that.opponentCrest);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String competition,  String opponent,  bool home,  DateTime kickoffAt,  MatchStatus status,  int? goalsFor,  int? goalsAgainst,  String? venue,  String? opponentCrest)?  $default,) {final _that = this;
switch (_that) {
case _FootballMatch() when $default != null:
return $default(_that.id,_that.competition,_that.opponent,_that.home,_that.kickoffAt,_that.status,_that.goalsFor,_that.goalsAgainst,_that.venue,_that.opponentCrest);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FootballMatch implements FootballMatch {
  const _FootballMatch({required this.id, required this.competition, required this.opponent, required this.home, required this.kickoffAt, this.status = MatchStatus.scheduled, this.goalsFor, this.goalsAgainst, this.venue, this.opponentCrest});
  factory _FootballMatch.fromJson(Map<String, dynamic> json) => _$FootballMatchFromJson(json);

@override final  String id;
@override final  String competition;
@override final  String opponent;
@override final  bool home;
@override final  DateTime kickoffAt;
@override@JsonKey() final  MatchStatus status;
@override final  int? goalsFor;
@override final  int? goalsAgainst;
@override final  String? venue;
@override final  String? opponentCrest;

/// Create a copy of FootballMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FootballMatchCopyWith<_FootballMatch> get copyWith => __$FootballMatchCopyWithImpl<_FootballMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FootballMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FootballMatch&&(identical(other.id, id) || other.id == id)&&(identical(other.competition, competition) || other.competition == competition)&&(identical(other.opponent, opponent) || other.opponent == opponent)&&(identical(other.home, home) || other.home == home)&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.goalsFor, goalsFor) || other.goalsFor == goalsFor)&&(identical(other.goalsAgainst, goalsAgainst) || other.goalsAgainst == goalsAgainst)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.opponentCrest, opponentCrest) || other.opponentCrest == opponentCrest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,competition,opponent,home,kickoffAt,status,goalsFor,goalsAgainst,venue,opponentCrest);
}

@override
String toString() {
    return 'FootballMatch(id: $id, competition: $competition, opponent: $opponent, home: $home, kickoffAt: $kickoffAt, status: $status, goalsFor: $goalsFor, goalsAgainst: $goalsAgainst, venue: $venue, opponentCrest: $opponentCrest)';
}


}

/// @nodoc
abstract mixin class _$FootballMatchCopyWith<$Res> implements $FootballMatchCopyWith<$Res> {
  factory _$FootballMatchCopyWith(_FootballMatch value, $Res Function(_FootballMatch) _then) = __$FootballMatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String competition, String opponent, bool home, DateTime kickoffAt, MatchStatus status, int? goalsFor, int? goalsAgainst, String? venue, String? opponentCrest
});




}
/// @nodoc
class __$FootballMatchCopyWithImpl<$Res>
    implements _$FootballMatchCopyWith<$Res> {
  __$FootballMatchCopyWithImpl(this._self, this._then);

  final _FootballMatch _self;
  final $Res Function(_FootballMatch) _then;

/// Create a copy of FootballMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? competition = null,Object? opponent = null,Object? home = null,Object? kickoffAt = null,Object? status = null,Object? goalsFor = freezed,Object? goalsAgainst = freezed,Object? venue = freezed,Object? opponentCrest = freezed,}) {
  return _then(_FootballMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competition: null == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as String,opponent: null == opponent ? _self.opponent : opponent // ignore: cast_nullable_to_non_nullable
as String,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as bool,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,goalsFor: freezed == goalsFor ? _self.goalsFor : goalsFor // ignore: cast_nullable_to_non_nullable
as int?,goalsAgainst: freezed == goalsAgainst ? _self.goalsAgainst : goalsAgainst // ignore: cast_nullable_to_non_nullable
as int?,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,opponentCrest: freezed == opponentCrest ? _self.opponentCrest : opponentCrest // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
