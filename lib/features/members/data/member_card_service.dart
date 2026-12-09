import '../../../core/storage/offline_cache.dart';
import '../domain/member_card.dart';
import '../domain/member_card_repository.dart';

/// Carte de membre utilisable hors connexion (parcours §5.2).
///
/// Demande une carte à jour au serveur quand c'est possible et la garde ; sans
/// réseau, renvoie la dernière carte gardée. Chaque carte est vérifiée avec la
/// clé publique avant d'être affichée ou gardée.
class MemberCardService {
  MemberCardService(this._repository, this._cache, this._verifier);

  final MemberCardRepository _repository;
  final OfflineCache _cache;
  final MemberCardVerifier _verifier;

  /// Carte à afficher, ou `null` si aucune n'est disponible.
  Future<MemberCard?> loadCard({required DateTime now}) async {
    try {
      final token = await _repository.fetchCardToken();
      final check = await _verifier.verify(token, now: now);
      if (check.isValid) {
        await _cache.saveMemberCardToken(token);
        return check.card;
      }
    } on Object {
      // Pas de réseau, ou serveur indisponible : on passe à la carte gardée.
    }
    final cached = _cache.memberCardToken;
    if (cached == null) return null;
    final check = await _verifier.verify(cached, now: now);
    return check.card;
  }
}
