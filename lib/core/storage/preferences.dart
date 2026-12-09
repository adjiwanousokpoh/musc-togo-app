import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences locales du téléphone, chargées une fois au démarrage dans
/// `main()` puis injectées en remplaçant ce provider.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider doit être remplacé dans main() (overrideWithValue).',
  ),
);
