import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/core/constants/render_layers.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/game/coach/coach.dart';
import 'package:hook_it/game/coach/coach_overlay.dart';
import 'package:hook_it/game/components/hook/aim_preview.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';
import 'package:hook_it/game/components/launcher/hookie_sprite.dart';
import 'package:hook_it/game/feedback/feedback_director.dart';
import 'package:hook_it/game/feedback/juice.dart';
import 'package:hook_it/game/input/input_router.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/level_factory.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:hook_it/game/render/theme_atlas.dart';
import 'package:hook_it/game/render/theme_background.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/game/tick_rules.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/win_status.dart';
import 'package:material_ui/material_ui.dart';

/// The Flame game for one level (docs/03-low-level-design.md §2.1).
///
/// Builds the level with `LevelFactory` in a `LevelWorld`, runs it with
/// [SimulationRules] and draws it through a camera fitted to the level's
/// `world` size (1 world unit = 1 metre, letterboxed; ADR-0005). The
/// `InputRouter` turns gestures into tick-stamped commands; the reel, reset
/// and hint come from the controller.
///
/// Every attempt gets a fresh `LevelWorld` with its own native Box2D world
/// ([resetLevel]); the old one is destroyed once Flame has removed it. Call
/// [destroy] when the game is gone for good.
class HookItGame extends Forge2DGame<LevelWorld>
    with HasCommonAtlas, HasThemeAtlas
    implements Scene3dHost {
  /// Creates the game for [level]; events go to [onEvent].
  ///
  /// [presentation] holds the player's visual choices at creation; the
  /// controller replaces it when they change.
  HookItGame({
    required this.level,
    this.onEvent,
    this.presentation = const GamePresentation(),
    this.guided = false,
    this.feedback,
    WorldTheme? theme,
  }) : _awaitingStart = guided,
       theme =
           theme ??
           resolveWorldTheme(levelId: level.id, worldId: level.worldId),
       super(
         world: LevelWorld(),
         metersToPixels: 1,
         camera: CameraComponent.withFixedResolution(
           width: level.world.width,
           height: level.world.height,
         ),
       );

  /// The level being played.
  final LevelDefinition level;

  /// The player's visual choices (art tier, reduce motion, left-hand mode,
  /// cosmetics).
  ///
  /// Visual-only: physics, rules and input never read it, so replays do
  /// not depend on it. The art tier is used once, when the atlas loads;
  /// later changes apply from the next level. Every effect must check
  /// [GamePresentation.reduceMotion].
  GamePresentation presentation;

  /// Whether a 3D scene behind this game draws the bodies (ADR-0022). Set it
  /// before the game is mounted.
  @override
  bool scene3d = false;

  /// Whether a player is being guided: the first attempt waits for a touch
  /// before its clock starts, and a [Coach] shows tutorial steps and nudges.
  /// Off for tests and replays.
  final bool guided;

  /// Where sounds and vibrations go. Without it (tests, replays) there is no
  /// sound, shake, hit-stop or squash either.
  final FeedbackSink? feedback;

  /// Shakes the picture. The app moves both the 2D and the 3D view by it, so
  /// they stay aligned with each other and with touches.
  final ScreenShake shake = ScreenShake();

  /// Told after every frame, for the app to follow [shake].
  final ValueNotifier<Offset> shakeOffset = ValueNotifier(Offset.zero);

  /// Freezes the clock for a few frames after a hard hit.
  final HitStop hitStop = HitStop();

  FeedbackDirector? _director;

  /// Whether the level still waits for the player's first touch.
  bool get isAwaitingStart => _awaitingStart;
  bool _awaitingStart;

  /// The coach of the current attempt; `null` when not [guided] or while the
  /// recorded solution plays.
  Coach? coach;

  /// Receives every event of every attempt.
  final GameEventListener? onEvent;

  /// The entities of the current attempt.
  late LevelEntities entities;

  /// The rules of the current attempt.
  late SimulationRules rules;

  /// The aim line of the current attempt.
  late AimPreview aimPreview;

  /// The rope of the current attempt.
  late RopeRenderer ropeRenderer;

  /// The gesture router of the current attempt.
  late InputRouter input;

  final Set<LevelWorld> _retired = {};
  bool _built = false;
  bool _destroyed = false;
  double _hintSeconds = 0;

  /// Whether the level has been built (after `onLoad`).
  bool get isBuilt => _built;

  /// Whether [destroy] has been called.
  bool get isDestroyed => _destroyed;

  /// The tick about to run.
  int get tick => world.clock.tick;

  @override
  Color backgroundColor() =>
      scene3d ? const Color(0x00000000) : theme.letterboxColor;

  /// The look of the level's world (background, world atlas); visual only.
  ///
  /// Given by the app from the manifest, so a new world gets its theme
  /// without a code change; otherwise picked from the world's id.
  final WorldTheme theme;

  @override
  String? get themeAtlasName => theme.atlas;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..position = Vector2.zero();
    unawaited(
      loadAtlasOnce(
        Vector2(level.world.width, level.world.height),
        images,
        ramMb: presentation.deviceRamMb,
        tier: presentation.artTier,
      ),
    );
    _build(world);
  }

  @override
  void update(double dt) {
    if (_destroyed) return;
    if (_built && !_awaitingStart) coach?.update(dt);
    hitStop.update(dt);
    shake.update(dt);
    shakeOffset.value = shake.offset;
    super.update(dt);
    if (!_built) return;
    rules.hook.alpha = world.clock.alpha;
    if (_hintSeconds > 0) {
      _hintSeconds -= dt;
      if (_hintSeconds <= 0 && !input.isAiming) aimPreview.angle = null;
    }
    _autoResetAfterFail();
  }

  @override
  void render(Canvas canvas) {
    if (_destroyed) return;
    super.render(canvas);
  }

  /// Queues [command] for its tick (from the controller or a replay).
  bool enqueue(GameCommand command) {
    if (!_built) return false;
    coach?.onInput();
    return rules.enqueue(command);
  }

  /// Starts the clock of a level that waits for the player.
  void begin() {
    if (!_awaitingStart) return;
    _awaitingStart = false;
    onEvent?.call(const LevelStarted());
  }

  /// Stops coaching this attempt (the recorded solution is about to play).
  void dismissCoach() {
    begin();
    coach = null;
    onEvent?.call(const CoachChanged(null));
  }

  bool _holdBefore(int tick) =>
      _awaitingStart || hitStop.isHolding || (coach?.holdsAt(tick) ?? false);

  /// A shot or release from the play field.
  void _onGesture(GameCommand command) {
    if (command is FireCommand) {
      final target = rules.sweep
          .trace(entities.launcher.pivot, command.angleRad)
          .snapTarget;
      if (!(coach?.accepts(target) ?? true)) return;
      coach?.onFired();
    }
    begin();
    enqueue(command);
  }

  /// Shows the aim line at [angleRad] for [kHintDisplaySeconds].
  void showAimHint(double angleRad) {
    if (!_built) return;
    aimPreview
      ..angle = angleRad
      ..clamped = false;
    _hintSeconds = kHintDisplaySeconds;
  }

  /// Tears the level down and rebuilds it from [level] at tick 0, in a
  /// fresh native world (docs/03-low-level-design.md §2.11), then emits
  /// `LevelReset`.
  Future<void> resetLevel() async {
    if (!_built || _destroyed) return;
    // Only the first attempt waits: a retry starts at once.
    begin();
    _retireLater(world);
    final fresh = LevelWorld();
    world = fresh;
    _hintSeconds = 0;
    _build(fresh);
    onEvent?.call(const LevelReset());
  }

  /// Stops the game for good and frees every native world it created.
  ///
  /// The game stops at once; the native worlds are freed after the
  /// components that are still loading (they load in microtasks after a
  /// rebuild) have attached their prebuilt bodies.
  Future<void> destroy() async {
    if (_destroyed) return;
    _destroyed = true;
    pauseEngine();
    await Future<void>.delayed(Duration.zero);
    _retired.toList().forEach(_retire);
    world.destroyPhysics();
  }

  /// Stops [old] stepping and destroys its native world once Flame has
  /// removed it from the tree.
  void _retireLater(LevelWorld old) {
    _retired.add(old);
    old
      ..rules = const NoTickRules()
      ..debugTicksPerFrame = 0;
    unawaited(old.removed.then((_) => _retire(old)));
  }

  void _retire(LevelWorld old) {
    if (_retired.remove(old)) old.destroyPhysics();
  }

  void _autoResetAfterFail() {
    final endTick = rules.endTick;
    if (rules.status is! Failed || endTick == null) return;
    final waited = world.clock.tick - endTick;
    if (waited >= (kAutoResetDelay * kTicksPerSecond).round()) {
      unawaited(resetLevel());
    }
  }

  /// Paints the launcher and the hook as equipped, adds Hookie to the 2D
  /// picture and returns the rope's colours.
  List<Color> _wear(LevelWorld target) {
    // Tests and replays keep the plain look.
    if (!guided) return const [];
    final loadout = presentation.loadout;
    entities.launcher.skin = cosmeticItem(
      CosmeticSlot.launcher,
      loadout.launcher,
    ).colors.firstOrNull;
    final hook = cosmeticItem(CosmeticSlot.hook, loadout.hook).colors;
    if (hook.isNotEmpty) rules.hook.color = hook.first;
    if (!scene3d) {
      unawaited(
        target.addAll([
          HookieSprite(launcher: entities.launcher, outfit: loadout.outfit)
            ..priority = kLayerLauncher - 1,
        ]),
      );
    }
    return cosmeticItem(CosmeticSlot.rope, loadout.rope).colors;
  }

  void _build(LevelWorld target) {
    entities = const LevelFactory().build(level, target);
    rules = SimulationRules(
      entities: entities,
      world: target,
      onEvent: onEvent,
    );
    target.rules = rules;

    final launcher = entities.launcher;
    final pivot = launcher.pivot;
    final rope = rules.ropeRules;
    aimPreview = AimPreview(
      sweep: rules.sweep,
      origin: pivot,
      ropeState: () => rope.state,
    );
    input = InputRouter(
      enqueue: _onGesture,
      onTouch: () {
        coach?.onInput();
        begin();
      },
      currentTick: () => target.clock.tick,
      isAttached: () => rope.state.isAttached,
      canAim: () =>
          rules.status is InProgress &&
          rope.state.phase != RopePhase.firing &&
          rope.state.phase != RopePhase.retargeting,
      launcherPivot: pivot,
      minAngle: launcher.minAngle,
      maxAngle: launcher.maxAngle,
      size: Vector2(level.world.width, level.world.height),
      onAim: (angle, {required clamped}) {
        _hintSeconds = 0;
        aimPreview
          ..angle = angle
          ..clamped = clamped;
        _director?.aimAt(angle == null ? null : aimPreview.trace?.snapTarget);
        if (angle == null) return;
        begin();
        launcher.aimAngle = angle;
        onEvent?.call(
          AimChanged(angle, snapTarget: aimPreview.trace?.snapTarget?.id),
        );
      },
    );
    if (guided || feedback != null) target.holdBefore = _holdBefore;
    final sink = feedback;
    final director = _director = sink == null
        ? null
        : FeedbackDirector(
            rules: rules,
            sink: sink,
            shake: shake,
            hitStop: hitStop,
            presentation: () => presentation,
          );
    if (guided) {
      coach = Coach(
        steps: level.tutorial?.steps ?? const [],
        entities: entities,
        rules: rules,
        isAiming: () => input.isAiming,
        onTip: (tip) => onEvent?.call(CoachChanged(tip)),
      );
    }
    // Not awaited: a fresh world mounts on the next game update.
    unawaited(
      target.addAll([
        ?director,
        ropeRenderer = RopeRenderer(rules.rope, colors: _wear(target))
          ..priority = kLayerRope,
        aimPreview..priority = kLayerRope,
        rules.hook..priority = kLayerRope,
        input,
        if (guided)
          CoachOverlay(
            entities: entities,
            tip: () => _awaitingStart ? null : coach?.tip,
            isAiming: () => input.isAiming,
            reduceMotion: () => presentation.reduceMotion,
            showGoal: () => rules.status is InProgress && rules.moves == 0,
          )..priority = kLayerRope,
        if (theme.hasBackground && !scene3d)
          ThemeBackground(
            theme: theme,
            levelSize: Vector2(level.world.width, level.world.height),
            reduceMotion: () => presentation.reduceMotion,
          ),
      ]),
    );
    _built = true;
  }
}
