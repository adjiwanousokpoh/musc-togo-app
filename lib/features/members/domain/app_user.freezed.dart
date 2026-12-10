// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MembershipRequest {

 DateTime get requestedAt; bool get claimsExistingMember;
/// Create a copy of MembershipRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembershipRequestCopyWith<MembershipRequest> get copyWith => _$MembershipRequestCopyWithImpl<MembershipRequest>(this as MembershipRequest, _$identity);

  /// Serializes this MembershipRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MembershipRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MembershipRequest&&(identical(other.requestedAt, _this.requestedAt) || other.requestedAt == _this.requestedAt)&&(identical(other.claimsExistingMember, _this.claimsExistingMember) || other.claimsExistingMember == _this.claimsExistingMember));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MembershipRequest;
  return Object.hash(runtimeType,_this.requestedAt,_this.claimsExistingMember);
}

@override
String toString() {
  final _this = this as MembershipRequest;
  return 'MembershipRequest(requestedAt: ${_this.requestedAt}, claimsExistingMember: ${_this.claimsExistingMember})';
}


}

/// @nodoc
abstract mixin class $MembershipRequestCopyWith<$Res>  {
  factory $MembershipRequestCopyWith(MembershipRequest value, $Res Function(MembershipRequest) _then) = _$MembershipRequestCopyWithImpl;
@useResult
$Res call({
 DateTime requestedAt, bool claimsExistingMember
});




}
/// @nodoc
class _$MembershipRequestCopyWithImpl<$Res>
    implements $MembershipRequestCopyWith<$Res> {
  _$MembershipRequestCopyWithImpl(this._self, this._then);

  final MembershipRequest _self;
  final $Res Function(MembershipRequest) _then;

/// Create a copy of MembershipRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestedAt = null,Object? claimsExistingMember = null,}) {
  return _then(MembershipRequest(
requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,claimsExistingMember: null == claimsExistingMember ? _self.claimsExistingMember : claimsExistingMember // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MembershipRequest].
extension MembershipRequestPatterns on MembershipRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MembershipRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MembershipRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MembershipRequest value)  $default,){
final _that = this;
switch (_that) {
case _MembershipRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MembershipRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MembershipRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime requestedAt,  bool claimsExistingMember)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MembershipRequest() when $default != null:
return $default(_that.requestedAt,_that.claimsExistingMember);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime requestedAt,  bool claimsExistingMember)  $default,) {final _that = this;
switch (_that) {
case _MembershipRequest():
return $default(_that.requestedAt,_that.claimsExistingMember);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime requestedAt,  bool claimsExistingMember)?  $default,) {final _that = this;
switch (_that) {
case _MembershipRequest() when $default != null:
return $default(_that.requestedAt,_that.claimsExistingMember);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MembershipRequest implements MembershipRequest {
  const _MembershipRequest({required this.requestedAt, required this.claimsExistingMember});
  factory _MembershipRequest.fromJson(Map<String, dynamic> json) => _$MembershipRequestFromJson(json);

@override final  DateTime requestedAt;
@override final  bool claimsExistingMember;

/// Create a copy of MembershipRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembershipRequestCopyWith<_MembershipRequest> get copyWith => __$MembershipRequestCopyWithImpl<_MembershipRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MembershipRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MembershipRequest&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.claimsExistingMember, claimsExistingMember) || other.claimsExistingMember == claimsExistingMember));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,requestedAt,claimsExistingMember);
}

@override
String toString() {
    return 'MembershipRequest(requestedAt: $requestedAt, claimsExistingMember: $claimsExistingMember)';
}


}

/// @nodoc
abstract mixin class _$MembershipRequestCopyWith<$Res> implements $MembershipRequestCopyWith<$Res> {
  factory _$MembershipRequestCopyWith(_MembershipRequest value, $Res Function(_MembershipRequest) _then) = __$MembershipRequestCopyWithImpl;
@override @useResult
$Res call({
 DateTime requestedAt, bool claimsExistingMember
});




}
/// @nodoc
class __$MembershipRequestCopyWithImpl<$Res>
    implements _$MembershipRequestCopyWith<$Res> {
  __$MembershipRequestCopyWithImpl(this._self, this._then);

  final _MembershipRequest _self;
  final $Res Function(_MembershipRequest) _then;

/// Create a copy of MembershipRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestedAt = null,Object? claimsExistingMember = null,}) {
  return _then(_MembershipRequest(
requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,claimsExistingMember: null == claimsExistingMember ? _self.claimsExistingMember : claimsExistingMember // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AppUser {

 String get uid; String get firstName; String get lastName; String get email; String get city; String get country;/// Contact facultatif (la connexion se fait par e-mail).
 String? get phone; String? get photoUrl; Sex? get sex;/// La personne a choisi d'afficher son sexe sur son profil.
 bool get sexVisible; DateTime? get birthDate;/// Anniversaire (jour et mois seulement) visible des membres.
 bool get birthDateVisible; String? get profession; String? get bio; String? get whatsappNumber; bool get professionVisible; bool get whatsappVisible; MembershipStatus get membershipStatus; MembershipRequest? get membershipRequest; String? get refusalReason; String? get memberNumber; DateTime? get memberSince; UserRole? get role; DateTime? get paidUntil;
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUserCopyWith<AppUser> get copyWith => _$AppUserCopyWithImpl<AppUser>(this as AppUser, _$identity);

  /// Serializes this AppUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUser&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.sexVisible, _this.sexVisible) || other.sexVisible == _this.sexVisible)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthDateVisible, _this.birthDateVisible) || other.birthDateVisible == _this.birthDateVisible)&&(identical(other.profession, _this.profession) || other.profession == _this.profession)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.whatsappNumber, _this.whatsappNumber) || other.whatsappNumber == _this.whatsappNumber)&&(identical(other.professionVisible, _this.professionVisible) || other.professionVisible == _this.professionVisible)&&(identical(other.whatsappVisible, _this.whatsappVisible) || other.whatsappVisible == _this.whatsappVisible)&&(identical(other.membershipStatus, _this.membershipStatus) || other.membershipStatus == _this.membershipStatus)&&(identical(other.membershipRequest, _this.membershipRequest) || other.membershipRequest == _this.membershipRequest)&&(identical(other.refusalReason, _this.refusalReason) || other.refusalReason == _this.refusalReason)&&(identical(other.memberNumber, _this.memberNumber) || other.memberNumber == _this.memberNumber)&&(identical(other.memberSince, _this.memberSince) || other.memberSince == _this.memberSince)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.paidUntil, _this.paidUntil) || other.paidUntil == _this.paidUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppUser;
  return Object.hashAll([runtimeType,_this.uid,_this.firstName,_this.lastName,_this.email,_this.city,_this.country,_this.phone,_this.photoUrl,_this.sex,_this.sexVisible,_this.birthDate,_this.birthDateVisible,_this.profession,_this.bio,_this.whatsappNumber,_this.professionVisible,_this.whatsappVisible,_this.membershipStatus,_this.membershipRequest,_this.refusalReason,_this.memberNumber,_this.memberSince,_this.role,_this.paidUntil]);
}

@override
String toString() {
  final _this = this as AppUser;
  return 'AppUser(uid: ${_this.uid}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, city: ${_this.city}, country: ${_this.country}, phone: ${_this.phone}, photoUrl: ${_this.photoUrl}, sex: ${_this.sex}, sexVisible: ${_this.sexVisible}, birthDate: ${_this.birthDate}, birthDateVisible: ${_this.birthDateVisible}, profession: ${_this.profession}, bio: ${_this.bio}, whatsappNumber: ${_this.whatsappNumber}, professionVisible: ${_this.professionVisible}, whatsappVisible: ${_this.whatsappVisible}, membershipStatus: ${_this.membershipStatus}, membershipRequest: ${_this.membershipRequest}, refusalReason: ${_this.refusalReason}, memberNumber: ${_this.memberNumber}, memberSince: ${_this.memberSince}, role: ${_this.role}, paidUntil: ${_this.paidUntil})';
}


}

/// @nodoc
abstract mixin class $AppUserCopyWith<$Res>  {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) _then) = _$AppUserCopyWithImpl;
@useResult
$Res call({
 String uid, String firstName, String lastName, String email, String city, String country, String? phone, String? photoUrl, Sex? sex, bool sexVisible, DateTime? birthDate, bool birthDateVisible, String? profession, String? bio, String? whatsappNumber, bool professionVisible, bool whatsappVisible, MembershipStatus membershipStatus, MembershipRequest? membershipRequest, String? refusalReason, String? memberNumber, DateTime? memberSince, UserRole? role, DateTime? paidUntil
});


$MembershipRequestCopyWith<$Res>? get membershipRequest;

}
/// @nodoc
class _$AppUserCopyWithImpl<$Res>
    implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._self, this._then);

  final AppUser _self;
  final $Res Function(AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? city = null,Object? country = null,Object? phone = freezed,Object? photoUrl = freezed,Object? sex = freezed,Object? sexVisible = null,Object? birthDate = freezed,Object? birthDateVisible = null,Object? profession = freezed,Object? bio = freezed,Object? whatsappNumber = freezed,Object? professionVisible = null,Object? whatsappVisible = null,Object? membershipStatus = null,Object? membershipRequest = freezed,Object? refusalReason = freezed,Object? memberNumber = freezed,Object? memberSince = freezed,Object? role = freezed,Object? paidUntil = freezed,}) {
  return _then(AppUser(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,sexVisible: null == sexVisible ? _self.sexVisible : sexVisible // ignore: cast_nullable_to_non_nullable
as bool,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthDateVisible: null == birthDateVisible ? _self.birthDateVisible : birthDateVisible // ignore: cast_nullable_to_non_nullable
as bool,profession: freezed == profession ? _self.profession : profession // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,whatsappNumber: freezed == whatsappNumber ? _self.whatsappNumber : whatsappNumber // ignore: cast_nullable_to_non_nullable
as String?,professionVisible: null == professionVisible ? _self.professionVisible : professionVisible // ignore: cast_nullable_to_non_nullable
as bool,whatsappVisible: null == whatsappVisible ? _self.whatsappVisible : whatsappVisible // ignore: cast_nullable_to_non_nullable
as bool,membershipStatus: null == membershipStatus ? _self.membershipStatus : membershipStatus // ignore: cast_nullable_to_non_nullable
as MembershipStatus,membershipRequest: freezed == membershipRequest ? _self.membershipRequest : membershipRequest // ignore: cast_nullable_to_non_nullable
as MembershipRequest?,refusalReason: freezed == refusalReason ? _self.refusalReason : refusalReason // ignore: cast_nullable_to_non_nullable
as String?,memberNumber: freezed == memberNumber ? _self.memberNumber : memberNumber // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as DateTime?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole?,paidUntil: freezed == paidUntil ? _self.paidUntil : paidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembershipRequestCopyWith<$Res>? get membershipRequest {
    if (_self.membershipRequest == null) {
    return null;
  }

  return $MembershipRequestCopyWith<$Res>(_self.membershipRequest!, (value) {
    return _then(_self.copyWith(membershipRequest: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppUser].
extension AppUserPatterns on AppUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUser value)  $default,){
final _that = this;
switch (_that) {
case _AppUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUser value)?  $default,){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String firstName,  String lastName,  String email,  String city,  String country,  String? phone,  String? photoUrl,  Sex? sex,  bool sexVisible,  DateTime? birthDate,  bool birthDateVisible,  String? profession,  String? bio,  String? whatsappNumber,  bool professionVisible,  bool whatsappVisible,  MembershipStatus membershipStatus,  MembershipRequest? membershipRequest,  String? refusalReason,  String? memberNumber,  DateTime? memberSince,  UserRole? role,  DateTime? paidUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.firstName,_that.lastName,_that.email,_that.city,_that.country,_that.phone,_that.photoUrl,_that.sex,_that.sexVisible,_that.birthDate,_that.birthDateVisible,_that.profession,_that.bio,_that.whatsappNumber,_that.professionVisible,_that.whatsappVisible,_that.membershipStatus,_that.membershipRequest,_that.refusalReason,_that.memberNumber,_that.memberSince,_that.role,_that.paidUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String firstName,  String lastName,  String email,  String city,  String country,  String? phone,  String? photoUrl,  Sex? sex,  bool sexVisible,  DateTime? birthDate,  bool birthDateVisible,  String? profession,  String? bio,  String? whatsappNumber,  bool professionVisible,  bool whatsappVisible,  MembershipStatus membershipStatus,  MembershipRequest? membershipRequest,  String? refusalReason,  String? memberNumber,  DateTime? memberSince,  UserRole? role,  DateTime? paidUntil)  $default,) {final _that = this;
switch (_that) {
case _AppUser():
return $default(_that.uid,_that.firstName,_that.lastName,_that.email,_that.city,_that.country,_that.phone,_that.photoUrl,_that.sex,_that.sexVisible,_that.birthDate,_that.birthDateVisible,_that.profession,_that.bio,_that.whatsappNumber,_that.professionVisible,_that.whatsappVisible,_that.membershipStatus,_that.membershipRequest,_that.refusalReason,_that.memberNumber,_that.memberSince,_that.role,_that.paidUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String firstName,  String lastName,  String email,  String city,  String country,  String? phone,  String? photoUrl,  Sex? sex,  bool sexVisible,  DateTime? birthDate,  bool birthDateVisible,  String? profession,  String? bio,  String? whatsappNumber,  bool professionVisible,  bool whatsappVisible,  MembershipStatus membershipStatus,  MembershipRequest? membershipRequest,  String? refusalReason,  String? memberNumber,  DateTime? memberSince,  UserRole? role,  DateTime? paidUntil)?  $default,) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.firstName,_that.lastName,_that.email,_that.city,_that.country,_that.phone,_that.photoUrl,_that.sex,_that.sexVisible,_that.birthDate,_that.birthDateVisible,_that.profession,_that.bio,_that.whatsappNumber,_that.professionVisible,_that.whatsappVisible,_that.membershipStatus,_that.membershipRequest,_that.refusalReason,_that.memberNumber,_that.memberSince,_that.role,_that.paidUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUser extends AppUser {
  const _AppUser({required this.uid, required this.firstName, required this.lastName, required this.email, required this.city, this.country = 'Togo', this.phone, this.photoUrl, this.sex, this.sexVisible = false, this.birthDate, this.birthDateVisible = false, this.profession, this.bio, this.whatsappNumber, this.professionVisible = true, this.whatsappVisible = false, this.membershipStatus = MembershipStatus.none, this.membershipRequest, this.refusalReason, this.memberNumber, this.memberSince, this.role, this.paidUntil}): super._();
  factory _AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

@override final  String uid;
@override final  String firstName;
@override final  String lastName;
@override final  String email;
@override final  String city;
@override@JsonKey() final  String country;
/// Contact facultatif (la connexion se fait par e-mail).
@override final  String? phone;
@override final  String? photoUrl;
@override final  Sex? sex;
/// La personne a choisi d'afficher son sexe sur son profil.
@override@JsonKey() final  bool sexVisible;
@override final  DateTime? birthDate;
/// Anniversaire (jour et mois seulement) visible des membres.
@override@JsonKey() final  bool birthDateVisible;
@override final  String? profession;
@override final  String? bio;
@override final  String? whatsappNumber;
@override@JsonKey() final  bool professionVisible;
@override@JsonKey() final  bool whatsappVisible;
@override@JsonKey() final  MembershipStatus membershipStatus;
@override final  MembershipRequest? membershipRequest;
@override final  String? refusalReason;
@override final  String? memberNumber;
@override final  DateTime? memberSince;
@override final  UserRole? role;
@override final  DateTime? paidUntil;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUserCopyWith<_AppUser> get copyWith => __$AppUserCopyWithImpl<_AppUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUser&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.sexVisible, sexVisible) || other.sexVisible == sexVisible)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthDateVisible, birthDateVisible) || other.birthDateVisible == birthDateVisible)&&(identical(other.profession, profession) || other.profession == profession)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.whatsappNumber, whatsappNumber) || other.whatsappNumber == whatsappNumber)&&(identical(other.professionVisible, professionVisible) || other.professionVisible == professionVisible)&&(identical(other.whatsappVisible, whatsappVisible) || other.whatsappVisible == whatsappVisible)&&(identical(other.membershipStatus, membershipStatus) || other.membershipStatus == membershipStatus)&&(identical(other.membershipRequest, membershipRequest) || other.membershipRequest == membershipRequest)&&(identical(other.refusalReason, refusalReason) || other.refusalReason == refusalReason)&&(identical(other.memberNumber, memberNumber) || other.memberNumber == memberNumber)&&(identical(other.memberSince, memberSince) || other.memberSince == memberSince)&&(identical(other.role, role) || other.role == role)&&(identical(other.paidUntil, paidUntil) || other.paidUntil == paidUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,uid,firstName,lastName,email,city,country,phone,photoUrl,sex,sexVisible,birthDate,birthDateVisible,profession,bio,whatsappNumber,professionVisible,whatsappVisible,membershipStatus,membershipRequest,refusalReason,memberNumber,memberSince,role,paidUntil]);
}

@override
String toString() {
    return 'AppUser(uid: $uid, firstName: $firstName, lastName: $lastName, email: $email, city: $city, country: $country, phone: $phone, photoUrl: $photoUrl, sex: $sex, sexVisible: $sexVisible, birthDate: $birthDate, birthDateVisible: $birthDateVisible, profession: $profession, bio: $bio, whatsappNumber: $whatsappNumber, professionVisible: $professionVisible, whatsappVisible: $whatsappVisible, membershipStatus: $membershipStatus, membershipRequest: $membershipRequest, refusalReason: $refusalReason, memberNumber: $memberNumber, memberSince: $memberSince, role: $role, paidUntil: $paidUntil)';
}


}

/// @nodoc
abstract mixin class _$AppUserCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$AppUserCopyWith(_AppUser value, $Res Function(_AppUser) _then) = __$AppUserCopyWithImpl;
@override @useResult
$Res call({
 String uid, String firstName, String lastName, String email, String city, String country, String? phone, String? photoUrl, Sex? sex, bool sexVisible, DateTime? birthDate, bool birthDateVisible, String? profession, String? bio, String? whatsappNumber, bool professionVisible, bool whatsappVisible, MembershipStatus membershipStatus, MembershipRequest? membershipRequest, String? refusalReason, String? memberNumber, DateTime? memberSince, UserRole? role, DateTime? paidUntil
});


@override $MembershipRequestCopyWith<$Res>? get membershipRequest;

}
/// @nodoc
class __$AppUserCopyWithImpl<$Res>
    implements _$AppUserCopyWith<$Res> {
  __$AppUserCopyWithImpl(this._self, this._then);

  final _AppUser _self;
  final $Res Function(_AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? firstName = null,Object? lastName = null,Object? email = null,Object? city = null,Object? country = null,Object? phone = freezed,Object? photoUrl = freezed,Object? sex = freezed,Object? sexVisible = null,Object? birthDate = freezed,Object? birthDateVisible = null,Object? profession = freezed,Object? bio = freezed,Object? whatsappNumber = freezed,Object? professionVisible = null,Object? whatsappVisible = null,Object? membershipStatus = null,Object? membershipRequest = freezed,Object? refusalReason = freezed,Object? memberNumber = freezed,Object? memberSince = freezed,Object? role = freezed,Object? paidUntil = freezed,}) {
  return _then(_AppUser(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,sexVisible: null == sexVisible ? _self.sexVisible : sexVisible // ignore: cast_nullable_to_non_nullable
as bool,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,birthDateVisible: null == birthDateVisible ? _self.birthDateVisible : birthDateVisible // ignore: cast_nullable_to_non_nullable
as bool,profession: freezed == profession ? _self.profession : profession // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,whatsappNumber: freezed == whatsappNumber ? _self.whatsappNumber : whatsappNumber // ignore: cast_nullable_to_non_nullable
as String?,professionVisible: null == professionVisible ? _self.professionVisible : professionVisible // ignore: cast_nullable_to_non_nullable
as bool,whatsappVisible: null == whatsappVisible ? _self.whatsappVisible : whatsappVisible // ignore: cast_nullable_to_non_nullable
as bool,membershipStatus: null == membershipStatus ? _self.membershipStatus : membershipStatus // ignore: cast_nullable_to_non_nullable
as MembershipStatus,membershipRequest: freezed == membershipRequest ? _self.membershipRequest : membershipRequest // ignore: cast_nullable_to_non_nullable
as MembershipRequest?,refusalReason: freezed == refusalReason ? _self.refusalReason : refusalReason // ignore: cast_nullable_to_non_nullable
as String?,memberNumber: freezed == memberNumber ? _self.memberNumber : memberNumber // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as DateTime?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole?,paidUntil: freezed == paidUntil ? _self.paidUntil : paidUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembershipRequestCopyWith<$Res>? get membershipRequest {
    if (_self.membershipRequest == null) {
    return null;
  }

  return $MembershipRequestCopyWith<$Res>(_self.membershipRequest!, (value) {
    return _then(_self.copyWith(membershipRequest: value));
  });
}
}

// dart format on
