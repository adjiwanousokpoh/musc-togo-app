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

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le fan club des supporters de Manchester United au Togo.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeSignIn.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte ? Se connecter'**
  String get welcomeSignIn;

  /// No description provided for @welcomeContinueAsGuest.
  ///
  /// In fr, this message translates to:
  /// **'Continuer sans compte'**
  String get welcomeContinueAsGuest;

  /// No description provided for @signUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signUpTitle;

  /// No description provided for @signInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signInTitle;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get homeTitle;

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
