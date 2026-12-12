// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'football_match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FootballMatch _$FootballMatchFromJson(Map<String, dynamic> json) =>
    _FootballMatch(
      id: json['id'] as String,
      competition: json['competition'] as String,
      opponent: json['opponent'] as String,
      home: json['home'] as bool,
      kickoffAt: DateTime.parse(json['kickoffAt'] as String),
      status:
          $enumDecodeNullable(_$MatchStatusEnumMap, json['status']) ??
          MatchStatus.scheduled,
      goalsFor: (json['goalsFor'] as num?)?.toInt(),
      goalsAgainst: (json['goalsAgainst'] as num?)?.toInt(),
      venue: json['venue'] as String?,
      opponentCrest: json['opponentCrest'] as String?,
    );

Map<String, dynamic> _$FootballMatchToJson(_FootballMatch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'competition': instance.competition,
      'opponent': instance.opponent,
      'home': instance.home,
      'kickoffAt': instance.kickoffAt.toIso8601String(),
      'status': _$MatchStatusEnumMap[instance.status]!,
      'goalsFor': instance.goalsFor,
      'goalsAgainst': instance.goalsAgainst,
      'venue': instance.venue,
      'opponentCrest': instance.opponentCrest,
    };

const _$MatchStatusEnumMap = {
  MatchStatus.scheduled: 'scheduled',
  MatchStatus.live: 'live',
  MatchStatus.finished: 'finished',
  MatchStatus.postponed: 'postponed',
};
