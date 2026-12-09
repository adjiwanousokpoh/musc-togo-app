/// Carte de membre signée (Function `issueMemberCard`).
abstract interface class MemberCardRepository {
  /// Demande au serveur une carte à jour ; renvoie le jeton signé.
  Future<String> fetchCardToken();
}
