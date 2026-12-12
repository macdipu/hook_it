import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/levels/model/level_manifest.dart';
import 'package:hook_it/levels/model/vec2.dart';

/// A small manifest: w1 (2 levels, free), w2 (1 level, 3 stars).
const testManifest = LevelManifest(
  schemaVersion: 1,
  worlds: [
    WorldEntry(
      id: 'w1',
      name: 'Workshop',
      theme: 'workshop',
      unlockStars: 0,
      levels: ['w1_001', 'w1_002'],
    ),
    WorldEntry(
      id: 'w2',
      name: 'Forest',
      theme: 'forest',
      unlockStars: 3,
      levels: ['w2_001'],
    ),
  ],
);

/// A level with [gears] gears and a three-move limit.
LevelDefinition testLevel({String id = 'w1_001', int gears = 2}) =>
    LevelDefinition(
      schemaVersion: kLevelSchemaVersion,
      id: id,
      worldId: 'w1',
      index: 1,
      name: 'First Hook',
      world: const WorldBounds(width: 9, height: 16),
      launcher: const LauncherDef(position: Vec2(4.5, 14)),
      stars: const StarRules(maxMoves: 3),
      gears: [
        for (var i = 0; i < gears; i++)
          GearDef(id: 'g$i', position: Vec2(i.toDouble(), 1)),
      ],
    );

/// A result for [levelId] with [stars].
LevelResult testResult(
  String levelId, {
  int stars = 3,
  int bestMoves = 2,
  bool allGears = true,
}) => LevelResult(
  levelId: levelId,
  stars: stars,
  bestMoves: bestMoves,
  allGears: allGears,
  completedAt: DateTime.utc(2026, 12),
);
