// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MembershipRequest _$MembershipRequestFromJson(Map<String, dynamic> json) =>
    _MembershipRequest(
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      claimsExistingMember: json['claimsExistingMember'] as bool,
    );

Map<String, dynamic> _$MembershipRequestToJson(_MembershipRequest instance) =>
    <String, dynamic>{
      'requestedAt': instance.requestedAt.toIso8601String(),
      'claimsExistingMember': instance.claimsExistingMember,
    };

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  uid: json['uid'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  email: json['email'] as String,
  city: json['city'] as String,
  country: json['country'] as String? ?? 'Togo',
  phone: json['phone'] as String?,
  photoUrl: json['photoUrl'] as String?,
  sex: $enumDecodeNullable(_$SexEnumMap, json['sex']),
  sexVisible: json['sexVisible'] as bool? ?? false,
  birthDate: json['birthDate'] == null
      ? null
      : DateTime.parse(json['birthDate'] as String),
  birthDateVisible: json['birthDateVisible'] as bool? ?? false,
  profession: json['profession'] as String?,
  bio: json['bio'] as String?,
  whatsappNumber: json['whatsappNumber'] as String?,
  professionVisible: json['professionVisible'] as bool? ?? true,
  whatsappVisible: json['whatsappVisible'] as bool? ?? false,
  membershipStatus:
      $enumDecodeNullable(
        _$MembershipStatusEnumMap,
        json['membershipStatus'],
      ) ??
      MembershipStatus.none,
  membershipRequest: json['membershipRequest'] == null
      ? null
      : MembershipRequest.fromJson(
          json['membershipRequest'] as Map<String, dynamic>,
        ),
  refusalReason: json['refusalReason'] as String?,
  memberNumber: json['memberNumber'] as String?,
  memberSince: json['memberSince'] == null
      ? null
      : DateTime.parse(json['memberSince'] as String),
  role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']),
  paidUntil: json['paidUntil'] == null
      ? null
      : DateTime.parse(json['paidUntil'] as String),
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'uid': instance.uid,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'email': instance.email,
  'city': instance.city,
  'country': instance.country,
  'phone': instance.phone,
  'photoUrl': instance.photoUrl,
  'sex': _$SexEnumMap[instance.sex],
  'sexVisible': instance.sexVisible,
  'birthDate': instance.birthDate?.toIso8601String(),
  'birthDateVisible': instance.birthDateVisible,
  'profession': instance.profession,
  'bio': instance.bio,
  'whatsappNumber': instance.whatsappNumber,
  'professionVisible': instance.professionVisible,
  'whatsappVisible': instance.whatsappVisible,
  'membershipStatus': _$MembershipStatusEnumMap[instance.membershipStatus]!,
  'membershipRequest': instance.membershipRequest,
  'refusalReason': instance.refusalReason,
  'memberNumber': instance.memberNumber,
  'memberSince': instance.memberSince?.toIso8601String(),
  'role': _$UserRoleEnumMap[instance.role],
  'paidUntil': instance.paidUntil?.toIso8601String(),
};

const _$SexEnumMap = {Sex.male: 'male', Sex.female: 'female'};

const _$MembershipStatusEnumMap = {
  MembershipStatus.none: 'none',
  MembershipStatus.pending: 'pending',
  MembershipStatus.member: 'member',
  MembershipStatus.refused: 'refused',
};

const _$UserRoleEnumMap = {
  UserRole.treasurer: 'treasurer',
  UserRole.board: 'board',
  UserRole.president: 'president',
  UserRole.superadmin: 'superadmin',
};
