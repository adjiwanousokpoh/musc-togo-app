/// Chemins des écrans. Les noms sont en français car ils peuvent apparaître
/// dans les liens des notifications.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/presentation';
  static const welcome = '/bienvenue';
  static const signUp = '/inscription';
  static const signIn = '/connexion';
  static const home = '/accueil';
}

/// Écran à afficher après le splash screen (parcours §1.4) :
/// - connecté → accueil ;
/// - premier lancement → slides de présentation ;
/// - sinon → écran de bienvenue.
String routeAfterSplash({
  required bool isSignedIn,
  required bool hasSeenOnboarding,
}) {
  if (isSignedIn) return Routes.home;
  if (!hasSeenOnboarding) return Routes.onboarding;
  return Routes.welcome;
}
