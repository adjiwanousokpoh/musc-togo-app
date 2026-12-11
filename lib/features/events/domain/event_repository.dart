import 'dart:typed_data';

import '../../../core/audience.dart';
import '../../members/domain/app_user.dart';
import '../../members/domain/profile.dart';
import 'club_event.dart';

abstract interface class EventRepository {
  /// Evenements a venir visibles par ce profil, les plus proches d'abord.
  Stream<List<ClubEvent>> watchUpcoming(Profile profile);

  /// Evenements auxquels cette personne est inscrite, avec le statut de presence.
  Stream<List<MyEventEntry>> watchMyEvents(String userId);

  /// Tous les evenements (passes + a venir) — bureau uniquement.
  Stream<List<ClubEvent>> watchAll();

  /// Evenements passes visibles par ce profil, les plus recents d'abord.
  Stream<List<ClubEvent>> watchPast(Profile profile);

  /// Un evenement en direct (annulation, modification) ; null s'il a disparu.
  Stream<ClubEvent?> watchEvent(String id);

  /// Nombre d'inscrits par evenement et statut de la personne connectee.
  Stream<AttendanceOverview> watchAttendanceOverview();

  Stream<bool> watchIsRegistered(String eventId);

  /// Nombre et aperçus des membres inscrits (visible aux membres de l'événement).
  Stream<EventAttendeeSummary> watchAttendeeSummary(String eventId);

  /// Liste des participants — bureau uniquement.
  Stream<List<AppUser>> watchAttendees(String eventId);

  /// Liste des participants avec leur statut de présence — bureau uniquement.
  Stream<List<AttendeeWithStatus>> watchAttendeesWithStatus(String eventId);

  /// Pointage du jour J : present ou simple inscrit — bureau uniquement.
  Future<void> setPresence(String eventId, String userId, {required bool present});

  /// Annuler avec motif ; les inscrits sont prevenus — presidence et super admin.
  Future<void> cancelEvent(String eventId, String reason);

  /// Notifie les inscrits ; renvoie le nombre de personnes relancees — bureau.
  Future<int> remindAttendees(String eventId);

  /// "Je participe" (gratuit) ; les evenements payants passent par le paiement.
  Future<void> register(String eventId);

  /// "Annuler ma participation".
  Future<void> unregister(String eventId);

  /// Creer un evenement (bureau).
  /// Upload une image de couverture et retourne son URL publique.
  Future<String> uploadEventImage(String eventId, Uint8List bytes);

  Future<ClubEvent> createEvent(ClubEventInput input);

  /// Modifier un evenement (bureau).
  Future<void> updateEvent(String id, ClubEventInput input);

  /// Supprimer un evenement (bureau).
  Future<void> deleteEvent(String id);
}

enum EventAttendanceStatus { registered, waiting, present, absent }

EventAttendanceStatus attendanceStatusFrom(Object? value) => switch (value) {
  'present' => EventAttendanceStatus.present,
  'absent' => EventAttendanceStatus.absent,
  'waiting' => EventAttendanceStatus.waiting,
  _ => EventAttendanceStatus.registered,
};

class AttendeeWithStatus {
  const AttendeeWithStatus({required this.user, required this.status});
  final AppUser user;
  final EventAttendanceStatus status;
}

class AttendanceOverview {
  const AttendanceOverview({required this.counts, required this.mine});

  const AttendanceOverview.empty() : counts = const {}, mine = const {};

  /// Inscrits (inscrits + presents) par evenement.
  final Map<String, int> counts;

  /// Statut de la personne connectee, par evenement ou elle est inscrite.
  final Map<String, EventAttendanceStatus> mine;

  int countFor(String eventId) => counts[eventId] ?? 0;

  bool isGoing(String eventId) {
    final status = mine[eventId];
    return status == EventAttendanceStatus.registered ||
        status == EventAttendanceStatus.present;
  }

  bool wasPresent(String eventId) =>
      mine[eventId] == EventAttendanceStatus.present;
}

class EventAttendeePreview {
  const EventAttendeePreview({
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.photoUrl,
  });

  final String userId;
  final String firstName;
  final String lastName;
  final String? photoUrl;

  String get initials => [firstName, lastName]
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

class EventAttendeeSummary {
  const EventAttendeeSummary({required this.count, required this.previews});

  const EventAttendeeSummary.empty() : count = 0, previews = const [];

  final int count;
  final List<EventAttendeePreview> previews;
}

class MyEventEntry {
  const MyEventEntry({required this.event, required this.status});

  final ClubEvent event;
  final EventAttendanceStatus status;
}

class ClubEventInput {
  const ClubEventInput({
    required this.title,
    required this.type,
    required this.audience,
    required this.startsAt,
    required this.location,
    this.description,
    this.imageUrl,
    this.capacity = 0,
    this.priceXof = 0,
  });

  final String title;
  final EventType type;
  final Audience audience;
  final DateTime startsAt;
  final String location;
  final String? description;
  final String? imageUrl;
  final int capacity;
  final int priceXof;

  Map<String, dynamic> toRow() => {
    'title': title,
    'type': type.toDatabaseValue,
    'audience': audience.name,
    'starts_at': startsAt.toIso8601String(),
    'location': location,
    'description': description ?? '',
    'capacity': capacity,
    'price_xof': priceXof,
    if (imageUrl != null) 'image_url': imageUrl,
  };
}
