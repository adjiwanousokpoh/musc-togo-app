import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/storage/preferences.dart';
import 'app.dart';
import 'config.dart';

/// Démarrage commun aux versions dev et prod.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (config.backend == Backend.supabase) {
    await Supabase.initialize(url: SupabaseProject.url, publishableKey: SupabaseProject.publishableKey);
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
