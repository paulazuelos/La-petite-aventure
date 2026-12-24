// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'La petite aventure';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Continuer';

  @override
  String get erase => 'Effacer';

  @override
  String get help => 'Aide';

  @override
  String get listen => 'Écouter';

  @override
  String get listenAgain => 'Réécouter';

  @override
  String get stopTitle => 'On arrête cet exercice ?';

  @override
  String get stopText =>
      'Les questions déjà faites sont gardées, mais il faudra recommencer la série.';

  @override
  String get stopKeep => 'Je continue';

  @override
  String get stopLeave => 'J’arrête';

  @override
  String feedbackRight(String index) {
    String _temp0 = intl.Intl.selectLogic(index, {
      '0': 'Bravo !',
      '1': 'Oui, c’est ça !',
      '2': 'Bien joué !',
      '3': 'Super !',
      'other': 'Exactement !',
    });
    return '$_temp0';
  }

  @override
  String get feedbackLate => 'Voilà, tu y es arrivé !';

  @override
  String feedbackRetry(String index) {
    String _temp0 = intl.Intl.selectLogic(index, {
      '0': 'Presque ! Essaie encore.',
      '1': 'Pas tout à fait. Regarde bien.',
      'other': 'On réessaie ensemble.',
    });
    return '$_temp0';
  }

  @override
  String progressLabel(int number, int total) {
    return 'Question $number sur $total';
  }

  @override
  String get rule => 'La règle';

  @override
  String get tip => 'L’astuce';

  @override
  String get example => 'Un exemple';

  @override
  String get explanationPlay => 'Je joue';

  @override
  String get explanationTogether => 'On essaie ensemble';

  @override
  String get explanationTogetherTitle => 'À nous deux';

  @override
  String get explanationHint => 'Touche ce qui brille.';

  @override
  String resultTitle(int score, int total) {
    return 'Bravo, $score sur $total !';
  }

  @override
  String resultAlmost(int score, int total) {
    return '$score sur $total. Tu progresses !';
  }

  @override
  String resultStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles sur 3',
      one: '1 étoile sur 3',
      zero: 'Pas encore d’étoile',
    );
    return '$_temp0';
  }

  @override
  String resultValidated(String node) {
    return '« $node » est validé.';
  }

  @override
  String resultUnlocked(String node) {
    return 'La suite du chemin est ouverte : « $node ».';
  }

  @override
  String get resultNextLevel => 'Encore une série pour valider ce nœud.';

  @override
  String resultRetry(int count) {
    return 'Il faut $count bonnes réponses du premier coup. On recommence ?';
  }

  @override
  String get resultChallenge => 'Défi réussi : la troisième étoile est à toi !';

  @override
  String get resultQuest => 'Le pont est réparé !';

  @override
  String resultEasier(String node) {
    return 'Un exercice plus facile peut t’aider : « $node ».';
  }

  @override
  String get newSticker => 'Nouvel autocollant';

  @override
  String get newDecor => 'Nouveau décor pour ton île';

  @override
  String get nextExercise => 'Exercice suivant';

  @override
  String get nextLevel => 'Continuer';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get tryChallenge => 'Tenter le défi';

  @override
  String get theMap => 'La carte';

  @override
  String endSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count exercices, et je vais me coucher.',
      one: 'Encore 1 exercice, et je vais me coucher.',
    );
    return '$_temp0';
  }

  @override
  String mapHello(String name) {
    return 'Bonjour $name';
  }

  @override
  String get mapStart => 'On commence par quoi ?';

  @override
  String mapStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles',
      one: '1 étoile',
      zero: 'Aucune étoile',
    );
    return '$_temp0';
  }

  @override
  String reason(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'review': 'à revoir',
      'neglected': 'peu joué',
      'fresh': 'nouveau',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get changeProfile => 'Changer de joueur';

  @override
  String lockedNode(String node) {
    return 'Ce nœud s’ouvrira quand « $node » sera validé.';
  }

  @override
  String get mistyNode =>
      'Cette partie est dans la brume. Finis d’abord les nœuds de ta classe sur ce chemin.';

  @override
  String nodeState(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'open': 'à jouer',
      'done': 'validé',
      'review': 'à revoir',
      'locked': 'verrouillé',
      'misty': 'dans la brume',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get nodePlay => 'Jouer';

  @override
  String get nodeExplain => 'Explique-moi';

  @override
  String nodeLevel(int level, String text) {
    return 'Palier $level : $text';
  }

  @override
  String quest(String name) {
    return 'Pont : $name';
  }

  @override
  String get questLocked => 'Valide ces deux nœuds pour ouvrir le pont.';

  @override
  String get questPlay => 'Traverser le pont';

  @override
  String get questReplay => 'Rejouer la quête';

  @override
  String get questDone => 'Pont réparé';

  @override
  String get companionTitle => 'Qui t’accompagne ?';

  @override
  String companionChoose(String name) {
    return 'Je choisis $name';
  }

  @override
  String companionIntro(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'coco': 'Moi, c’est Coco. J’ai plein de points à te montrer !',
      'hulotte': 'Moi, c’est Hulotte. Je t’attends, bien réveillée !',
      'filou': 'Moi, c’est Filou. On part explorer ?',
      'nino': 'Moi, c’est Nino. On glisse d’île en île ?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String bedtimeTitle(String name) {
    return '$name va se coucher';
  }

  @override
  String bedtimeText(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu as fini $count exercices aujourd’hui. À demain, $name !',
      one: 'Tu as fini 1 exercice aujourd’hui. À demain, $name !',
      zero: 'À demain, $name !',
    );
    return '$_temp0';
  }

  @override
  String get bedtimeNight => 'Bonne nuit';

  @override
  String get bedtimeExtend => '5 minutes de plus';

  @override
  String get bedtimeExtendHint => 'Un parent entre son code.';

  @override
  String get albumTitle => 'Mon île';

  @override
  String albumStickers(int count, int total) {
    return 'Mes autocollants, $count sur $total';
  }

  @override
  String get albumDecors => 'Mes décors';

  @override
  String get albumHint =>
      'Glisse un décor pour le déplacer. Touche-le pour le ranger.';

  @override
  String get albumPlace => 'Touche un décor pour le poser sur ton île.';

  @override
  String get albumEmpty =>
      'Valide des nœuds pour gagner des autocollants et des décors.';

  @override
  String get notebookTitle => 'Mon carnet';

  @override
  String get notebookAll => 'Tout';

  @override
  String get notebookFrench => 'Français';

  @override
  String get notebookMaths => 'Maths';

  @override
  String get notebookEmpty =>
      'Ton carnet se remplit avec les règles que tu découvres.';

  @override
  String get notebookNothing => 'Rien ici pour l’instant.';

  @override
  String get report => 'Signaler';

  @override
  String get reportTitle => 'Signaler cette question';

  @override
  String reportKind(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'tooEasy': 'Trop facile',
      'tooHard': 'Trop dur',
      'mistake': 'Erreur',
      'unclear': 'Consigne peu claire',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get reportComment => 'Remarque (facultatif)';

  @override
  String get reportSend => 'Enregistrer';

  @override
  String get reportSaved => 'Remarque enregistrée.';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String pinBlocked(int seconds) {
    return 'Trop d’essais. Attends $seconds secondes.';
  }

  @override
  String get pinForgotten => 'Code oublié ?';

  @override
  String get pinForgottenConfirm =>
      'Déverrouille le téléphone pour choisir un nouveau code';

  @override
  String get pinForgottenImpossible =>
      'Ce téléphone n’a pas de verrouillage : l’application ne peut pas vérifier que tu es le parent. Ajoute un verrouillage dans les réglages du téléphone, puis recommence.';

  @override
  String get pinChange => 'Changer le code';

  @override
  String get pinChanged => 'Le nouveau code est enregistré.';

  @override
  String get welcomeRestore => 'Restaurer une sauvegarde';

  @override
  String get childName => 'Prénom ou surnom';

  @override
  String get childGrade => 'Classe';

  @override
  String get childMinutes => 'Temps de jeu par jour';

  @override
  String childMinutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String childMinutesHint(int minutes, String grade) {
    return '$minutes minutes conviennent bien en $grade. Le réglage reste modifiable.';
  }

  @override
  String get childYoungHint =>
      'Entre 3 et 6 ans, le ministère de la Santé recommande un usage des écrans exceptionnel et accompagné. Joue avec ton enfant : à deux, on apprend mieux.';

  @override
  String childAdd(String name) {
    return 'Ajouter $name';
  }

  @override
  String get childAddEmpty => 'Ajouter cet enfant';

  @override
  String get childSave => 'Enregistrer';

  @override
  String childAdded(String name) {
    return '$name peut jouer !';
  }

  @override
  String childEdit(String name) {
    return 'Modifier $name';
  }

  @override
  String get childGradeKept => 'Changer de classe garde toute la progression.';

  @override
  String childDelete(String name) {
    return 'Supprimer $name';
  }

  @override
  String childDeleteText(String name) {
    return 'La progression, les scores et les récompenses de $name seront effacés pour toujours.';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String profileRemaining(String grade, int minutes) {
    return '$grade · $minutes min restantes';
  }

  @override
  String profileTomorrow(String grade) {
    return '$grade · à demain';
  }

  @override
  String get trackingMinutes => 'Minutes jouées';

  @override
  String trackingWeek(String date) {
    return 'Semaine du $date';
  }

  @override
  String get trackingPreviousWeek => 'Semaine précédente';

  @override
  String get trackingNextWeek => 'Semaine suivante';

  @override
  String trackingDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices',
      one: '1 exercice',
      zero: 'aucun exercice',
    );
    return '$day, $_temp0';
  }

  @override
  String get trackingDayEmpty => 'Pas de jeu ce jour-là.';

  @override
  String trackingScore(int score, int total) {
    return '$score sur $total';
  }

  @override
  String get trackingUnfinished => 'arrêté';

  @override
  String get trackingHelp => 'À accompagner';

  @override
  String trackingHelpItem(String node, int count, String tip) {
    return '$node : $count séries sans réussite. $tip';
  }

  @override
  String get trackingNoChild => 'Ajoute un premier enfant pour commencer.';

  @override
  String skillsTitle(String name) {
    return 'Notions de $name';
  }

  @override
  String skillsProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done nœuds',
      one: '1 nœud',
      zero: '0 nœud',
    );
    return '$_temp0 sur $total';
  }

  @override
  String get skillsHint => 'Touche un archipel pour voir ses notions.';

  @override
  String get skillsExplained => 'Explications revues cette semaine';

  @override
  String get skillNever => 'Jamais travaillé.';

  @override
  String skillTries(int level, int count, int score, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return 'Palier $level, $_temp0, $score sur $total à la dernière.';
  }

  @override
  String get skillMistakes => 'Dernières erreurs';

  @override
  String skillMistake(String given) {
    return 'réponse donnée : $given';
  }

  @override
  String get skillNoMistake => 'Aucune erreur enregistrée.';

  @override
  String get skillOpen => 'Ouvrir ce nœud';

  @override
  String skillOpened(String node) {
    return '« $node » est ouvert sur la carte.';
  }

  @override
  String get settingsChildren => 'Les enfants';

  @override
  String get settingsGames => 'Jeux actifs';

  @override
  String settingsGamesCount(int active, int total) {
    return '$active sur $total';
  }

  @override
  String get settingsGamesHint =>
      'Un jeu désactivé disparaît de la carte et ne bloque pas la suite.';

  @override
  String get settingsFamily => 'Pour toute la famille';

  @override
  String settingName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'readAloud': 'Consignes lues à voix haute',
      'effects': 'Bruitages',
      'animations': 'Animations',
      'contrast': 'Contraste renforcé',
      'spacing': 'Lettres plus espacées',
      'review': 'Mode relecture',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get settingsReview => 'Relecture';

  @override
  String get settingsReviewHint =>
      'Tous les nœuds et tous les paliers sont ouverts, sans limite de temps, et un drapeau permet de signaler une question.';

  @override
  String settingsReports(int count) {
    return 'Exporter les remarques ($count)';
  }

  @override
  String get settingsData => 'Sauvegarde et code';

  @override
  String get settingsBackup => 'Sauvegarder la progression';

  @override
  String get settingsRestore => 'Restaurer une sauvegarde';

  @override
  String get settingsRestoreText =>
      'Les enfants et la progression de ce téléphone seront remplacés par ceux de la sauvegarde.';

  @override
  String get settingsRestoreAction => 'Choisir le fichier';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get fileSaved => 'Le fichier est enregistré.';

  @override
  String get fileRestored => 'La sauvegarde est restaurée.';

  @override
  String get fileFailed =>
      'Le fichier n’a pas pu être ouvert ou enregistré. Rien n’a changé.';

  @override
  String get validate => 'Valider';

  @override
  String get showAgain => 'Revoir';

  @override
  String choice(String label) {
    return 'Réponse : $label';
  }

  @override
  String wrongPlace(String item) {
    return '$item, à une autre place';
  }

  @override
  String zoneExpected(String zone, int count) {
    return '$zone : il en faut $count';
  }

  @override
  String get traceArea => 'Tracé à suivre au doigt';

  @override
  String get traceLeft => 'sorti du chemin';

  @override
  String get drum => 'Frapper le tambour';

  @override
  String get listenFirst => 'Écoute d’abord…';

  @override
  String emptySlot(int number) {
    return 'Place $number, vide';
  }

  @override
  String get hiddenCard => 'Carte cachée';

  @override
  String get answerField => 'Réponse';

  @override
  String answerIs(String answer) {
    return 'La réponse : $answer';
  }

  @override
  String get numberLine => 'Droite graduée';

  @override
  String placedAt(String value) {
    return 'posé sur $value';
  }

  @override
  String get moveLeft => 'Reculer';

  @override
  String get moveRight => 'Avancer';

  @override
  String get clock => 'Horloge';

  @override
  String get hourHand => 'Les heures';

  @override
  String get minuteHand => 'Les minutes';

  @override
  String get pay => 'Payer';

  @override
  String paidSoFar(String amount) {
    return 'Tu as posé $amount';
  }

  @override
  String removePiece(String piece) {
    return 'Reprendre $piece';
  }

  @override
  String segmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count traits',
      one: '1 trait',
      zero: 'aucun trait',
    );
    return '$_temp0';
  }

  @override
  String get runProgram => 'Lancer le robot';

  @override
  String grid(int columns, int rows) {
    return 'Quadrillage de $columns sur $rows';
  }

  @override
  String get welcomeTitle => 'Des îles à explorer, une notion à la fois';

  @override
  String get welcomeSubtitle =>
      'Français et maths, de la petite section au CM2.';

  @override
  String get welcomePin =>
      'Pour commencer, un parent choisit un code à 4 chiffres.';

  @override
  String get welcomeCreatePin => 'Créer le code parent';

  @override
  String get pinCreateTitle => 'Code parent';

  @override
  String get pinCreateFirst => 'Choisis un code';

  @override
  String get pinCreateSecond => 'Tape-le encore une fois';

  @override
  String get pinCreateHelp =>
      'Il protège le temps de jeu et le suivi. Pense à noter ce code.';

  @override
  String get pinMismatch => 'Les deux codes sont différents. Recommence.';

  @override
  String get pinEnter => 'Entre ton code';

  @override
  String get pinWrong => 'Ce n’est pas le bon code.';

  @override
  String pinDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chiffres saisis sur 4',
      one: '1 chiffre saisi sur 4',
      zero: 'Aucun chiffre saisi',
    );
    return '$_temp0';
  }

  @override
  String get profilesTitle => 'Qui joue ?';

  @override
  String get profilesEmpty =>
      'Aucun enfant pour l’instant. Un parent peut en ajouter un dans l’espace parents.';

  @override
  String profileDetails(String grade, int minutes) {
    return '$grade · $minutes min par jour';
  }

  @override
  String get parentArea => 'Espace parents';

  @override
  String get mutedTitle => 'Le son est coupé';

  @override
  String get mutedAction => 'Remettre le son';

  @override
  String get pendingMessage => 'Cet écran arrive bientôt.';

  @override
  String companionName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'coco': 'Coco',
      'hulotte': 'Hulotte',
      'filou': 'Filou',
      'nino': 'Nino',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String companionLabel(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'coco': 'Coco la coccinelle',
      'hulotte': 'Hulotte la chouette',
      'filou': 'Filou le renard',
      'nino': 'Nino le pingouin',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get screenNewChild => 'Ajouter un enfant';

  @override
  String get screenCompanion => 'Choisis ton compagnon';

  @override
  String get screenMap => 'La carte';

  @override
  String get screenArchipelago => 'L’archipel';

  @override
  String get screenExplanation => 'L’explication';

  @override
  String get screenExercise => 'L’exercice';

  @override
  String get screenResult => 'Bravo !';

  @override
  String get screenBedtime => 'À demain !';

  @override
  String get screenAlbum => 'Mon album';

  @override
  String get screenNotebook => 'Mon carnet';

  @override
  String get screenTracking => 'Suivi';

  @override
  String get screenSkills => 'Suivi des notions';

  @override
  String get screenSettings => 'Réglages';
}
