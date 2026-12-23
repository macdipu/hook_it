import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';

import '../../level_fixtures.dart';

/// A 2 m branch rooted at (2, 6) pointing along [angle] degrees.
LevelDefinition _level({double angle = 0, double? breakForce}) => testLevel(
  mechanisms: [
    {
      'id': 'br1',
      'kind': 'branch',
      'position': [2, 6],
      'length': 2,
      'angle': angle,
      'breakForce': ?breakForce,
    },
  ],
);

void main() {
  setUpAll(initializeForge2D);

  late BuiltLevel level;
  tearDown(() => level.dispose());

  BranchComponent branchOf(BuiltLevel l) =>
      l.entities.mechanisms['br1']! as BranchComponent;

  /// Runs [ticks] ticks, pushing the tip down with [force] N before each.
  void pushTip(BranchComponent branch, double force, int ticks) {
    for (var i = 0; i < ticks; i++) {
      if (!branch.isBroken) {
        branch.body.applyForce(Vector2(0, force), point: branch.tip);
      }
      level.run(1);
    }
  }

  test('the limb origin is the tip; the tip is a ray-only anchor', () {
    level = BuiltLevel(_level(angle: -30));
    final branch = branchOf(level);
    const a = -30 * math.pi / 180;
    final tip = Vector2(2 + 2 * math.cos(a), 6 + 2 * math.sin(a));
    expect(branch.body.position.distanceTo(tip), lessThan(1e-5));
    expect(branch.tip.distanceTo(tip), lessThan(1e-5));
    expect(branch.root, Vector2(2, 6));
    expect(branch.limbAngle, closeTo(a, 1e-6));
    expect(branch.bend, closeTo(0, 1e-4));
    expect(branch.body.gravityScale, 0);
    expect(branch.extraBodies, hasLength(1));

    final tipShape = branch.body.shapes.firstWhere(
      (s) => s.filter.categoryBits == kCategoryAnchor,
    );
    expect(tipShape.filter.maskBits, kMaskAnchor);
    expect(tipShape.userData, const EntityRef(EntityKind.anchor, 'br1'));
    final limbShape = branch.body.shapes.firstWhere(
      (s) => s.filter.categoryBits == kCategoryBranch,
    );
    expect(limbShape.filter.maskBits, kMaskBranch);
    expect(level.entities.bodyOf(branch.tipRef), branch.body);
  });

  test('rests at its angle under gravity (the limb ignores gravity)', () {
    level = BuiltLevel(_level());
    final branch = branchOf(level);
    level.run(120);
    expect(branch.bend.abs(), lessThan(1e-4));
    expect(branch.isBroken, isFalse);
  });

  test('rests at any angle, including ±180° (no angle unwinding)', () {
    for (final angle in [180.0, -180.0, 90.0, -150.0, 170.0]) {
      final l = BuiltLevel(_level(angle: angle));
      final branch = branchOf(l);
      l.run(60);
      expect(branch.bend.abs(), lessThan(1e-4), reason: '$angle°');
      expect(branch.hingeForce, lessThan(1e-3), reason: '$angle°');
      l.dispose();
    }
    level = BuiltLevel(_level());
  });

  test('the spring returns a flicked limb to rest', () {
    level = BuiltLevel(_level());
    final branch = branchOf(level);
    branch.body.angularVelocity = 3;
    level.run(6);
    expect(branch.bend, greaterThan(0.05));
    level.run(300);
    expect(branch.bend.abs(), lessThan(0.01));
    expect(branch.body.angularVelocity.abs(), lessThan(0.05));
  });

  test('a steady push bends it clockwise and the spring holds it', () {
    level = BuiltLevel(_level());
    final branch = branchOf(level);
    pushTip(branch, 20, 240);
    expect(branch.bend, greaterThan(0.02));
    expect(branch.bend, lessThan(math.pi / 4));
    expect(branch.hingeForce, closeTo(20, 2));
  });

  test('without breakForce it never breaks', () {
    level = BuiltLevel(_level());
    final branch = branchOf(level);
    pushTip(branch, 500, 60);
    expect(branch.isBroken, isFalse);
  });

  test('does not break below breakForce', () {
    level = BuiltLevel(_level(breakForce: 40));
    final branch = branchOf(level);
    // A sudden load overshoots to about 1.6× its static force (15 → 25 N).
    pushTip(branch, 15, 240);
    expect(branch.isBroken, isFalse);
  });

  test('breaks above breakForce: joint gone, limb falls, tip unhookable', () {
    level = BuiltLevel(_level(breakForce: 40));
    final branch = branchOf(level);
    final reports = <int>[];
    for (var i = 0; i < 120 && !branch.isBroken; i++) {
      branch.body.applyForce(Vector2(0, 80), point: branch.tip);
      final report = level.run(1).single;
      reports.addAll(report.brokenBranches.map((_) => report.tick));
    }
    expect(branch.isBroken, isTrue);
    expect(reports, [branch.brokenTick]);
    expect(branch.body.gravityScale, 1);
    expect(branch.bend, 0);
    expect(branch.hingeForce, 0);
    final y = branch.tip.y;
    level.run(30);
    expect(branch.tip.y, greaterThan(y + 0.5));

    final sweep = HookSweep(level.world.physicsWorld);
    final pivot = Vector2(0.5, 17);
    final towardsTip = branch.tip - pivot;
    final trace = sweep.trace(pivot, math.atan2(towardsTip.y, towardsTip.x));
    expect(trace.snapTarget, isNot(branch.tipRef));
  });

  test('a broken limb leaves the level and is discarded', () {
    level = BuiltLevel(_level(breakForce: 1));
    final branch = branchOf(level);
    pushTip(branch, 50, 5);
    expect(branch.isBroken, isTrue);
    final limb = branch.body;
    final reports = level.run(300);
    expect(branch.isGone, isTrue);
    expect(limb.isValid, isFalse);
    expect(branch.extraBodies.every((b) => !b.isValid), isTrue);
    expect(reports.expand((r) => r.outOfBounds), isEmpty);
  });

  test('the hook ray snaps to the tip as an anchor', () {
    level = BuiltLevel(_level());
    final branch = branchOf(level);
    final pivot = Vector2(0.5, 17);
    final towardsTip = branch.tip - pivot;
    final trace = HookSweep(level.world.physicsWorld)
        .trace(pivot, math.atan2(towardsTip.y, towardsTip.x));
    final hit = trace.result as HookHit;
    expect(hit.hit, const HitInfo(HitKind.anchor, 'br1'));
    expect(hit.body, branch.body);
    expect(hit.point.distanceTo(branch.tip), lessThan(1e-5));
  });

  test('the hook passes through the limb (only the tip is hookable)', () {
    level = BuiltLevel(_level());
    // Straight up through the middle of the limb at x = 3.
    final trace = HookSweep(level.world.physicsWorld)
        .trace(Vector2(3, 12), -math.pi / 2);
    expect(trace.result, isA<HookMissed>());
  });

  test('is deterministic: two pushed runs are bit-identical', () {
    List<double> run() {
      final l = BuiltLevel(_level(breakForce: 60));
      final branch = branchOf(l);
      final out = <double>[];
      for (var i = 0; i < 200; i++) {
        if (!branch.isBroken) {
          branch.body.applyForce(Vector2(0, i * 0.5), point: branch.tip);
        }
        l.run(1);
        out
          ..add(branch.tip.x)
          ..add(branch.tip.y)
          ..add(branch.limbAngle);
      }
      l.dispose();
      return out;
    }

    level = BuiltLevel(_level());
    expect(run(), run());
  });
}
