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

  /// No description provided for @help.
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get help;

  /// No description provided for @listen.
  ///
  /// In fr, this message translates to:
  /// **'Écouter'**
  String get listen;

  /// No description provided for @listenAgain.
  ///
  /// In fr, this message translates to:
  /// **'Réécouter'**
  String get listenAgain;

  /// No description provided for @stopTitle.
  ///
  /// In fr, this message translates to:
  /// **'On arrête cet exercice ?'**
  String get stopTitle;

  /// No description provided for @stopText.
  ///
  /// In fr, this message translates to:
  /// **'Les questions déjà faites sont gardées, mais il faudra recommencer la série.'**
  String get stopText;

  /// No description provided for @stopKeep.
  ///
  /// In fr, this message translates to:
  /// **'Je continue'**
  String get stopKeep;

  /// No description provided for @stopLeave.
  ///
  /// In fr, this message translates to:
  /// **'J’arrête'**
  String get stopLeave;

  /// No description provided for @feedbackRight.
  ///
  /// In fr, this message translates to:
  /// **'{index, select, 0{Bravo !} 1{Oui, c’est ça !} 2{Bien joué !} 3{Super !} other{Exactement !}}'**
  String feedbackRight(String index);

  /// No description provided for @feedbackLate.
  ///
  /// In fr, this message translates to:
  /// **'Voilà, tu y es arrivé !'**
  String get feedbackLate;

  /// No description provided for @feedbackRetry.
  ///
  /// In fr, this message translates to:
  /// **'{index, select, 0{Presque ! Essaie encore.} 1{Pas tout à fait. Regarde bien.} other{On réessaie ensemble.}}'**
  String feedbackRetry(String index);

  /// No description provided for @progressLabel.
  ///
  /// In fr, this message translates to:
  /// **'Question {number} sur {total}'**
  String progressLabel(int number, int total);

  /// No description provided for @rule.
  ///
  /// In fr, this message translates to:
  /// **'La règle'**
  String get rule;

  /// No description provided for @tip.
  ///
  /// In fr, this message translates to:
  /// **'L’astuce'**
  String get tip;

  /// No description provided for @example.
  ///
  /// In fr, this message translates to:
  /// **'Un exemple'**
  String get example;

  /// No description provided for @explanationPlay.
  ///
  /// In fr, this message translates to:
  /// **'Je joue'**
  String get explanationPlay;

  /// No description provided for @explanationTogether.
  ///
  /// In fr, this message translates to:
  /// **'On essaie ensemble'**
  String get explanationTogether;

  /// No description provided for @explanationTogetherTitle.
  ///
  /// In fr, this message translates to:
  /// **'À nous deux'**
  String get explanationTogetherTitle;

  /// No description provided for @explanationHint.
  ///
  /// In fr, this message translates to:
  /// **'Touche ce qui brille.'**
  String get explanationHint;

  /// No description provided for @resultTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bravo, {score} sur {total} !'**
  String resultTitle(int score, int total);

  /// No description provided for @resultAlmost.
  ///
  /// In fr, this message translates to:
  /// **'{score} sur {total}. Tu progresses !'**
  String resultAlmost(int score, int total);

  /// No description provided for @resultStars.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Pas encore d’étoile} =1{1 étoile sur 3} other{{count} étoiles sur 3}}'**
  String resultStars(int count);

  /// No description provided for @resultValidated.
  ///
  /// In fr, this message translates to:
  /// **'« {node} » est validé.'**
  String resultValidated(String node);

  /// No description provided for @resultUnlocked.
  ///
  /// In fr, this message translates to:
  /// **'La suite du chemin est ouverte : « {node} ».'**
  String resultUnlocked(String node);

  /// No description provided for @resultNextLevel.
  ///
  /// In fr, this message translates to:
  /// **'Encore une série pour valider ce nœud.'**
  String get resultNextLevel;

  /// No description provided for @resultRetry.
  ///
  /// In fr, this message translates to:
  /// **'Il faut {count} bonnes réponses du premier coup. On recommence ?'**
  String resultRetry(int count);

  /// No description provided for @resultChallenge.
  ///
  /// In fr, this message translates to:
  /// **'Défi réussi : la troisième étoile est à toi !'**
  String get resultChallenge;

  /// No description provided for @resultQuest.
  ///
  /// In fr, this message translates to:
  /// **'Le pont est réparé !'**
  String get resultQuest;

  /// No description provided for @resultEasier.
  ///
  /// In fr, this message translates to:
  /// **'Un exercice plus facile peut t’aider : « {node} ».'**
  String resultEasier(String node);

  /// No description provided for @newSticker.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel autocollant'**
  String get newSticker;

  /// No description provided for @newDecor.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau décor pour ton île'**
  String get newDecor;

  /// No description provided for @nextExercise.
  ///
  /// In fr, this message translates to:
  /// **'Exercice suivant'**
  String get nextExercise;

  /// No description provided for @nextLevel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get nextLevel;

  /// No description provided for @playAgain.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get playAgain;

  /// No description provided for @tryChallenge.
  ///
  /// In fr, this message translates to:
  /// **'Tenter le défi'**
  String get tryChallenge;

  /// No description provided for @theMap.
  ///
  /// In fr, this message translates to:
  /// **'La carte'**
  String get theMap;

  /// No description provided for @endSoon.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Encore 1 exercice, et je vais me coucher.} other{Encore {count} exercices, et je vais me coucher.}}'**
  String endSoon(int count);

  /// No description provided for @mapHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String mapHello(String name);

  /// No description provided for @mapStart.
  ///
  /// In fr, this message translates to:
  /// **'On commence par quoi ?'**
  String get mapStart;

  /// No description provided for @mapStars.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune étoile} =1{1 étoile} other{{count} étoiles}}'**
  String mapStars(int count);

  /// No description provided for @reason.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, review{à revoir} neglected{peu joué} fresh{nouveau} other{}}'**
  String reason(String code);

  /// No description provided for @changeProfile.
  ///
  /// In fr, this message translates to:
  /// **'Changer de joueur'**
  String get changeProfile;

  /// No description provided for @lockedNode.
  ///
  /// In fr, this message translates to:
  /// **'Ce nœud s’ouvrira quand « {node} » sera validé.'**
  String lockedNode(String node);

  /// No description provided for @mistyNode.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie est dans la brume. Finis d’abord les nœuds de ta classe sur ce chemin.'**
  String get mistyNode;

  /// No description provided for @nodeState.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, open{à jouer} done{validé} review{à revoir} locked{verrouillé} misty{dans la brume} other{}}'**
  String nodeState(String code);

  /// No description provided for @nodePlay.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get nodePlay;

  /// No description provided for @nodeExplain.
  ///
  /// In fr, this message translates to:
  /// **'Explique-moi'**
  String get nodeExplain;

  /// No description provided for @nodeLevel.
  ///
  /// In fr, this message translates to:
  /// **'Palier {level} : {text}'**
  String nodeLevel(int level, String text);

  /// No description provided for @quest.
  ///
  /// In fr, this message translates to:
  /// **'Pont : {name}'**
  String quest(String name);

  /// No description provided for @questLocked.
  ///
  /// In fr, this message translates to:
  /// **'Valide ces deux nœuds pour ouvrir le pont.'**
  String get questLocked;

  /// No description provided for @questPlay.
  ///
  /// In fr, this message translates to:
  /// **'Traverser le pont'**
  String get questPlay;

  /// No description provided for @questReplay.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer la quête'**
  String get questReplay;

  /// No description provided for @questDone.
  ///
  /// In fr, this message translates to:
  /// **'Pont réparé'**
  String get questDone;

  /// No description provided for @companionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui t’accompagne ?'**
  String get companionTitle;

  /// No description provided for @companionChoose.
  ///
  /// In fr, this message translates to:
  /// **'Je choisis {name}'**
  String companionChoose(String name);

  /// No description provided for @companionIntro.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, coco{Moi, c’est Coco. J’ai plein de points à te montrer !} hulotte{Moi, c’est Hulotte. Je t’attends, bien réveillée !} filou{Moi, c’est Filou. On part explorer ?} nino{Moi, c’est Nino. On glisse d’île en île ?} other{}}'**
  String companionIntro(String code);

  /// No description provided for @bedtimeTitle.
  ///
  /// In fr, this message translates to:
  /// **'{name} va se coucher'**
  String bedtimeTitle(String name);

  /// No description provided for @bedtimeText.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{À demain, {name} !} =1{Tu as fini 1 exercice aujourd’hui. À demain, {name} !} other{Tu as fini {count} exercices aujourd’hui. À demain, {name} !}}'**
  String bedtimeText(int count, String name);

  /// No description provided for @bedtimeNight.
  ///
  /// In fr, this message translates to:
  /// **'Bonne nuit'**
  String get bedtimeNight;

  /// No description provided for @bedtimeExtend.
  ///
  /// In fr, this message translates to:
  /// **'5 minutes de plus'**
  String get bedtimeExtend;

  /// No description provided for @bedtimeExtendHint.
  ///
  /// In fr, this message translates to:
  /// **'Un parent entre son code.'**
  String get bedtimeExtendHint;

  /// No description provided for @albumTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon île'**
  String get albumTitle;

  /// No description provided for @albumStickers.
  ///
  /// In fr, this message translates to:
  /// **'Mes autocollants, {count} sur {total}'**
  String albumStickers(int count, int total);

  /// No description provided for @albumDecors.
  ///
  /// In fr, this message translates to:
  /// **'Mes décors'**
  String get albumDecors;

  /// No description provided for @albumHint.
  ///
  /// In fr, this message translates to:
  /// **'Glisse un décor pour le déplacer. Touche-le pour le ranger.'**
  String get albumHint;

  /// No description provided for @albumPlace.
  ///
  /// In fr, this message translates to:
  /// **'Touche un décor pour le poser sur ton île.'**
  String get albumPlace;

  /// No description provided for @albumEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Valide des nœuds pour gagner des autocollants et des décors.'**
  String get albumEmpty;

  /// No description provided for @notebookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon carnet'**
  String get notebookTitle;

  /// No description provided for @notebookAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get notebookAll;

  /// No description provided for @notebookFrench.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get notebookFrench;

  /// No description provided for @notebookMaths.
  ///
  /// In fr, this message translates to:
  /// **'Maths'**
  String get notebookMaths;

  /// No description provided for @notebookEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ton carnet se remplit avec les règles que tu découvres.'**
  String get notebookEmpty;

  /// No description provided for @notebookNothing.
  ///
  /// In fr, this message translates to:
  /// **'Rien ici pour l’instant.'**
  String get notebookNothing;

  /// No description provided for @report.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler cette question'**
  String get reportTitle;

  /// No description provided for @reportKind.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, tooEasy{Trop facile} tooHard{Trop dur} mistake{Erreur} unclear{Consigne peu claire} other{}}'**
  String reportKind(String code);

  /// No description provided for @reportComment.
  ///
  /// In fr, this message translates to:
  /// **'Remarque (facultatif)'**
  String get reportComment;

  /// No description provided for @reportSend.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get reportSend;

  /// No description provided for @reportSaved.
  ///
  /// In fr, this message translates to:
  /// **'Remarque enregistrée.'**
  String get reportSaved;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @pinBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Attends {seconds} secondes.'**
  String pinBlocked(int seconds);

  /// No description provided for @pinForgotten.
  ///
  /// In fr, this message translates to:
  /// **'Code oublié ?'**
  String get pinForgotten;

  /// No description provided for @pinForgottenConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouille le téléphone pour choisir un nouveau code'**
  String get pinForgottenConfirm;

  /// No description provided for @pinForgottenImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Ce téléphone n’a pas de verrouillage : l’application ne peut pas vérifier que tu es le parent. Ajoute un verrouillage dans les réglages du téléphone, puis recommence.'**
  String get pinForgottenImpossible;

  /// No description provided for @pinChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer le code'**
  String get pinChange;

  /// No description provided for @pinChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau code est enregistré.'**
  String get pinChanged;

  /// No description provided for @welcomeRestore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get welcomeRestore;

  /// No description provided for @childName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom ou surnom'**
  String get childName;

  /// No description provided for @childGrade.
  ///
  /// In fr, this message translates to:
  /// **'Classe'**
  String get childGrade;

  /// No description provided for @childMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Temps de jeu par jour'**
  String get childMinutes;

  /// No description provided for @childMinutesValue.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String childMinutesValue(int minutes);

  /// No description provided for @childMinutesHint.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} minutes conviennent bien en {grade}. Le réglage reste modifiable.'**
  String childMinutesHint(int minutes, String grade);

  /// No description provided for @childYoungHint.
  ///
  /// In fr, this message translates to:
  /// **'Entre 3 et 6 ans, le ministère de la Santé recommande un usage des écrans exceptionnel et accompagné. Joue avec ton enfant : à deux, on apprend mieux.'**
  String get childYoungHint;

  /// No description provided for @childAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {name}'**
  String childAdd(String name);

  /// No description provided for @childAddEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter cet enfant'**
  String get childAddEmpty;

  /// No description provided for @childSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get childSave;

  /// No description provided for @childAdded.
  ///
  /// In fr, this message translates to:
  /// **'{name} peut jouer !'**
  String childAdded(String name);

  /// No description provided for @childEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier {name}'**
  String childEdit(String name);

  /// No description provided for @childGradeKept.
  ///
  /// In fr, this message translates to:
  /// **'Changer de classe garde toute la progression.'**
  String get childGradeKept;

  /// No description provided for @childDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {name}'**
  String childDelete(String name);

  /// No description provided for @childDeleteText.
  ///
  /// In fr, this message translates to:
  /// **'La progression, les scores et les récompenses de {name} seront effacés pour toujours.'**
  String childDeleteText(String name);

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @profileRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{grade} · {minutes} min restantes'**
  String profileRemaining(String grade, int minutes);

  /// No description provided for @profileTomorrow.
  ///
  /// In fr, this message translates to:
  /// **'{grade} · à demain'**
  String profileTomorrow(String grade);

  /// No description provided for @trackingMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Minutes jouées'**
  String get trackingMinutes;

  /// No description provided for @trackingWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine du {date}'**
  String trackingWeek(String date);

  /// No description provided for @trackingPreviousWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine précédente'**
  String get trackingPreviousWeek;

  /// No description provided for @trackingNextWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine suivante'**
  String get trackingNextWeek;

  /// No description provided for @trackingDay.
  ///
  /// In fr, this message translates to:
  /// **'{day}, {count, plural, =0{aucun exercice} =1{1 exercice} other{{count} exercices}}'**
  String trackingDay(String day, int count);

  /// No description provided for @trackingDayEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Pas de jeu ce jour-là.'**
  String get trackingDayEmpty;

  /// No description provided for @trackingScore.
  ///
  /// In fr, this message translates to:
  /// **'{score} sur {total}'**
  String trackingScore(int score, int total);

  /// No description provided for @trackingUnfinished.
  ///
  /// In fr, this message translates to:
  /// **'arrêté'**
  String get trackingUnfinished;

  /// No description provided for @trackingHelp.
  ///
  /// In fr, this message translates to:
  /// **'À accompagner'**
  String get trackingHelp;

  /// No description provided for @trackingHelpItem.
  ///
  /// In fr, this message translates to:
  /// **'{node} : {count} séries sans réussite. {tip}'**
  String trackingHelpItem(String node, int count, String tip);

  /// No description provided for @trackingNoChild.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute un premier enfant pour commencer.'**
  String get trackingNoChild;

  /// No description provided for @skillsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notions de {name}'**
  String skillsTitle(String name);

  /// No description provided for @skillsProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done, plural, =0{0 nœud} =1{1 nœud} other{{done} nœuds}} sur {total}'**
  String skillsProgress(int done, int total);

  /// No description provided for @skillsHint.
  ///
  /// In fr, this message translates to:
  /// **'Touche un archipel pour voir ses notions.'**
  String get skillsHint;

  /// No description provided for @skillsExplained.
  ///
  /// In fr, this message translates to:
  /// **'Explications revues cette semaine'**
  String get skillsExplained;

  /// No description provided for @skillNever.
  ///
  /// In fr, this message translates to:
  /// **'Jamais travaillé.'**
  String get skillNever;

  /// No description provided for @skillTries.
  ///
  /// In fr, this message translates to:
  /// **'Palier {level}, {count, plural, =1{1 série} other{{count} séries}}, {score} sur {total} à la dernière.'**
  String skillTries(int level, int count, int score, int total);

  /// No description provided for @skillMistakes.
  ///
  /// In fr, this message translates to:
  /// **'Dernières erreurs'**
  String get skillMistakes;

  /// No description provided for @skillMistake.
  ///
  /// In fr, this message translates to:
  /// **'réponse donnée : {given}'**
  String skillMistake(String given);

  /// No description provided for @skillNoMistake.
  ///
  /// In fr, this message translates to:
  /// **'Aucune erreur enregistrée.'**
  String get skillNoMistake;

  /// No description provided for @skillOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ce nœud'**
  String get skillOpen;

  /// No description provided for @skillOpened.
  ///
  /// In fr, this message translates to:
  /// **'« {node} » est ouvert sur la carte.'**
  String skillOpened(String node);

  /// No description provided for @settingsChildren.
  ///
  /// In fr, this message translates to:
  /// **'Les enfants'**
  String get settingsChildren;

  /// No description provided for @settingsGames.
  ///
  /// In fr, this message translates to:
  /// **'Jeux actifs'**
  String get settingsGames;

  /// No description provided for @settingsGamesCount.
  ///
  /// In fr, this message translates to:
  /// **'{active} sur {total}'**
  String settingsGamesCount(int active, int total);

  /// No description provided for @settingsGamesHint.
  ///
  /// In fr, this message translates to:
  /// **'Un jeu désactivé disparaît de la carte et ne bloque pas la suite.'**
  String get settingsGamesHint;

  /// No description provided for @settingsFamily.
  ///
  /// In fr, this message translates to:
  /// **'Pour toute la famille'**
  String get settingsFamily;

  /// No description provided for @settingName.
  ///
  /// In fr, this message translates to:
  /// **'{code, select, readAloud{Consignes lues à voix haute} effects{Bruitages} animations{Animations} contrast{Contraste renforcé} spacing{Lettres plus espacées} review{Mode relecture} other{}}'**
  String settingName(String code);

  /// No description provided for @settingsReview.
  ///
  /// In fr, this message translates to:
  /// **'Relecture'**
  String get settingsReview;

  /// No description provided for @settingsReviewHint.
  ///
  /// In fr, this message translates to:
  /// **'Tous les nœuds et tous les paliers sont ouverts, sans limite de temps, et un drapeau permet de signaler une question.'**
  String get settingsReviewHint;

  /// No description provided for @settingsReports.
  ///
  /// In fr, this message translates to:
  /// **'Exporter les remarques ({count})'**
  String settingsReports(int count);

  /// No description provided for @settingsData.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde et code'**
  String get settingsData;

  /// No description provided for @settingsBackup.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder la progression'**
  String get settingsBackup;

  /// No description provided for @settingsRestore.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get settingsRestore;

  /// No description provided for @settingsRestoreText.
  ///
  /// In fr, this message translates to:
  /// **'Les enfants et la progression de ce téléphone seront remplacés par ceux de la sauvegarde.'**
  String get settingsRestoreText;

  /// No description provided for @settingsRestoreAction.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le fichier'**
  String get settingsRestoreAction;

  /// No description provided for @settingsLicences.
  ///
  /// In fr, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// No description provided for @fileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier est enregistré.'**
  String get fileSaved;

  /// No description provided for @fileRestored.
  ///
  /// In fr, this message translates to:
  /// **'La sauvegarde est restaurée.'**
  String get fileRestored;

  /// No description provided for @fileFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier n’a pas pu être ouvert ou enregistré. Rien n’a changé.'**
  String get fileFailed;

  /// No description provided for @validate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @showAgain.
  ///
  /// In fr, this message translates to:
  /// **'Revoir'**
  String get showAgain;

  /// No description provided for @choice.
  ///
  /// In fr, this message translates to:
  /// **'Réponse : {label}'**
  String choice(String label);

  /// No description provided for @wrongPlace.
  ///
  /// In fr, this message translates to:
  /// **'{item}, à une autre place'**
  String wrongPlace(String item);

  /// No description provided for @zoneExpected.
  ///
  /// In fr, this message translates to:
  /// **'{zone} : il en faut {count}'**
  String zoneExpected(String zone, int count);

  /// No description provided for @traceArea.
  ///
  /// In fr, this message translates to:
  /// **'Tracé à suivre au doigt'**
  String get traceArea;

  /// No description provided for @traceLeft.
  ///
  /// In fr, this message translates to:
  /// **'sorti du chemin'**
  String get traceLeft;

  /// No description provided for @drum.
  ///
  /// In fr, this message translates to:
  /// **'Frapper le tambour'**
  String get drum;

  /// No description provided for @listenFirst.
  ///
  /// In fr, this message translates to:
  /// **'Écoute d’abord…'**
  String get listenFirst;

  /// No description provided for @emptySlot.
  ///
  /// In fr, this message translates to:
  /// **'Place {number}, vide'**
  String emptySlot(int number);

  /// No description provided for @hiddenCard.
  ///
  /// In fr, this message translates to:
  /// **'Carte cachée'**
  String get hiddenCard;

  /// No description provided for @answerField.
  ///
  /// In fr, this message translates to:
  /// **'Réponse'**
  String get answerField;

  /// No description provided for @answerIs.
  ///
  /// In fr, this message translates to:
  /// **'La réponse : {answer}'**
  String answerIs(String answer);

  /// No description provided for @numberLine.
  ///
  /// In fr, this message translates to:
  /// **'Droite graduée'**
  String get numberLine;

  /// No description provided for @placedAt.
  ///
  /// In fr, this message translates to:
  /// **'posé sur {value}'**
  String placedAt(String value);

  /// No description provided for @moveLeft.
  ///
  /// In fr, this message translates to:
  /// **'Reculer'**
  String get moveLeft;

  /// No description provided for @moveRight.
  ///
  /// In fr, this message translates to:
  /// **'Avancer'**
  String get moveRight;

  /// No description provided for @clock.
  ///
  /// In fr, this message translates to:
  /// **'Horloge'**
  String get clock;

  /// No description provided for @hourHand.
  ///
  /// In fr, this message translates to:
  /// **'Les heures'**
  String get hourHand;

  /// No description provided for @minuteHand.
  ///
  /// In fr, this message translates to:
  /// **'Les minutes'**
  String get minuteHand;

  /// No description provided for @pay.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get pay;

  /// No description provided for @paidSoFar.
  ///
  /// In fr, this message translates to:
  /// **'Tu as posé {amount}'**
  String paidSoFar(String amount);

  /// No description provided for @removePiece.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre {piece}'**
  String removePiece(String piece);

  /// No description provided for @segmentCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun trait} =1{1 trait} other{{count} traits}}'**
  String segmentCount(int count);

  /// No description provided for @runProgram.
  ///
  /// In fr, this message translates to:
  /// **'Lancer le robot'**
  String get runProgram;

  /// No description provided for @grid.
  ///
  /// In fr, this message translates to:
  /// **'Quadrillage de {columns} sur {rows}'**
  String grid(int columns, int rows);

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
