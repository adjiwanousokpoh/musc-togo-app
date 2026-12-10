// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'MUSC TOGO';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get onboarding1Eyebrow => 'Bienvenue dans';

  @override
  String get onboarding1Line1 => 'La famille';

  @override
  String get onboarding1Line2 => 'MUSC TOGO';

  @override
  String get onboarding1Body =>
      'Le fan club des supporters de Manchester United au Togo, désormais dans ta poche.';

  @override
  String get onboarding1PhotoLabel =>
      'Joueurs de Manchester United réunis pour fêter un but';

  @override
  String get onboarding2Line1 => 'Ta carte de membre,';

  @override
  String get onboarding2Line2 => 'toujours sur toi';

  @override
  String get onboarding2Body =>
      'Carte numérique avec QR code, disponible même sans internet.';

  @override
  String get onboarding2PhotoLabel =>
      'Joueur de Manchester United de dos, numéro 8, levant le doigt vers les tribunes';

  @override
  String get onboarding3Line1 => 'Ta cotisation';

  @override
  String get onboarding3Line2 => 'toujours à jour';

  @override
  String get onboarding3Body =>
      'Le trésorier enregistre ton paiement dans l’app : tu vois ton statut et tu reçois ton reçu. Fini le registre papier.';

  @override
  String get onboarding3PhotoLabel =>
      'Joueur de Manchester United souriant sur la pelouse';

  @override
  String get onboarding4Line1 => 'Ne rate';

  @override
  String get onboarding4Line2 => 'plus rien !';

  @override
  String get onboarding4Body =>
      'Projections de matchs, sorties, annonces du bureau et rappels avant chaque match.';

  @override
  String get onboarding4PhotoLabel => 'Action de match à Old Trafford';

  @override
  String get onboardingPrevious => 'Slide précédente';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get welcomeSubtitle =>
      'Le fan club des supporters de Manchester United au Togo.';

  @override
  String get welcomeCreateAccount => 'Créer un compte';

  @override
  String get welcomeSignIn => 'J\'ai déjà un compte ? Se connecter';

  @override
  String get welcomeContinueAsGuest => 'Continuer sans compte';

  @override
  String get signUpTitle => 'Créer un compte';

  @override
  String get signInTitle => 'Se connecter';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get comingSoonTitle => 'Bientôt disponible';

  @override
  String get comingSoonBody =>
      'Cet écran sera disponible dans une prochaine version de l\'application.';

  @override
  String get back => 'Retour';
}
