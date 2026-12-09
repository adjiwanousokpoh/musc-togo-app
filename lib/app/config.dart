import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Environnement de l'app (guide technique : flavors dev / prod).
enum AppEnvironment { dev, prod }

/// D'où viennent les données.
enum Backend {
  /// Données de démonstration en mémoire, sans réseau. Sert tant que le
  /// projet Firebase n'existe pas (T05), et pour les tests.
  fake,

  /// Émulateurs Firebase sur le PC (projet demo-musctogo).
  firebaseEmulators,

  /// Vrai projet Firebase (musc-togo-dev ou musc-togo-prod, à créer en T05).
  firebase,
}

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.backend,
    required this.memberCardPublicKeyBase64,
  });

  final AppEnvironment environment;
  final Backend backend;

  /// Clé publique Ed25519 (32 octets en base64) qui vérifie les cartes de
  /// membre hors connexion. Doit correspondre à la clé privée des Functions.
  final String memberCardPublicKeyBase64;

  bool get isDev => environment == AppEnvironment.dev;

  /// Version dev : données de démonstration. La clé est celle des émulateurs
  /// (functions/.secret.local, créée par `npm --prefix functions run dev-keys`).
  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    backend: Backend.fake,
    memberCardPublicKeyBase64: 'K9yu9oLFvsJgkSwurCxzwWyja3JYuWn6bMrXvQgoJNQ=',
  );

  /// Version prod : le projet Firebase et sa clé n'existent pas encore (T05).
  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    backend: Backend.firebase,
    memberCardPublicKeyBase64: '',
  );
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider doit être remplacé au démarrage (bootstrap).'),
);
