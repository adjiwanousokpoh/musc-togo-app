/// Adresses e-mail, identifiant de connexion (décision du 9 déc.).
abstract final class Emails {
  static final _pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Adresse en minuscules, sans espaces autour ; `null` si elle est invalide.
  static String? normalize(String input) {
    final email = input.trim().toLowerCase();
    return _pattern.hasMatch(email) ? email : null;
  }
}
