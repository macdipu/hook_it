import 'dart:io';

import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/world_rules.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/level_definition.dart';

/// Reads and parses a level JSON file relative to the package root.
LevelDefinition loadLevelFile(String path) =>
    const LevelParser().parse(File(path).readAsStringSync(), name: path);

/// A minimal level (10 × 17.78 m, launcher bottom-left) with the given
/// entity lists in JSON form.
LevelDefinition testLevel({
  List<Map<String, Object?>> payloads = const [],
  List<Map<String, Object?>> anchors = const [],
  List<Map<String, Object?>> targets = const [],
  List<Map<String, Object?>> solids = const [],
  List<Map<String, Object?>> mechanisms = const [],
  List<Map<String, Object?>> hazards = const [],
  List<Map<String, Object?>> zones = const [],
  List<Map<String, Object?>> gears = const [],
  List<Object?> gravity = const [0, 10],
}) => const LevelParser().parseJson({
  'schemaVersion': 1,
  'id': 'test',
  'worldId': 'w1',
  'index': 0,
  'name': 'Test',
  'world': {'width': 10, 'height': 17.78, 'gravity': gravity},
  'launcher': {
    'position': [0.5, 17],
  },
  'stars': {'maxMoves': 3},
  'payloads': payloads,
  'anchors': anchors,
  'targets': targets,
  'solids': solids,
  'mechanisms': mechanisms,
  'hazards': hazards,
  'zones': zones,
  'gears': gears,
});

/// A level built headless in its own world, with its world rules.
class BuiltLevel {
  /// Builds [def] in a fresh [LevelWorld] driven by [WorldRules].
  factory BuiltLevel(LevelDefinition def) {
    final world = LevelWorld();
    final entities = const LevelFactory().build(
      def,
      world,
      addComponents: false,
    );
    final rules = WorldRules(entities, world);
    world.rules = rules;
    return BuiltLevel._(world, entities, rules);
  }

  BuiltLevel._(this.world, this.entities, this.rules);

  /// The world (destroy with [dispose]).
  final LevelWorld world;

  /// The built entities.
  final LevelEntities entities;

  /// The world rules.
  final WorldRules rules;

  /// Runs [ticks] fixed ticks; returns the reports in order.
  List<WorldTickReport> run(int ticks) {
    final reports = <WorldTickReport>[];
    for (var i = 0; i < ticks; i++) {
      world.stepOneTick();
      reports.add(rules.lastReport);
    }
    return reports;
  }

  /// Frees the native world.
  void dispose() => world.destroyPhysics();
}
