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
  /// **'La petite aventure'**
  String get appTitle;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get next;

  /// No description provided for @erase.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get erase;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Des îles à explorer, une notion à la fois'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Français et maths, de la petite section au CM2.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomePin.
  ///
  /// In fr, this message translates to:
  /// **'Pour commencer, un parent choisit un code à 4 chiffres.'**
  String get welcomePin;

  /// No description provided for @welcomeCreatePin.
  ///
  /// In fr, this message translates to:
  /// **'Créer le code parent'**
  String get welcomeCreatePin;

  /// No description provided for @pinCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code parent'**
  String get pinCreateTitle;

  /// No description provided for @pinCreateFirst.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un code'**
  String get pinCreateFirst;

  /// No description provided for @pinCreateSecond.
  ///
  /// In fr, this message translates to:
  /// **'Tape-le encore une fois'**
  String get pinCreateSecond;

  /// No description provided for @pinCreateHelp.
  ///
  /// In fr, this message translates to:
  /// **'Il protège le temps de jeu et le suivi. Pense à noter ce code.'**
  String get pinCreateHelp;

  /// No description provided for @pinMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux codes sont différents. Recommence.'**
  String get pinMismatch;

  /// No description provided for @pinEnter.
  ///
  /// In fr, this message translates to:
  /// **'Entre ton code'**
  String get pinEnter;

  /// No description provided for @pinWrong.
  ///
  /// In fr, this message translates to:
  /// **'Ce n’est pas le bon code.'**
  String get pinWrong;

  /// No description provided for @pinDigits.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun chiffre saisi} =1{1 chiffre saisi sur 4} other{{count} chiffres saisis sur 4}}'**
  String pinDigits(int count);

  /// No description provided for @profilesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui joue ?'**
  String get profilesTitle;

  /// No description provided for @profilesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun enfant pour l’instant. Un parent peut en ajouter un dans l’espace parents.'**
  String get profilesEmpty;

  /// No description provided for @profileDetails.
  ///
  /// In fr, this message translates to:
  /// **'{grade} · {minutes} min par jour'**
  String profileDetails(String grade, int minutes);

  /// No description provided for @parentArea.
  ///
  /// In fr, this message translates to:
  /// **'Espace parents'**
  String get parentArea;

  /// No description provided for @mutedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le son est coupé'**
  String get mutedTitle;

  /// No description provided for @mutedAction.
  ///
  /// In fr, this message translates to:
  /// **'Remettre le son'**
  String get mutedAction;

  /// No description provided for @pendingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran arrive bientôt.'**
  String get pendingMessage;

  /// No description provided for @companionName.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, coco{Coco} hulotte{Hulotte} filou{Filou} nino{Nino} other{}}'**
  String companionName(String code);

  /// No description provided for @companionLabel.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, coco{Coco la coccinelle} hulotte{Hulotte la chouette} filou{Filou le renard} nino{Nino le pingouin} other{}}'**
  String companionLabel(String code);

  /// No description provided for @screenNewChild.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un enfant'**
  String get screenNewChild;

  /// No description provided for @screenCompanion.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton compagnon'**
  String get screenCompanion;

  /// No description provided for @screenMap.
  ///
  /// In fr, this message translates to:
  /// **'La carte'**
  String get screenMap;

  /// No description provided for @screenArchipelago.
  ///
  /// In fr, this message translates to:
  /// **'L’archipel'**
  String get screenArchipelago;

  /// No description provided for @screenExplanation.
  ///
  /// In fr, this message translates to:
  /// **'L’explication'**
  String get screenExplanation;

  /// No description provided for @screenExercise.
  ///
  /// In fr, this message translates to:
  /// **'L’exercice'**
  String get screenExercise;

  /// No description provided for @screenResult.
  ///
  /// In fr, this message translates to:
  /// **'Bravo !'**
  String get screenResult;

  /// No description provided for @screenBedtime.
  ///
  /// In fr, this message translates to:
  /// **'À demain !'**
  String get screenBedtime;

  /// No description provided for @screenAlbum.
  ///
  /// In fr, this message translates to:
  /// **'Mon album'**
  String get screenAlbum;

  /// No description provided for @screenNotebook.
  ///
  /// In fr, this message translates to:
  /// **'Mon carnet'**
  String get screenNotebook;

  /// No description provided for @screenTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get screenTracking;

  /// No description provided for @screenSkills.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des notions'**
  String get screenSkills;

  /// No description provided for @screenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get screenSettings;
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
