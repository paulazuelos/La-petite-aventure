/// Un autocollant ou un décor gagné.
class Reward {
  const Reward({
    this.id,
    required this.kind,
    required this.code,
    required this.day,
    this.place,
  });

  final int? id;
  final RewardKind kind;
  final String code;
  final String day;

  /// Place du décor sur l'île, entre 0 et 1, ou `null` s'il n'est pas posé.
  final (double, double)? place;

  String get asset => switch (kind) {
    RewardKind.sticker => 'assets/stickers/$code.svg',
    RewardKind.decor => 'assets/decors/$code.svg',
  };
}

enum RewardKind { sticker, decor }

/// Autocollants, gagnés dans cet ordre : un par nœud validé.
const stickers = [
  '01-trophy', '02-crown', '03-rocket', '04-rainbow', '05-unicorn', //
  '06-dragon-face', '07-parrot', '08-gem-stone', '09-balloon',
  '10-party-popper', '11-sauropod', '12-t-rex', '13-castle',
  '14-ferris-wheel', '15-circus-tent', '16-sailboat', '17-butterfly',
  '18-octopus', '19-spouting-whale', '20-tropical-fish', '21-sun-with-face',
  '22-shooting-star', '23-snowman', '24-robot',
];

/// Décors gagnés tous les trois nœuds validés. Les autres viennent des quêtes.
const freeDecors = [
  'hut', 'palm-tree', 'sunflower', 'tent', 'mushroom', 'deciduous-tree', //
  'sailboat', 'tulip', 'evergreen-tree',
];

/// Récompenses d'un nouveau nœud validé. [validated] le compte déjà.
List<(RewardKind, String)> rewardsFor(int validated, Set<String> owned) => [
  if (stickers.where((code) => !owned.contains(code)).firstOrNull
      case final code?)
    (RewardKind.sticker, code),
  if (validated % 3 == 0)
    if (freeDecors.where((code) => !owned.contains(code)).firstOrNull
        case final code?)
      (RewardKind.decor, code),
];
