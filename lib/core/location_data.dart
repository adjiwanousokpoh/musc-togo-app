/// Données de localisation : pays d'Afrique et villes principales.
///
/// Le Togo est en premier (pays par défaut). Les villes du Togo sont
/// préremplies ; pour les autres pays, le champ ville reste libre.
abstract final class LocationData {
  /// Pays d'Afrique, le Togo en tête, puis par ordre alphabétique.
  static const countries = [
    Country('TG', 'Togo', '🇹🇬'),
    Country('BJ', 'Bénin', '🇧🇯'),
    Country('BF', 'Burkina Faso', '🇧🇫'),
    Country('CM', 'Cameroun', '🇨🇲'),
    Country('CI', "Côte d'Ivoire", '🇨🇮'),
    Country('GA', 'Gabon', '🇬🇦'),
    Country('GH', 'Ghana', '🇬🇭'),
    Country('GN', 'Guinée', '🇬🇳'),
    Country('ML', 'Mali', '🇲🇱'),
    Country('MR', 'Mauritanie', '🇲🇷'),
    Country('NE', 'Niger', '🇳🇪'),
    Country('NG', 'Nigeria', '🇳🇬'),
    Country('SN', 'Sénégal', '🇸🇳'),
    Country('TD', 'Tchad', '🇹🇩'),
    Country('CD', 'RD Congo', '🇨🇩'),
    Country('CG', 'Congo', '🇨🇬'),
    Country('DZ', 'Algérie', '🇩🇿'),
    Country('MA', 'Maroc', '🇲🇦'),
    Country('TN', 'Tunisie', '🇹🇳'),
    Country('EG', 'Égypte', '🇪🇬'),
    Country('ZA', 'Afrique du Sud', '🇿🇦'),
    Country('KE', 'Kenya', '🇰🇪'),
    Country('ET', 'Éthiopie', '🇪🇹'),
    Country('TZ', 'Tanzanie', '🇹🇿'),
    Country('MG', 'Madagascar', '🇲🇬'),
    // Hors Afrique (diaspora).
    Country('FR', 'France', '🇫🇷'),
    Country('US', 'États-Unis', '🇺🇸'),
    Country('GB', 'Royaume-Uni', '🇬🇧'),
    Country('DE', 'Allemagne', '🇩🇪'),
    Country('CA', 'Canada', '🇨🇦'),
    Country('BE', 'Belgique', '🇧🇪'),
    Country('IT', 'Italie', '🇮🇹'),
    Country('ES', 'Espagne', '🇪🇸'),
    Country('CN', 'Chine', '🇨🇳'),
  ];

  /// Villes principales du Togo (sections du club).
  static const togoCities = [
    'Lomé',
    'Kara',
    'Sokodé',
    'Kpalimé',
    'Atakpamé',
    'Dapaong',
    'Tsévié',
    'Notsé',
    'Aného',
    'Mango',
    'Bassar',
    'Tabligbo',
    'Vogan',
    'Badou',
    'Niamtougou',
  ];

  static Country? findByCode(String? code) {
    if (code == null) return null;
    for (final c in countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  static List<Country> search(String query) {
    if (query.isEmpty) return countries;
    final q = _normalize(query);
    return countries.where((c) => _normalize(c.name).contains(q)).toList();
  }

  static String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ç]'), 'c');
}

class Country {
  const Country(this.code, this.name, this.flag);

  final String code;
  final String name;
  final String flag;

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
