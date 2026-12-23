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
