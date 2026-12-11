// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'club_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClubEvent _$ClubEventFromJson(Map<String, dynamic> json) => _ClubEvent(
  id: json['id'] as String,
  title: json['title'] as String,
  type: $enumDecode(_$EventTypeEnumMap, json['type']),
  audience: $enumDecode(_$AudienceEnumMap, json['audience']),
  startsAt: DateTime.parse(json['startsAt'] as String),
  location: json['location'] as String,
  capacity: (json['capacity'] as num?)?.toInt() ?? 0,
  priceXof: (json['priceXof'] as num?)?.toInt() ?? 0,
  description: json['description'] as String?,
  imageUrl: json['imageUrl'] as String?,
  matchId: json['matchId'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  cancelledAt: json['cancelledAt'] == null
      ? null
      : DateTime.parse(json['cancelledAt'] as String),
  cancelReason: json['cancelReason'] as String?,
);

Map<String, dynamic> _$ClubEventToJson(_ClubEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'type': _$EventTypeEnumMap[instance.type]!,
      'audience': _$AudienceEnumMap[instance.audience]!,
      'startsAt': instance.startsAt.toIso8601String(),
      'location': instance.location,
      'capacity': instance.capacity,
      'priceXof': instance.priceXof,
      'description': instance.description,
      'imageUrl': instance.imageUrl,
      'matchId': instance.matchId,
      'createdAt': instance.createdAt?.toIso8601String(),
      'cancelledAt': instance.cancelledAt?.toIso8601String(),
      'cancelReason': instance.cancelReason,
    };

const _$EventTypeEnumMap = {
  EventType.screening: 'screening',
  EventType.outing: 'outing',
  EventType.meeting: 'meeting',
  EventType.generalAssembly: 'generalAssembly',
  EventType.social: 'social',
};

const _$AudienceEnumMap = {
  Audience.public: 'public',
  Audience.members: 'members',
};
