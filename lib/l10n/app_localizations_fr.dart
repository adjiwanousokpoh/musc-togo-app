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
  String get welcomeSubtitle =>
      'Les matchs, les événements et ta carte de membre, au même endroit.';

  @override
  String get welcomeCreateAccount => 'Créer mon compte';

  @override
  String get welcomeSignIn => 'J\'ai déjà un compte';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get welcomePhotoLabel => 'Supporters réunis pour un match';

  @override
  String get welcomeTitleLine1 => 'Entre dans';

  @override
  String get welcomeTitleLine2 => 'le club';

  @override
  String get signUpTitleLine1 => 'Crée ton';

  @override
  String get signUpTitleLine2 => 'compte';

  @override
  String get signInTitleLine1 => 'Content de';

  @override
  String get signInTitleLine2 => 'te revoir';

  @override
  String get signUpLead =>
      'On t\'envoie un code à 6 chiffres pour vérifier que c\'est bien toi.';

  @override
  String get signInLead =>
      'Saisis l\'adresse de ton compte : on t\'envoie un code de connexion.';

  @override
  String get authChannelLabel => 'Recevoir le code par';

  @override
  String get authChannelEmail => 'E-mail';

  @override
  String get authChannelPhone => 'SMS';

  @override
  String get authPhoneSoon =>
      'La connexion par SMS arrive bientôt. Utilise ton e-mail pour l\'instant.';

  @override
  String get authEmailLabel => 'Adresse e-mail';

  @override
  String get authEmailHint => 'prenom@exemple.com';

  @override
  String get signUpEmailHint =>
      'Elle servira à te connecter. Elle reste privée.';

  @override
  String get signInEmailHint => 'L\'adresse utilisée lors de ton inscription.';

  @override
  String get authEmailRequired => 'Saisis ton adresse e-mail.';

  @override
  String get authEmailInvalid => 'Cette adresse e-mail n\'est pas valide.';

  @override
  String get authSendCode => 'Recevoir le code';

  @override
  String get authAlreadyMember => 'J\'ai déjà un compte';

  @override
  String get authNotMemberYet => 'Pas encore de compte ? Créer un compte';

  @override
  String get authCodeTitleLine1 => 'Saisis';

  @override
  String get authCodeTitleLine2 => 'le code';

  @override
  String get authCodeSentTo => 'Code envoyé à ';

  @override
  String get authChangeEmail => 'Modifier l\'adresse';

  @override
  String get authCodeFieldLabel => 'Code à 6 chiffres';

  @override
  String get authCodeHint =>
      'Pense à regarder dans les courriers indésirables.';

  @override
  String authCodeIncorrect(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'essais',
      one: 'essai',
    );
    return 'Code incorrect. Il te reste $left $_temp0.';
  }

  @override
  String get authCodeTooManyAttempts =>
      'Trop d\'essais. Réessaie dans 15 minutes.';

  @override
  String get authCodeResent => 'Nouveau code envoyé.';

  @override
  String get authResendCode => 'Renvoyer le code';

  @override
  String authResendIn(String time) {
    return 'Renvoyer le code dans $time';
  }

  @override
  String get commonContinue => 'Continuer';

  @override
  String get fieldRequired => 'Ce champ est obligatoire.';

  @override
  String get profileTitleLine1 => 'Parle-nous';

  @override
  String get profileTitleLine2 => 'de toi';

  @override
  String get profileLead =>
      'Ces informations apparaîtront sur ta carte de membre.';

  @override
  String get profileAddPhoto => 'Ajouter une photo';

  @override
  String get profilePhotoError => 'Impossible d\'ouvrir tes photos.';

  @override
  String get profileFirstName => 'Prénom';

  @override
  String get profileLastName => 'Nom';

  @override
  String get profileSex => 'Sexe';

  @override
  String get profileSexMale => 'Homme';

  @override
  String get profileSexFemale => 'Femme';

  @override
  String get profileVisible => 'Visible sur mon profil';

  @override
  String get profileBirthDate => 'Date de naissance';

  @override
  String get profileBirthHint => 'JJ/MM/AAAA';

  @override
  String get profileBirthVisible => 'Anniversaire visible';

  @override
  String get profileBirthInvalid => 'Date invalide. Exemple : 24/05/1995.';

  @override
  String get profileCountry => 'Pays';

  @override
  String get profileCountryHint => 'Choisir un pays';

  @override
  String get profileCity => 'Ville';

  @override
  String get profileCityHint => 'Lomé, Kara, Sokodé…';

  @override
  String get profileCityHintOther => 'Ta ville';

  @override
  String get rulesTitleLine1 => 'Le règlement';

  @override
  String get rulesTitleLine2 => 'du club';

  @override
  String get rulesLead => 'Lis-le avant d\'envoyer ta demande d\'adhésion.';

  @override
  String get rulesText =>
      'Le règlement intérieur sera fourni par le bureau.\n\n1. Respecter les autres membres et supporters.\n2. Payer sa cotisation à temps.\n3. Représenter dignement le club lors des événements.';

  @override
  String get rulesAccept => 'J\'ai lu et j\'accepte le règlement du club.';

  @override
  String get rulesSend => 'Envoyer ma demande';

  @override
  String get sentTitleLine1 => 'Ton compte';

  @override
  String sentTitleLine2(String name) {
    return 'est créé, $name !';
  }

  @override
  String get sentLead =>
      'Ta demande d\'adhésion est partie. Le bureau va l\'étudier.';

  @override
  String get sentFollow => 'Suivre ma demande';

  @override
  String get statusPendingTitle => 'Demande en attente';

  @override
  String get statusPendingBody =>
      'Tu recevras une notification dès que le bureau aura répondu.';

  @override
  String get statusRefusedTitle => 'Demande refusée';

  @override
  String statusRefusedReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get statusNoneBody =>
      'Tu n\'as pas encore envoyé de demande d\'adhésion.';

  @override
  String get profileOnlyTitleLine1 => 'Bienvenue,';

  @override
  String profileOnlyTitleLine2(String name) {
    return '$name';
  }

  @override
  String get profileOnlyRetry => 'Refaire une demande';

  @override
  String get trackerAccount => 'Compte créé';

  @override
  String get trackerSent => 'Demande envoyée';

  @override
  String get trackerReview => 'Validation par le bureau';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get comingSoonTitle => 'Bientôt disponible';

  @override
  String get comingSoonBody =>
      'Cet écran sera disponible dans une prochaine version de l\'application.';

  @override
  String get back => 'Retour';
}
