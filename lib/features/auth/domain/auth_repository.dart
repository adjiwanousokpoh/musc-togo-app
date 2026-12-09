/// Connexion par numéro de téléphone et code SMS (cahier M1-01, tâche T10).
abstract interface class AuthRepository {
  /// Personne connectée sur ce téléphone, ou `null`.
  String? get currentUid;

  Stream<String?> uidChanges();

  /// Envoie le code SMS ; renvoie l'identifiant de la vérification.
  /// [phoneE164] : numéro normalisé par PhoneNumbers.normalize.
  Future<String> sendCode(String phoneE164);

  /// Vérifie le code reçu et connecte la personne. Lève BackendException
  /// (invalid-code, code-expired, too-many-attempts).
  Future<void> confirmCode({required String verificationId, required String code});

  Future<void> signOut();
}
