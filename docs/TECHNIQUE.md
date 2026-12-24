# Comment l'application est construite

Flutter 3.50.3 et Dart 3.14.3.

## Les couches

```
lib/
  main.dart        Ouvre la base, lit le contenu et démarre l'application
  app_states.dart  Assemble la base, les services et les états
  app.dart         Thème, langue, temps de jeu, verrouillage en arrière-plan
  domain/     Règles métier en Dart pur, sans interface ni base
  data/       Schéma SQLite et requêtes
  services/   Voix, volume, code parent
  state/      État partagé par les écrans (provider)
  ui/         Écrans, navigation, thème
  l10n/       Textes affichés (app_fr.arb) et code généré
```

`ui` utilise `state`, qui utilise `data` et `services`, qui utilisent `domain`.
Jamais l'inverse. Chaque couche a un sous-dossier par domaine : `content`,
`family`, `games`, `map`, `session`, `tracking`, `review`, `backup`.

## Règles

- `package:material_ui/material_ui.dart`, jamais `package:flutter/material.dart`.
  Les traductions de Material viennent aussi de `material_ui`.
- Les textes affichés sont dans `lib/l10n/app_fr.arb`. Après un changement :
  `flutter gen-l10n`.
- Les codes du catalogue (`CE1`, `Lecture`, `NUM-CP-2`) ne changent jamais : la
  base s'en sert.
- L'heure et le hasard sont fournis par l'appelant, pour rejouer un test.

## Une question, du fichier à l'écran

1. `ContentRepository` lit les nœuds et les range dans `Catalogue`.
2. `drawSeries` tire une série à partir d'une graine. La même graine donne la
   même série : une remarque de relecture se rejoue.
3. `ExerciseController` tient le score, les erreurs et l'avancement.
4. `GameView` choisit l'interaction. Un jeu ne connaît que sa question et son
   `GameHost` : il ne sait rien du score.
5. `AdventureState` enregistre chaque réponse aussitôt, puis les étoiles, les
   révisions et les récompenses.

Il y a quinze interactions, une par type de `Question` et par fichier de
`lib/ui/games`. Le format des fichiers est dans [CONTENU.md](CONTENU.md).

## Le temps de jeu

`AdventureState` compte les secondes sur la carte et dans les jeux, application
ouverte. La limite est contrôlée au retour sur la carte et avant chaque
exercice, jamais pendant. Reculer l'horloge du téléphone ne rend pas de temps.

## La base locale

Le schéma est dans `lib/data/app_database.dart`. Pour le changer, ajouter une
étape à `_migrations`, sans toucher aux précédentes.

| Table | Contenu |
| --- | --- |
| `settings` | Empreinte du code parent, réglages généraux |
| `children` | Prénom ou surnom, classe, compagnon, limite de temps |
| `disabled_games` | Jeux désactivés par enfant |
| `progress` | État, palier, étoiles et révisions, par enfant et par nœud |
| `days` | Temps joué par jour, prolongations, annonce de fin |
| `plays` | Exercices joués, avec un identifiant unique |
| `answers` | Réponses, écrites aussitôt et effacées après 90 jours |
| `rewards` | Autocollants et décors, avec leur place sur l'île |
| `reports` | Remarques faites en mode relecture |

Supprimer un enfant efface toutes ses données.

## La navigation

Les adresses sont dans `lib/ui/router.dart`, avec le code de chaque écran. Sans
code parent, toute adresse mène à la bienvenue. Les écrans de `/parents` sont
tous derrière le code. Les écrans de l'enfant sont côte à côte, pas imbriqués :
la carte ne doit pas parler sous un exercice.

## Vie privée

- Aucune permission n'est demandée. Les sauvegardes passent par les écrans de
  fichiers d'Android (`MainActivity.kt`).
- La sauvegarde automatique d'Android et la copie vers un nouveau téléphone sont
  désactivées (`AndroidManifest.xml`, `data_extraction_rules.xml`).

## Intégration continue

`.github/workflows/ci.yml` lance l'analyse, les tests, et les compilations
Android et iOS à chaque envoi sur GitHub, quelle que soit la branche.

## Les tests

| Dossier | Contrôle |
| --- | --- |
| `test/rules_test.dart` | Déblocage, révisions, temps, voix, récompenses |
| `test/content` | Toutes les banques : réponses justes, sans doublon |
| `test/layout` | Chaque palier sur quatre tailles d'écran, joué par un robot |
| `test/journey_test.dart` | Parcours complets, de l'ouverture au coucher |
| `test/app_test.dart` | Navigation, accessibilité, tailles d'écran |

`test/robot.dart` répond en touchant l'écran. `test/support.dart` fournit la base
en mémoire et les doubles de la voix et du téléphone.
