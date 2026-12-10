import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Environnement de l'app (guide technique : flavors dev / prod).
enum AppEnvironment { dev, prod }

/// D'où viennent les données (décision du 10 déc. : serveur Supabase,
/// Firebase seulement pour le SMS et les notifications).
enum Backend {
  /// Données de démonstration en mémoire, sans réseau (tests, démo).
  fake,

  /// Projet Supabase en ligne (musc-togo).
  supabase,
}

/// Projet Supabase « musc-togo » (région us-west-2, Oregon). L'URL et la clé
/// publishable sont publiques par conception : la sécurité vient des règles
/// RLS de la base. Ne jamais mettre ici la clé secret / service_role.
abstract final class SupabaseProject {
  /// Clé publique des cartes de membre ; la clé privée est dans les secrets
  /// Supabase (MEMBER_CARD_PRIVATE_KEY), utilisée par issue-member-card.
  static const memberCardPublicKey = 'PbL6R71/AWYHcBYHyMo/TJk/wYLh6kxAmpV12fUVdaQ=';

  static const url = 'https://pavsxcycqctosbsujxxy.supabase.co';
  static const publishableKey = 'sb_publishable_ihXRxgmbCC4ciT3Jvrv8iA_CDRjseGL';
}

class AppConfig {
  const AppConfig({required this.environment, required this.backend, required this.memberCardPublicKeyBase64});

  final AppEnvironment environment;
  final Backend backend;

  /// Clé publique Ed25519 (32 octets en base64) qui vérifie les cartes de
  /// membre hors connexion. Doit correspondre à la clé privée des Functions.
  final String memberCardPublicKeyBase64;

  bool get isDev => environment == AppEnvironment.dev;

  /// Version dev : données de démonstration. La clé est celle des émulateurs
  /// (functions/.secret.local, créée par `npm --prefix functions run dev-keys`).
  /// Lancer sur le vrai projet : `--dart-define=BACKEND=supabase` (la carte
  /// de membre demande alors aussi la clé de prod, voir [prod]).
  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    backend: String.fromEnvironment('BACKEND') == 'supabase' ? Backend.supabase : Backend.fake,
    memberCardPublicKeyBase64: String.fromEnvironment('BACKEND') == 'supabase'
        ? SupabaseProject.memberCardPublicKey
        : 'K9yu9oLFvsJgkSwurCxzwWyja3JYuWn6bMrXvQgoJNQ=',
  );

  /// Variante locale de développement connectée au projet Supabase en ligne.
  /// Utilisée pour valider les parcours sans toucher à la configuration fake.
  static const onlineDev = AppConfig(
    environment: AppEnvironment.dev,
    backend: Backend.supabase,
    memberCardPublicKeyBase64: SupabaseProject.memberCardPublicKey,
  );

  /// Version prod : projet Supabase.
  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    backend: Backend.supabase,
    memberCardPublicKeyBase64: SupabaseProject.memberCardPublicKey,
  );
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider doit être remplacé au démarrage (bootstrap).'),
);
