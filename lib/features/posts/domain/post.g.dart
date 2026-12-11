// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Post _$PostFromJson(Map<String, dynamic> json) => _Post(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  audience: $enumDecode(_$AudienceEnumMap, json['audience']),
  pinned: json['pinned'] as bool? ?? false,
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  authorUid: json['authorUid'] as String,
  imageUrl: json['imageUrl'] as String?,
  eventId: json['eventId'] as String?,
  type:
      $enumDecodeNullable(_$AnnouncementTypeEnumMap, json['type']) ??
      AnnouncementType.message,
  notifier: json['notifier'] as bool? ?? false,
  editedAt: json['editedAt'] == null
      ? null
      : DateTime.parse(json['editedAt'] as String),
);

Map<String, dynamic> _$PostToJson(_Post instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'audience': _$AudienceEnumMap[instance.audience]!,
  'pinned': instance.pinned,
  'publishedAt': instance.publishedAt.toIso8601String(),
  'authorUid': instance.authorUid,
  'imageUrl': instance.imageUrl,
  'eventId': instance.eventId,
  'type': _$AnnouncementTypeEnumMap[instance.type]!,
  'notifier': instance.notifier,
  'editedAt': instance.editedAt?.toIso8601String(),
};

const _$AudienceEnumMap = {
  Audience.public: 'public',
  Audience.members: 'members',
};

const _$AnnouncementTypeEnumMap = {
  AnnouncementType.message: 'message',
  AnnouncementType.evenement: 'evenement',
};
