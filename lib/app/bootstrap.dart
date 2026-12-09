import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/preferences.dart';
import 'app.dart';
import 'config.dart';

/// Démarrage commun aux versions dev et prod.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (config.backend != Backend.fake) {
    // Branchement de Firebase (firebase_core, firebase_auth…) à la tâche T05,
    // une fois le projet créé avec `flutterfire configure`.
    throw UnsupportedError(
      'Le back-end ${config.backend.name} n’est pas encore branché (tâche T05). '
      'Lancer la version dev : flutter run --flavor dev -t lib/main_dev.dart',
    );
  }
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MuscTogoApp(),
    ),
  );
}
