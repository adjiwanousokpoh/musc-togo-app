/// Chemins des écrans. Les noms sont en français car ils peuvent apparaître
/// dans les liens des notifications.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/presentation';
  static const welcome = '/bienvenue';

  /// Inscription = demande d'adhésion, en 4 étapes (parcours §2).
  static const signUp = '/inscription';
  static const signUpCode = '/inscription/code';
  static const signUpProfile = '/inscription/profil';
  static const signUpRules = '/inscription/reglement';
  static const signUpSent = '/inscription/envoyee';

  /// Règlement seul, pour renvoyer une demande depuis le profil.
  static const signUpRulesResend = '/profil/demande';

  static const signIn = '/connexion';
  static const signInCode = '/connexion/code';

  /// Profil seul, tant que la demande n'est pas validée (parcours §2.11).
  static const myProfile = '/profil';

  /// Profil complet (membre validé).
  static const profile = '/mon-profil';
  static const editProfile = '/mon-profil/modifier';
  static const privacy = '/mon-profil/confidentialite';
  static const helpContact = '/mon-profil/aide';
  /// Réglages « Me prévenir pour » (maquette ProfilNotifs).
  static const notificationSettings = '/mon-profil/notifications';

  /// Centre de notifications (cloche de la barre du haut).
  static const notifications = '/notifications';

  /// App complète, membres validés.
  static const home = '/accueil';
  static const news = '/annonces';
  static const matches = '/matchs';
  static const events = '/evenements';
  static const memberCard = '/carte';

  static const community = '/communaute';
  static const memberDetail = '/communaute/membre';

  static const matchDetail = '/matchs/detail';

  static const birthdays = '/anniversaires';
  static const eventDetail = '/evenements/detail';
  static const eventForm = '/evenements/formulaire';
  static const eventManage = '/evenements/gerer';
  static const eventAnnouncement = '/evenements/annonce';
  static const myEvents = '/mes-evenements';

  /// Annonces : création et modification (bureau), détail par identifiant
  /// (aussi utilisé par les liens des notifications).
  static const announcementNew = '/annonces/nouvelle';
  static const announcementEdit = '/annonces/modifier';
  static String announcement(String id) => '/annonces/$id';

  /// Détail d'un événement par identifiant (liens des notifications).
  static String event(String id) => '/evenements/$id';
}

/// Écran à afficher après le splash screen (parcours §1.4) :
/// - connecté → accueil (qui renvoie vers le profil seul si la personne
///   n'est pas encore membre) ;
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
