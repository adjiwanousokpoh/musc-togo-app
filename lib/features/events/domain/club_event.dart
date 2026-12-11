import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/audience.dart';

part 'club_event.freezed.dart';
part 'club_event.g.dart';

enum EventType { screening, outing, meeting, generalAssembly, social }

extension EventTypeDatabaseValue on EventType {
  String get toDatabaseValue => switch (this) {
        EventType.generalAssembly => 'general_assembly',
        _ => name,
      };
}

/// Événement du fan club (parcours §8, collection `events`).
@freezed
abstract class ClubEvent with _$ClubEvent {
  const factory ClubEvent({
    required String id,
    required String title,
    required EventType type,
    required Audience audience,
    required DateTime startsAt,
    required String location,
    /// Nombre de places ; 0 = sans limite.
    @Default(0) int capacity,
    /// Prix en FCFA ; 0 = gratuit.
    @Default(0) int priceXof,
    String? description,
    String? imageUrl,
    String? matchId,
    DateTime? createdAt,
    /// Renseigné quand la présidence ou le super admin annule l'événement.
    DateTime? cancelledAt,
    String? cancelReason,
  }) = _ClubEvent;

  const ClubEvent._();

  factory ClubEvent.fromJson(Map<String, dynamic> json) => _$ClubEventFromJson(json);

  bool get isFree => priceXof == 0;

  bool get isCancelled => cancelledAt != null;
}
