/// Erreur renvoyée par le serveur (ou la démo), avec un message en français
/// prêt à afficher. Les codes reprennent ceux des Cloud Functions (HttpsError).
class BackendException implements Exception {
  const BackendException(this.code, this.message);

  /// unauthenticated, permission-denied, invalid-argument, failed-precondition,
  /// already-exists, not-found, unavailable…
  final String code;
  final String message;

  @override
  String toString() => 'BackendException($code): $message';
}
