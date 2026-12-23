# Comment l'application est construite

Flutter 3.50.3 et Dart 3.14.3.

## Les couches

```
lib/
  main.dart   Ouvre la base et démarre l'application
  app.dart    Thème, langue, orientation, verrouillage en arrière-plan
  domain/     Règles métier en Dart pur, sans interface ni base
  data/       Schéma SQLite et requêtes
  services/   Voix, volume, code parent
  state/      État partagé par les écrans (provider)
  ui/         Écrans, navigation, thème
  l10n/       Textes affichés (app_fr.arb) et code généré
```

`ui` utilise `state`, qui utilise `data` et `services`, qui utilisent `domain`.
Jamais l'inverse. Chaque couche a un sous-dossier par domaine : `content`,
`family`, `session`.

## Règles

- `package:material_ui/material_ui.dart`, jamais `package:flutter/material.dart`.
  Les traductions de Material viennent aussi de `material_ui`.
- Les textes affichés sont dans `lib/l10n/app_fr.arb`. Après un changement :
  `flutter gen-l10n`.
- Les codes du catalogue (`CE1`, `Lecture`, `NUM-CP-2`) ne changent jamais : la
  base s'en sert.
- L'heure et le hasard sont fournis par l'appelant, pour rejouer un test.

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
| `rewards` | Autocollants et décors |

Supprimer un enfant efface toutes ses données.

## La navigation

Les adresses sont dans `lib/ui/router.dart`, avec le code de chaque écran. Sans
code parent, toute adresse mène à la bienvenue. Les écrans de `/parents` sont
tous derrière le code. Un écran pas encore réalisé est un `PendingScreen`.

## Vie privée

- Aucune permission n'est utilisée par l'application.
- La sauvegarde automatique d'Android et la copie vers un nouveau téléphone sont
  désactivées (`AndroidManifest.xml`, `data_extraction_rules.xml`).

## Intégration continue

`.github/workflows/ci.yml` lance l'analyse, les tests, et les compilations
Android et iOS à chaque envoi sur GitHub, quelle que soit la branche.
