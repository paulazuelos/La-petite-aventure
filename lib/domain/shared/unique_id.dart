import 'dart:math';

/// Identifiant aléatoire de 128 bits, en hexadécimal. [random] est fourni par
/// l'appelant pour rejouer un test à l'identique.
String newUniqueId(Random random) => [
  for (var i = 0; i < 16; i++)
    random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
