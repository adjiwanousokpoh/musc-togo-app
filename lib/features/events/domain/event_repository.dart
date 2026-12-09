import '../../members/domain/profile.dart';
import 'club_event.dart';

abstract interface class EventRepository {
  /// Événements à venir visibles par ce profil, les plus proches d'abord.
  Stream<List<ClubEvent>> watchUpcoming(Profile profile);

  Stream<bool> watchIsRegistered(String eventId);

  /// « Je participe » (gratuit) ; les événements payants passent par le paiement.
  Future<void> register(String eventId);

  /// « Annuler ma participation ».
  Future<void> unregister(String eventId);
}
