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

  Stream<bool> watchIsRegistered(String eventId);

  /// Nombre et aperçus des membres inscrits (visible aux membres de l'événement).
  Stream<EventAttendeeSummary> watchAttendeeSummary(String eventId);

  /// Liste des participants — bureau uniquement.
  Stream<List<AppUser>> watchAttendees(String eventId);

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
