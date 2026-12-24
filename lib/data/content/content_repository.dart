import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/content/catalogue.dart';
import '../../domain/content/game_node.dart';
import '../../domain/content/lexicon.dart';
import '../../domain/session/recorded_voices.dart';

/// Lit le contenu livré avec l'application. Un nouveau fichier dans
/// `assets/content/nodes/` suffit pour ajouter un nœud (EF-14).
class ContentRepository {
  ContentRepository(this._bundle);

  static const _nodes = 'assets/content/nodes/';
  static const _voices = 'assets/voice/index.json';

  final AssetBundle _bundle;

  Future<Catalogue> load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final paths = manifest.listAssets().where(
      (path) => path.startsWith(_nodes) && path.endsWith('.json'),
    );
    final nodes = await Future.wait(paths.map(_json));
    final lexicon = await _json('assets/content/lexique.json');
    final quests = await _json('assets/content/quests.json');
    return Catalogue(
      nodes: nodes.map(
        (json) => GameNode.fromJson((json as Map).cast<String, Object?>()),
      ),
      lexicon: Lexicon.fromJson((lexicon as Map).cast<String, Object?>()),
      quests: [
        for (final quest in quests as List)
          Quest.fromJson((quest as Map).cast<String, Object?>()),
      ],
    );
  }

  /// Phrases enregistrées : texte dit → fichier. Vide tant que les voix ne sont
  /// pas générées.
  Future<RecordedVoices> loadVoices() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    if (!manifest.listAssets().contains(_voices)) return RecordedVoices.none;
    return RecordedVoices((await _json(_voices) as Map).cast<String, String>());
  }

  Future<Object?> _json(String path) async =>
      jsonDecode(await _bundle.loadString(path, cache: false));
}
