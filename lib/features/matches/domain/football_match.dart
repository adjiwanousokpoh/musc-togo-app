import 'package:freezed_annotation/freezed_annotation.dart';

part 'football_match.freezed.dart';
part 'football_match.g.dart';

enum MatchStatus { scheduled, live, finished, postponed }

/// Match de Manchester United (parcours §7, collection `matches`, alimentée par le serveur).
@freezed
abstract class FootballMatch with _$FootballMatch {
  const factory FootballMatch({
    required String id,
    required String competition,
    required String opponent,
    required bool home,
    required DateTime kickoffAt,
    @Default(MatchStatus.scheduled) MatchStatus status,
    int? goalsFor,
    int? goalsAgainst,
    String? venue,
    String? opponentCrest,
  }) = _FootballMatch;

  factory FootballMatch.fromJson(Map<String, dynamic> json) => _$FootballMatchFromJson(json);
}
