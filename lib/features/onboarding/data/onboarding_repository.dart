import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Retient si les slides de présentation ont déjà été vues sur ce téléphone.
/// Parcours §1.4 : elles ne s'affichent qu'au premier lancement (ou après
/// réinstallation, puisque les préférences sont alors effacées).
class OnboardingRepository {
  OnboardingRepository(this._prefs);

  static const _seenKey = 'onboarding_seen';

  final SharedPreferences _prefs;

  bool get hasSeenOnboarding => _prefs.getBool(_seenKey) ?? false;

  Future<void> markSeen() => _prefs.setBool(_seenKey, true);
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(sharedPreferencesProvider)),
);
