import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_effect_runner.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/solids/wall_component.dart';
import 'package:hook_it/game/debug/debug_rope_rules.dart';
import 'package:hook_it/game/debug/sandbox_rules.dart';
import 'package:hook_it/game/input/input_router.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:material_ui/material_ui.dart';

/// Physics sandbox (docs/04-physics-spec.md §9). DEBUG_TOOLS only.
///
/// One payload of each kind, a rubber ball swinging on a demo rope, two
/// anchors and the launcher. Drag to aim, lift to fire, tap to release,
/// hold the REEL button to reel in.
///
/// Hard-coded until the level pipeline exists (M3); then it becomes
/// `sandbox.json`.
class SandboxGame extends Forge2DGame<LevelWorld> {
  SandboxGame()
    : super(
        world: LevelWorld(),
        metersToPixels: 1,
        camera: CameraComponent.withFixedResolution(
          width: kDesignWorldWidth,
          height: kDesignWorldHeight,
        ),
      );

  /// The launcher id used by the sandbox.
  static const EntityRef launcherRef = EntityRef(EntityKind.launcher, 'L');

  /// Where the launcher sits, in metres.
  static final Vector2 launcherPivot = Vector2(5, 15.6);

  /// The player's rope (null until loaded).
  late RopeController rope;

  /// The hook projectile.
  late HookProjectile hook;

  /// The debug rope rules.
  late DebugRopeRules ropeRules;

  /// The debug tick rules wiring commands to the rope.
  late SandboxRules rules;

  /// The gesture router.
  late InputRouter input;

  /// The demo rope the swinging ball hangs from.
  late RopeController demoRope;

  final Map<EntityRef, Body> _bodies = {};

  @override
  Color backgroundColor() => const Color(0xFF1E2A2A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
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
    demoRope.detach();
    world
      ..removeAll(world.children)
      ..clock.reset();
    await _build();
  }

  Future<void> _build() async {
    const w = kDesignWorldWidth;
    const h = kDesignWorldHeight;
    final physics = world.physicsWorld;
    final walls = [
      WallComponent(position: Vector2(w / 2, h - 0.3), size: Vector2(w, 0.6)),
      WallComponent(position: Vector2(0.15, h / 2), size: Vector2(0.3, h)),
      WallComponent(position: Vector2(w - 0.15, h / 2), size: Vector2(0.3, h)),
      WallComponent(
        position: Vector2(6.5, 11),
        size: Vector2(3.5, 0.3),
        initialAngle: -0.2,
      ),
    ];
    final payloads = [
      for (final (i, kind) in PayloadKind.values.indexed)
        PayloadComponent(
          id: 'p${i + 1}',
          kind: kind,
          position: Vector2(1.2 + i * 1.4, 13),
        ),
    ];
    final demoAnchor = AnchorComponent(id: 'a1', position: Vector2(3, 3));
    final anchor = AnchorComponent(id: 'a2', position: Vector2(5, 7.5));
    final swinging = PayloadComponent(
      id: 'swing',
      kind: PayloadKind.rubberBall,
      position: Vector2(7, 3),
    );
    final launcher = LauncherComponent(
      id: launcherRef.id,
      position: launcherPivot,
    );
    await world.addAll([
      ...walls,
      ...payloads,
      demoAnchor,
      anchor,
      swinging,
      launcher,
    ]);

    _bodies.clear();
    for (final p in [...payloads, swinging]) {
      final ref = EntityRef(EntityKind.payload, p.id);
      p.body.userData = ref;
      _bodies[ref] = p.body;
    }
    for (final a in [demoAnchor, anchor]) {
      _bodies[a.ref] = a.body;
    }
    _bodies[launcherRef] = launcher.body;

    demoRope = RopeController(physics)..attach(demoAnchor.body, swinging.body);

    final sweep = HookSweep(physics);
    rope = RopeController(physics);
    hook = HookProjectile(sweep);
    ropeRules = DebugRopeRules(launcherRef);
    rules = SandboxRules(
      ropeRules: ropeRules,
      hook: hook,
      rope: rope,
      effects: RopeEffectRunner(
        rope: rope,
        hook: hook,
        launcherPivot: launcherPivot,
        bodyOf: (ref) => _bodies[ref],
      ),
    );
    world.rules = rules;

    final preview = AimPreview(sweep: sweep, origin: launcherPivot);
    input = InputRouter(
      enqueue: rules.enqueue,
      currentTick: () => world.clock.tick,
      isAttached: () => ropeRules.state.isAttached,
      canAim: () =>
          ropeRules.state.phase != RopePhase.firing &&
          ropeRules.state.phase != RopePhase.retargeting,
      launcherPivot: launcherPivot,
      minAngle: launcher.minAngle,
      maxAngle: launcher.maxAngle,
      size: Vector2(w, h),
      onAim: (angle, {required clamped}) {
        preview
          ..angle = angle
          ..clamped = clamped;
        if (angle != null) launcher.aimAngle = angle;
      },
    );
    await world.addAll([
      RopeRenderer(demoRope),
      RopeRenderer(rope),
      preview,
      hook,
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
  }
}
