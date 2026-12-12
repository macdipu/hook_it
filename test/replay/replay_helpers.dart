import 'dart:convert';
import 'dart:io';

import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/command_log.dart';

/// A level listed in the manifest, with its world.
typedef ManifestLevel = ({String worldId, String levelId});

/// Every level in `assets/levels/manifest.json`, in manifest order.
List<ManifestLevel> manifestLevels() {
  final manifest = const LevelParser().parseManifest(
    File('assets/levels/manifest.json').readAsStringSync(),
  );
  return [
    for (final world in manifest.worlds)
      for (final id in world.levels) (worldId: world.id, levelId: id),
  ];
}

/// Parses `assets/levels/<worldId>/<levelId>.json`.
LevelDefinition loadLevel(ManifestLevel entry) {
  final path = 'assets/levels/${entry.worldId}/${entry.levelId}.json';
  return const LevelParser().parse(File(path).readAsStringSync(), name: path);
}

/// Reads `assets/solutions/<worldId>/<levelId>.solution.json`.
Solution loadSolution(ManifestLevel entry) {
  final path =
      'assets/solutions/${entry.worldId}/${entry.levelId}.solution.json';
  return Solution.fromJson(jsonDecode(File(path).readAsStringSync()));
}
