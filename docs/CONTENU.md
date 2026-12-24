# Ajouter ou modifier un exercice

Un nœud est un fichier `assets/content/nodes/<code>.json`. En ajouter un suffit :
il apparaît sur la carte sans changer le code. Le code d'un nœud ne change
jamais, la progression des enfants s'en sert.

## Le fichier d'un nœud

```json
{
  "code": "ACC-CP-1",
  "archipel": "Écriture",
  "branche": "Accords",
  "classe": "CP",
  "rang": 1,
  "notion": "Distinguer singulier et pluriel, masculin et féminin",
  "jeu": "Accorde le groupe",
  "interaction": "Choisir",
  "consigne": "Choisis le mot qui va bien.",
  "regle": "Au pluriel, le nom prend souvent un s : un chat, des chats.",
  "astuce": "Regarde le petit mot devant.",
  "paliers": [
    {
      "description": "un ou une, le ou la",
      "generateur": "choix",
      "questions": ["[img:lune] _ lune|la|le"]
    }
  ]
}
```

- `rang` : place dans la branche, toutes classes confondues, sans trou.
- `paliers` : trois. Chacun a un générateur, et une banque `questions` ou des
  `reglages`.
- Réglages communs : `serie` (nombre de questions, 5 par défaut), `reussite`
  (bonnes réponses demandées), `chrono` (sablier, en secondes), `consigne`
  (remplace celle du nœud).

## Dans un texte

| Écriture | Effet |
| --- | --- |
| `_` | Case à compléter ; un silence pour la voix |
| `*mot*` | Mot mis en valeur |
| `[img:chat]` | Dessin de `assets/images` |
| `[rang:img:chat+img:chat]` | Plusieurs dessins sur une ligne |
| `<son:ch>` | Son isolé enregistré, à l'oral seulement |
| `<pause:600>` | Silence en millisecondes, à l'oral seulement |

## Les banques

| Générateur | Une question | Exemple |
| --- | --- | --- |
| `choix` | énoncé, bonne réponse, leurres | `une grande _\|maison\|maisons` |
| `choix-multiple` | consigne, bonnes, leurres | `Les fruits\|pomme,poire\|chien,vélo` |
| `phrase` | mots séparés par `/`, autre ordre juste après `=`, étiquettes en trop après `+` | `Le chat/dort/ici.=Ici/dort/le chat.` |
| `ordre` | éléments dans le bon ordre, histoire avant `>` | `matin\|midi\|soir` |
| `lettres` | mot à écrire, `-` entre les tuiles d'un son | `Il faut _ se lever.\|absolument` |
| `paires` | deux éléments liés | `grand=petit` |
| `tri` | boîtes et leurs objets, intrus dans `*` | `animal:chat,chien;fruit:pomme;*:vélo` |
| `pieces-de-mot` | sens, morceaux, leurres | `faire de nouveau\|re+faire\|dé,para` |
| `texte` | réponse entre accolades, puis question | `Il dort sous {la table}.\|Où dort-il ?` |
| `texte-choix` | `{"texte": …, "questions": […]}` | Les questions ont le format `choix` |
| `probleme` | énoncé, calcul, valeurs, unité, condition | `{a} pommes, j'en mange {b}.\|a-b\|a:5-9,b:2-4\|pommes\|a-b` |

Les autres générateurs calculent leurs questions : ils sont dans
`lib/domain/games/generators`, avec leurs réglages en commentaire.

## Les quêtes

`assets/content/quests.json` : une quête a les mêmes champs qu'un nœud, avec un
seul `palier`, les deux `noeuds` à valider et le `decor` gagné.

## Les voix enregistrées

Sans enregistrement, le téléphone lit le texte. Les sons sont produits à part,
dans un dossier qui contient `voix-fixes.csv` (une ligne par texte, avec son
`id`) et `opus/` (un fichier `id.ogg` par texte).

```powershell
dart run tool/voices.dart textes DOSSIER   # liste les phrases des questions
dart run tool/voices.dart ranger DOSSIER   # copie les sons dans assets/voice
```

- **`textes`** écrit `voix-questions.csv` : les phrases sans nombre que les
  questions et le compagnon disent, et qui manquent dans `voix-fixes.csv`. À
  relancer quand une banque change ; un même texte garde le même `id`.
- **`ranger`** remplace les sons de `assets/voice/` et écrit `index.json`. Il
  accepte une liste incomplète et affiche le nombre de sons absents.
- **Nombres et calculs :** l'application les assemble, « 7 fois 8 » avec trois
  sons (`lib/domain/session/recorded_voices.dart`).
- **Problèmes avec des nombres tirés au hasard :** le téléphone les lit.

## Contrôler

```powershell
flutter test test/content                              # rapide
flutter test test/content --dart-define=TIRAGES=200    # poussé
flutter test test/layout                               # à l'écran
```

Le premier contrôle vérifie les bonnes réponses, les doublons et les dessins. Le
dernier ouvre chaque palier sur quatre tailles d'écran, et un robot y répond en
touchant l'écran.
