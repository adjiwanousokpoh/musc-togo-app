/// Numéros de téléphone (cahier M1-01 : numéro togolais +228 ou étranger).
///
/// Sortie au format international E.164 (+22890112233), le seul accepté par
/// Firebase Auth et par le serveur.
abstract final class PhoneNumbers {
  static const togoPrefix = '+228';

  /// Normalise une saisie : accepte « 90 11 22 33 », « 0022890112233 »,
  /// « +228 90-11-22-33 » ou un numéro étranger en +XXX. Renvoie `null` si la
  /// saisie n'est pas un numéro valide.
  static String? normalize(String input) {
    var digits = input.replaceAll(RegExp(r'[\s\-.()]'), '');
    if (digits.startsWith('00')) digits = '+${digits.substring(2)}';
    if (!digits.startsWith('+')) {
      // Numéro togolais local : 8 chiffres.
      return RegExp(r'^\d{8}$').hasMatch(digits) ? '$togoPrefix$digits' : null;
    }
    if (digits.startsWith(togoPrefix)) {
      return RegExp(r'^\+228\d{8}$').hasMatch(digits) ? digits : null;
    }
    return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(digits) ? digits : null;
  }

  /// Affichage lisible : +228 90 11 22 33.
  static String format(String e164) {
    final match = RegExp(r'^\+228(\d{2})(\d{2})(\d{2})(\d{2})$').firstMatch(e164);
    if (match == null) return e164;
    return '+228 ${match[1]} ${match[2]} ${match[3]} ${match[4]}';
  }
}
