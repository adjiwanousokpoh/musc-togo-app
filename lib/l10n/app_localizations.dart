import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'MUSC TOGO'**
  String get appTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStart;

  /// No description provided for @onboarding1Eyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans'**
  String get onboarding1Eyebrow;

  /// No description provided for @onboarding1Line1.
  ///
  /// In fr, this message translates to:
  /// **'La famille'**
  String get onboarding1Line1;

  /// No description provided for @onboarding1Line2.
  ///
  /// In fr, this message translates to:
  /// **'MUSC TOGO'**
  String get onboarding1Line2;

  /// No description provided for @onboarding1Body.
  ///
  /// In fr, this message translates to:
  /// **'Le fan club des supporters de Manchester United au Togo, désormais dans ta poche.'**
  String get onboarding1Body;

  /// No description provided for @onboarding1PhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs de Manchester United réunis pour fêter un but'**
  String get onboarding1PhotoLabel;

  /// No description provided for @onboarding2Line1.
  ///
  /// In fr, this message translates to:
  /// **'Ta carte de membre,'**
  String get onboarding2Line1;

  /// No description provided for @onboarding2Line2.
  ///
  /// In fr, this message translates to:
  /// **'toujours sur toi'**
  String get onboarding2Line2;

  /// No description provided for @onboarding2Body.
  ///
  /// In fr, this message translates to:
  /// **'Carte numérique avec QR code, disponible même sans internet.'**
  String get onboarding2Body;

  /// No description provided for @onboarding2PhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Joueur de Manchester United de dos, numéro 8, levant le doigt vers les tribunes'**
  String get onboarding2PhotoLabel;

  /// No description provided for @onboarding3Line1.
  ///
  /// In fr, this message translates to:
  /// **'Ta cotisation'**
  String get onboarding3Line1;

  /// No description provided for @onboarding3Line2.
  ///
  /// In fr, this message translates to:
  /// **'toujours à jour'**
  String get onboarding3Line2;

  /// No description provided for @onboarding3Body.
  ///
  /// In fr, this message translates to:
  /// **'Le trésorier enregistre ton paiement dans l’app : tu vois ton statut et tu reçois ton reçu. Fini le registre papier.'**
  String get onboarding3Body;

  /// No description provided for @onboarding3PhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Joueur de Manchester United souriant sur la pelouse'**
  String get onboarding3PhotoLabel;

  /// No description provided for @onboarding4Line1.
  ///
  /// In fr, this message translates to:
  /// **'Ne rate'**
  String get onboarding4Line1;

  /// No description provided for @onboarding4Line2.
  ///
  /// In fr, this message translates to:
  /// **'plus rien !'**
  String get onboarding4Line2;

  /// No description provided for @onboarding4Body.
  ///
  /// In fr, this message translates to:
  /// **'Projections de matchs, sorties, annonces du bureau et rappels avant chaque match.'**
  String get onboarding4Body;

  /// No description provided for @onboarding4PhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Action de match à Old Trafford'**
  String get onboarding4PhotoLabel;

  /// No description provided for @onboardingPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Slide précédente'**
  String get onboardingPrevious;

  /// No description provided for @onboardingPageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Page {current} sur {total}'**
  String onboardingPageLabel(int current, int total);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les matchs, les événements et ta carte de membre, au même endroit.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeSignIn.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get welcomeSignIn;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTitle;

  /// No description provided for @welcomePhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Supporters réunis pour un match'**
  String get welcomePhotoLabel;

  /// No description provided for @welcomeTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Entre dans'**
  String get welcomeTitleLine1;

  /// No description provided for @welcomeTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'le club'**
  String get welcomeTitleLine2;

  /// No description provided for @signUpTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton'**
  String get signUpTitleLine1;

  /// No description provided for @signUpTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'compte'**
  String get signUpTitleLine2;

  /// No description provided for @signInTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Content de'**
  String get signInTitleLine1;

  /// No description provided for @signInTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'te revoir'**
  String get signInTitleLine2;

  /// No description provided for @signUpLead.
  ///
  /// In fr, this message translates to:
  /// **'On t\'envoie un code à 6 chiffres pour vérifier que c\'est bien toi.'**
  String get signUpLead;

  /// No description provided for @signInLead.
  ///
  /// In fr, this message translates to:
  /// **'Saisis l\'adresse de ton compte : on t\'envoie un code de connexion.'**
  String get signInLead;

  /// No description provided for @authChannelLabel.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code par'**
  String get authChannelLabel;

  /// No description provided for @authChannelEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get authChannelEmail;

  /// No description provided for @authChannelPhone.
  ///
  /// In fr, this message translates to:
  /// **'SMS'**
  String get authChannelPhone;

  /// No description provided for @authPhoneSoon.
  ///
  /// In fr, this message translates to:
  /// **'La connexion par SMS arrive bientôt. Utilise ton e-mail pour l\'instant.'**
  String get authPhoneSoon;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'prenom@exemple.com'**
  String get authEmailHint;

  /// No description provided for @signUpEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle servira à te connecter. Elle reste privée.'**
  String get signUpEmailHint;

  /// No description provided for @signInEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'L\'adresse utilisée lors de ton inscription.'**
  String get signInEmailHint;

  /// No description provided for @authEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisis ton adresse e-mail.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n\'est pas valide.'**
  String get authEmailInvalid;

  /// No description provided for @authSendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get authSendCode;

  /// No description provided for @authAlreadyMember.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get authAlreadyMember;

  /// No description provided for @authNotMemberYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? Créer un compte'**
  String get authNotMemberYet;

  /// No description provided for @authCodeTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Saisis'**
  String get authCodeTitleLine1;

  /// No description provided for @authCodeTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'le code'**
  String get authCodeTitleLine2;

  /// No description provided for @authCodeSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé à '**
  String get authCodeSentTo;

  /// No description provided for @authChangeEmail.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'adresse'**
  String get authChangeEmail;

  /// No description provided for @authCodeFieldLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
  String get authCodeFieldLabel;

  /// No description provided for @authCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Pense à regarder dans les courriers indésirables.'**
  String get authCodeHint;

  /// No description provided for @authCodeIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect. Il te reste {left} {left, plural, =1{essai} other{essais}}.'**
  String authCodeIncorrect(int left);

  /// No description provided for @authCodeTooManyAttempts.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais. Réessaie dans 15 minutes.'**
  String get authCodeTooManyAttempts;

  /// No description provided for @authCodeResent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code envoyé.'**
  String get authCodeResent;

  /// No description provided for @authResendCode.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get authResendCode;

  /// No description provided for @authResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {time}'**
  String authResendIn(String time);

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get fieldRequired;

  /// No description provided for @profileTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Parle-nous'**
  String get profileTitleLine1;

  /// No description provided for @profileTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'de toi'**
  String get profileTitleLine2;

  /// No description provided for @profileLead.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations apparaîtront sur ta carte de membre.'**
  String get profileLead;

  /// No description provided for @profileAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get profileAddPhoto;

  /// No description provided for @profilePhotoError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir tes photos.'**
  String get profilePhotoError;

  /// No description provided for @profileFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get profileLastName;

  /// No description provided for @profileSex.
  ///
  /// In fr, this message translates to:
  /// **'Sexe'**
  String get profileSex;

  /// No description provided for @profileSexMale.
  ///
  /// In fr, this message translates to:
  /// **'Homme'**
  String get profileSexMale;

  /// No description provided for @profileSexFemale.
  ///
  /// In fr, this message translates to:
  /// **'Femme'**
  String get profileSexFemale;

  /// No description provided for @profileVisible.
  ///
  /// In fr, this message translates to:
  /// **'Visible sur mon profil'**
  String get profileVisible;

  /// No description provided for @profileBirthDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get profileBirthDate;

  /// No description provided for @profileBirthHint.
  ///
  /// In fr, this message translates to:
  /// **'JJ/MM/AAAA'**
  String get profileBirthHint;

  /// No description provided for @profileBirthVisible.
  ///
  /// In fr, this message translates to:
  /// **'Anniversaire visible'**
  String get profileBirthVisible;

  /// No description provided for @profileBirthInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Date invalide. Exemple : 24/05/1995.'**
  String get profileBirthInvalid;

  /// No description provided for @profileCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get profileCountry;

  /// No description provided for @profileCountryHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un pays'**
  String get profileCountryHint;

  /// No description provided for @profileCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get profileCity;

  /// No description provided for @profileCityHint.
  ///
  /// In fr, this message translates to:
  /// **'Lomé, Kara, Sokodé…'**
  String get profileCityHint;

  /// No description provided for @profileCityHintOther.
  ///
  /// In fr, this message translates to:
  /// **'Ta ville'**
  String get profileCityHintOther;

  /// No description provided for @rulesTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Le règlement'**
  String get rulesTitleLine1;

  /// No description provided for @rulesTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'du club'**
  String get rulesTitleLine2;

  /// No description provided for @rulesLead.
  ///
  /// In fr, this message translates to:
  /// **'Lis-le avant d\'envoyer ta demande d\'adhésion.'**
  String get rulesLead;

  /// No description provided for @rulesText.
  ///
  /// In fr, this message translates to:
  /// **'Le règlement intérieur sera fourni par le bureau.\n\n1. Respecter les autres membres et supporters.\n2. Payer sa cotisation à temps.\n3. Représenter dignement le club lors des événements.'**
  String get rulesText;

  /// No description provided for @rulesAccept.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai lu et j\'accepte le règlement du club.'**
  String get rulesAccept;

  /// No description provided for @rulesSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma demande'**
  String get rulesSend;

  /// No description provided for @sentTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte'**
  String get sentTitleLine1;

  /// No description provided for @sentTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'est créé, {name} !'**
  String sentTitleLine2(String name);

  /// No description provided for @sentLead.
  ///
  /// In fr, this message translates to:
  /// **'Ta demande d\'adhésion est partie. Le bureau va l\'étudier.'**
  String get sentLead;

  /// No description provided for @sentFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre ma demande'**
  String get sentFollow;

  /// No description provided for @statusPendingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande en attente'**
  String get statusPendingTitle;

  /// No description provided for @statusPendingBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu recevras une notification dès que le bureau aura répondu.'**
  String get statusPendingBody;

  /// No description provided for @statusRefusedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get statusRefusedTitle;

  /// No description provided for @statusRefusedReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {reason}'**
  String statusRefusedReason(String reason);

  /// No description provided for @statusNoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu n\'as pas encore envoyé de demande d\'adhésion.'**
  String get statusNoneBody;

  /// No description provided for @profileOnlyTitleLine1.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue,'**
  String get profileOnlyTitleLine1;

  /// No description provided for @profileOnlyTitleLine2.
  ///
  /// In fr, this message translates to:
  /// **'{name}'**
  String profileOnlyTitleLine2(String name);

  /// No description provided for @profileOnlyRetry.
  ///
  /// In fr, this message translates to:
  /// **'Refaire une demande'**
  String get profileOnlyRetry;

  /// No description provided for @trackerAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé'**
  String get trackerAccount;

  /// No description provided for @trackerSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get trackerSent;

  /// No description provided for @trackerReview.
  ///
  /// In fr, this message translates to:
  /// **'Validation par le bureau'**
  String get trackerReview;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @comingSoonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran sera disponible dans une prochaine version de l\'application.'**
  String get comingSoonBody;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
