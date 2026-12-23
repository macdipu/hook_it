import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/core/constants/render_layers.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_effect_runner.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';
import 'package:hook_it/game/debug/composite_rules.dart';
import 'package:hook_it/game/debug/sandbox_rules.dart';
import 'package:hook_it/game/input/input_router.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/world_rules.dart';
import 'package:hook_it/levels/level_parser.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';
import 'package:material_ui/material_ui.dart';

/// The asset the sandbox loads by default.
const String kSandboxLevelAsset = 'assets/levels/sandbox.json';

/// Physics sandbox (docs/04-physics-spec.md §9). DEBUG_TOOLS only.
///
/// Builds `assets/levels/sandbox.json` with the `LevelFactory`: one payload
/// of each kind, three anchors, a lever and gate, water and wind zones, a
/// target and a gear. Drag to aim, lift to fire, tap to release, hold the
/// REEL button to reel in.
class SandboxGame extends Forge2DGame<LevelWorld> with HasCommonAtlas {
  /// Creates the sandbox for a parsed level, or for [kSandboxLevelAsset]
  /// when none is given.
  SandboxGame([this._level])
    : super(
        world: LevelWorld(),
        metersToPixels: 1,
        camera: CameraComponent.withFixedResolution(
          width: _defaultWidth,
          height: _defaultHeight,
        ),
      );

  static const double _defaultWidth = 10;
  static const double _defaultHeight = 17.78;

  LevelDefinition? _level;

  /// The level being played.
  LevelDefinition get level => _level!;

  /// The entities the factory built.
  late LevelEntities entities;

  /// The level-object rules (movers, zones, hazards, targets).
  late WorldRules worldRules;

  /// The player's rope.
  late RopeController rope;

  /// The hook projectile.
  late HookProjectile hook;

  /// The rope rules (WP A's state machine).
  late RopeStateMachine ropeRules;

  /// The debug tick rules wiring commands to the rope.
  late SandboxRules rules;

  /// The gesture router.
  late InputRouter input;

  @override
  Color backgroundColor() => const Color(0xFF1E2A2A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _level ??= const LevelParser().parse(
      await rootBundle.loadString(kSandboxLevelAsset),
      name: kSandboxLevelAsset,
    );
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..position = Vector2.zero();
    await camera.viewport.add(
      _ReelButton(
        onChanged: (on) => rules.enqueue(
          on
              ? ReelStartCommand(world.clock.tick + 1)
              : ReelStopCommand(world.clock.tick + 1),
        ),
      ),
    );
    unawaited(loadAtlasOnce(Vector2(_defaultWidth, _defaultHeight), images));
    await _build();
  }

  @override
  void update(double dt) {
    super.update(dt);
    hook.alpha = world.clock.alpha;
  }

  /// Rebuilds the scene from scratch and restarts at tick 0.
  Future<void> reset() async {
    rules.reset();
    world.bodies.toList().forEach(world.destroyBody);
    world
      ..removeAll(world.children)
      ..clock.reset();
    await _build();
  }

  Future<void> _build() async {
    final physics = world.physicsWorld;
    entities = const LevelFactory().build(level, world);
    final launcher = entities.launcher;
    final pivot = launcher.pivot;

    final sweep = HookSweep(physics);
    rope = RopeController(physics);
    hook = HookProjectile(sweep);
    ropeRules = RopeStateMachine(launcher: entities.launcherRef);
    rules = SandboxRules(
      ropeRules: ropeRules,
      hook: hook,
      rope: rope,
      effects: RopeEffectRunner(
        rope: rope,
        hook: hook,
        launcherPivot: pivot,
        bodyOf: entities.bodyOf,
      ),
      brokenBranches: () => worldRules.lastReport.brokenBranches,
    );
    worldRules = WorldRules(entities, world);
    // World rules first: they destroy bodies the rope rules react to.
    world.rules = CompositeRules([worldRules, rules]);

    final preview = AimPreview(
      sweep: sweep,
      origin: pivot,
      ropeState: () => ropeRules.state,
    );
    input = InputRouter(
      enqueue: rules.enqueue,
      currentTick: () => world.clock.tick,
      isAttached: () => ropeRules.state.isAttached,
      canAim: () =>
          ropeRules.state.phase != RopePhase.firing &&
          ropeRules.state.phase != RopePhase.retargeting,
      launcherPivot: pivot,
      minAngle: launcher.minAngle,
      maxAngle: launcher.maxAngle,
      size: Vector2(level.world.width, level.world.height),
      onAim: (angle, {required clamped}) {
        preview
          ..angle = angle
          ..clamped = clamped;
        if (angle != null) launcher.aimAngle = angle;
      },
    );
    await world.addAll([
      RopeRenderer(rope)..priority = kLayerRope,
      preview..priority = kLayerRope,
      hook..priority = kLayerRope,
      input,
    ]);
  }
}

/// Hold to reel (debug HUD). Lives in the viewport, above the play field.
class _ReelButton extends PositionComponent with TapCallbacks {
  _ReelButton({required this.onChanged})
    : super(position: Vector2(8.2, 0.4), size: Vector2(1.4, 0.9));

  final void Function(bool on) onChanged;
  bool _down = false;

  static final Paint _up = Paint()..color = const Color(0xFF3A6B5A);
  static final Paint _held = Paint()..color = const Color(0xFF6FBF9A);

  static final TextPaint _label = TextPaint(
    style: const TextStyle(
      fontSize: 0.32,
      fontWeight: FontWeight.bold,
      color: Color(0xFFE8F5EF),
    ),
  );

  @override
  void onTapDown(TapDownEvent event) {
    _down = true;
    onChanged(true);
  }

  @override
  void onTapUp(TapUpEvent event) => _release();

  @override
  void onTapCancel(TapCancelEvent event) => _release();

  void _release() {
    if (!_down) return;
    _down = false;
    onChanged(false);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(0.2)),
      _down ? _held : _up,
    );
    _label.render(canvas, 'REEL', size / 2, anchor: Anchor.center);
  }
}
