import 'dart:math' as math;
import 'dart:ui' show Canvas, Color;

import 'package:flame_3d/camera.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/game/hook_it_game.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game3d/mesh_builder.dart';
import 'package:hook_it/game3d/scene_assets.dart';
import 'package:hook_it/game3d/scene_camera.dart';
import 'package:hook_it/game3d/scene_constants.dart';
import 'package:hook_it/game3d/scene_lighting.dart';
import 'package:hook_it/game3d/scene_node.dart';
import 'package:hook_it/game3d/scene_renderer.dart';
import 'package:hook_it/game3d/views/actor_views.dart';
import 'package:hook_it/game3d/views/entity_view.dart';
import 'package:hook_it/game3d/views/machine_views.dart';
import 'package:hook_it/game3d/views/solid_views.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/level_definition.dart';
import 'package:hook_it/simulation/win_status.dart';

/// The real-time 3D picture of a level (ADR-0022).
///
/// Drawn in its own `GameWidget` under the [level2d] game, which keeps the
/// physics, the input and the flat overlays (aim line, markers, sparks) and
/// draws no bodies while this scene is on. It only reads the 2D game: the
/// simulation does not know it exists, so replays are unaffected.
class LevelSceneGame extends FlameGame3D<World3D, SceneCamera> {
  LevelSceneGame._(this.level2d, this._kit, this._tiles, Texture backdrop)
    : _renderer = SceneRenderer(SceneLighting.of(level2d.theme)),
      super(
        world: World3D(),
        camera: SceneCamera(
          levelWidth: level2d.level.world.width,
          levelHeight: level2d.level.world.height,
        ),
      ) {
    final size = level2d.level.world;
    final light = _renderer.lighting.backdropLight;
    _renderer.backdrop.add(
      SceneNode(
        MeshBuilder.picture(kSceneBackdropWidth, kSceneBackdropHeight),
        texture: backdrop,
        shading: SceneShading.unlit,
        tint: Vector4(light, light, light, 1),
      )..place(size.width / 2, size.height / 2, z: kSceneBackdropDepth),
    );
  }

  /// Loads what [level2d]'s level needs and creates its scene.
  static Future<LevelSceneGame> open(HookItGame level2d) async {
    final outfit = cosmeticItem(
      CosmeticSlot.outfit,
      level2d.presentation.loadout.outfit,
    );
    final names = [..._modelsOf(level2d.level), if (!outfit.isFree) outfit.id];
    final tiles = {
      for (final solid in level2d.level.solids)
        tileNameFor(solid.material, level2d.theme),
    }.toList();
    final models = Future.wait(names.map(SceneAssets.model));
    final textures = Future.wait(tiles.map(SceneAssets.tile));
    final backdrop = SceneAssets.backdrop(level2d.theme.name);
    return LevelSceneGame._(
      level2d,
      SceneKit(Map.fromIterables(names, await models)),
      Map.fromIterables(tiles, await textures),
      await backdrop,
    );
  }

  static Set<String> _modelsOf(LevelDefinition level) => {
    'launcher_base',
    'launcher_turret',
    'hookie',
    'hook',
    if (level.anchors.isNotEmpty) 'anchor_ring',
    if (level.gears.isNotEmpty) 'gear_cog',
    for (final p in level.payloads) kPayloadModels[p.kind]!,
    for (final t in level.targets) 'target_${t.kind.name}',
    for (final m in level.mechanisms) ...machineModels(m),
    if (level.hazards.any((h) => h is SawDef)) 'saw',
  };

  /// The game being drawn.
  final HookItGame level2d;

  final SceneKit _kit;
  final Map<String, Texture> _tiles;
  final SceneRenderer _renderer;
  final List<EntityView> _views = [];
  LevelEntities? _shown;
  double _seconds = 0;
  double _dt = 0;
  double _lean = 0;

  @override
  Color backgroundColor() => level2d.theme.letterboxColor;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await world.add(_renderer);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _dt += dt;
    _seconds += dt;
  }

  @override
  void render(Canvas canvas) {
    // Read the bodies as late as possible, after the 2D game has ticked.
    _sync();
    super.render(canvas);
  }

  void _sync() {
    final game = level2d;
    if (!game.isBuilt || game.isDestroyed) return;
    if (!identical(game.entities, _shown)) _rebuild(game.entities);
    final frame = SceneFrame(
      seconds: _seconds,
      dt: _dt,
      reduceMotion: game.presentation.reduceMotion,
    );
    for (final view in _views) {
      final gone = view.isGone;
      for (final node in view.nodes) {
        node.visible = !gone;
      }
      if (!gone) view.sync(frame);
    }
    _moveEye(frame);
    _lightGoal(game.entities, frame);
    _dt = 0;
  }

  void _rebuild(LevelEntities e) {
    _shown = e;
    final game = level2d;
    final rules = game.rules;
    double heldRadius() {
      final held = rules.ropeRules.state.endB;
      final kind = held == null ? null : e.payloads[held.id]?.kind;
      if (kind == null) return 0.15;
      final spec = kPayloadSpecs[kind]!;
      return spec.shape == PayloadShape.circle
          ? spec.radius
          : math.min(spec.width, spec.height) / 2;
    }

    _views
      ..clear()
      ..addAll([
        for (final solid in e.solids.values)
          if (SolidView.supports(solid.def))
            SolidView(
              solid.def,
              _tiles[tileNameFor(solid.def.material, game.theme)]!,
            ),
        for (final t in e.targets.values) TargetView(t, _kit),
        for (final m in e.mechanisms.values) machineView(m, _kit),
        for (final h in e.hazards.values)
          if (HazardView.supports(h.def)) HazardView(h, _kit),
        for (final a in e.anchors.values) AnchorView(a, _kit),
        for (final g in e.gears.values) GearView(g, _kit),
        for (final p in e.payloads.values)
          PayloadView(
            p,
            _kit,
            beckons: () =>
                rules.moves == 0 &&
                rules.status is InProgress &&
                !rules.ropeRules.state.isAttached,
          ),
        LauncherView(
          e.launcher,
          _kit,
          status: () => rules.status,
          loadout: game.presentation.loadout,
        ),
        RopeView(
          rope: game.ropeRenderer,
          hook: rules.hook,
          launcher: e.launcher,
          payloadRadius: heldRadius,
          kit: _kit,
          loadout: game.presentation.loadout,
        ),
      ]);
    _renderer.nodes
      ..clear()
      ..addAll([for (final v in _views) ...v.nodes]);
  }

  /// Leans the eye towards the aim and drifts it a little, so the depth of
  /// the scene shows. The play plane does not move ([SceneCamera]).
  void _moveEye(SceneFrame frame) {
    final eye = camera.eye;
    if (frame.reduceMotion) {
      eye.setValues(0, kSceneEyeHeight, kSceneEyeDistance);
    } else {
      final aim = level2d.entities.launcher.aimAngle;
      final goal = math.cos(aim) * kSceneEyeLean;
      _lean += (goal - _lean) * math.min(1, frame.dt * kSceneEyeFollow);
      eye.setValues(
        _lean + math.sin(_seconds * 0.35) * kSceneEyeDrift,
        kSceneEyeHeight + math.cos(_seconds * 0.27) * kSceneEyeDrift,
        kSceneEyeDistance,
      );
    }
    final p = camera.scenePosition;
    _renderer.lighting.eye.setValues(p.x, p.y, p.z, 1);
  }

  /// A warm light breathes over the first target, to show the goal.
  void _lightGoal(LevelEntities e, SceneFrame frame) {
    final light = _renderer.lighting;
    final id = e.deliveries.isEmpty ? null : e.deliveries.first.targetId;
    final target = e.targets[id] ?? e.targets.values.firstOrNull;
    if (target == null) return;
    final p = target.def.position;
    final won = level2d.rules.status is Won;
    final pulse = frame.reduceMotion
        ? 0.8
        : 0.75 + 0.25 * math.sin(_seconds * 3);
    final k = won ? 2.6 : 1.5 * pulse;
    light.pointPos.setValues(p.x, -p.y + target.def.size.y * 0.7, 1.2, 3.2);
    light.pointColor.setValues(1.1 * k, 0.8 * k, 0.32 * k, 1);
  }
}
