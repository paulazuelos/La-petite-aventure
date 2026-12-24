import 'bank_generators.dart';
import 'calculation_generators.dart';
import 'context.dart';
import 'french_generators.dart';
import 'geometry_generators.dart';
import 'life_generators.dart';
import 'number_generators.dart';

/// Tous les générateurs, par le nom écrit dans les fichiers de contenu.
final Map<String, Generator> generators = {
  ...bankGenerators,
  ...numberGenerators,
  ...calculationGenerators,
  ...geometryGenerators,
  ...lifeGenerators,
  ...frenchGenerators,
};
