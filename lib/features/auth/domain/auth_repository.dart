/// Connexion par adresse e-mail et code à 6 chiffres reçu par mail
/// (décision du 9 déc. : remplace le code SMS, payant).
abstract interface class AuthRepository {
  /// Personne connectée sur ce téléphone, ou `null`.
  String? get currentUid;

  /// Adresse e-mail du compte connecté (pour créer son profil).
  String? get currentEmail;

  Stream<String?> uidChanges();

  /// Envoie le code par e-mail ; renvoie l'identifiant de la vérification.
  /// [email] : adresse normalisée par Emails.normalize.
  Future<String> sendCode(String email);

  /// Vérifie le code reçu et connecte la personne. Lève BackendException
  /// (invalid-code, code-expired, too-many-attempts).
  Future<void> confirmCode({required String verificationId, required String code});

  Future<void> signOut();
}
