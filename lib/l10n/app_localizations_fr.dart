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
  String get onboarding1Title => 'Bienvenue dans la famille MUSC TOGO';

  @override
  String get onboarding1Body =>
      'Le fan club des supporters de Manchester United au Togo, désormais dans ta poche.';

  @override
  String get onboarding2Title => 'Ta carte de membre, toujours sur toi';

  @override
  String get onboarding2Body =>
      'Une carte numérique avec QR code, disponible même sans internet.';

  @override
  String get onboarding3Title => 'Ta cotisation en quelques secondes';

  @override
  String get onboarding3Body =>
      'Paiement par T-Money ou Moov Money (Flooz), reçu immédiat, plus de registre papier.';

  @override
  String get onboarding4Title => 'Ne rate plus rien';

  @override
  String get onboarding4Body =>
      'Projections de matchs, sorties, annonces du bureau et rappels avant chaque match.';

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
