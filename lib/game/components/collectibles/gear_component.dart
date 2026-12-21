import 'dart:async';
import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/render_layers.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/fx/fx_probe.dart';
import 'package:hook_it/game/fx/gear_pop_effect.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/prebuilt_body.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/game/render/sprite_art.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:material_ui/material_ui.dart';

/// An optional collectible (docs/05-level-format-spec.md §3.9).
///
/// A static sensor circle of [kGearRadius] in [kCategoryCollectible]; any
/// payload overlapping it collects it. It draws the rendered golden cog
/// ([frameName]) spinning at [kGearSpinRadPerSecond] when the atlas has it,
/// otherwise its collider circle. The spin is cosmetic.
///
/// When it is collected the rules destroy its body and remove it on that
/// tick, as before; on its way out it leaves a [GearPopEffect] in its
/// place (a swell, fade and sparkles), which is cosmetic only. No pop is
/// left when the whole level is torn down.
class GearComponent extends LevelBodyComponent with SceneArtRendering {
  /// Creates the gear of [def].
  GearComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFFE8C547));

  /// The level-file definition.
  final GearDef def;

  /// The entity id from the level file.
  EntityId get id => def.id;

  /// Atlas name of the gear sprite.
  static const String frameName = 'common_collectible_gear';

  /// The cog sprite, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  SpriteArt? art;

  /// The cosmetic spin of the sprite, in radians (0 to 2π).
  double spin = 0;

  @override
  void resolveArt(HookItAtlas? atlas) =>
      art ??= SpriteArt.resolve(atlas, frameName);

  @override
  void update(double dt) {
    super.update(dt);
    spin = (spin + dt * kGearSpinRadPerSecond) % (2 * math.pi);
  }

  @override
  void renderTree(Canvas canvas) {
    // The rules destroy a collected gear's body in the tick's postStep and
    // Flame removes the component at the start of the next update, so one
    // frame would draw it from a dead body. Its pop takes over instead.
    if (isLoaded && !body.isValid) return;
    super.renderTree(canvas);
  }

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
    } else {
      a.render(canvas, angle: spin);
    }
  }

  @override
  void onRemove() {
    final p = parent;
    // A collected gear leaves while its world stays; on a reset or
    // teardown the world itself is going, so no pop.
    if (p != null && p.isMounted && !p.isRemoving && artResolved) {
      unawaited(
        p.addAll([
          GearPopEffect(
            position: def.position.vector,
            art: art,
            spin: spin,
            placeholderColor: paint.color,
            reduceMotion: FxProbe.reduceMotion(this),
          )..priority = kLayerEffect,
        ]),
      );
    }
    super.onRemove();
  }

  /// The reference stored as the body and shape `userData`.
  EntityRef get ref => EntityRef(EntityKind.gear, def.id);

  @override
  Body buildBody() =>
      world.createBody(BodyDef(position: def.position.vector, userData: ref))
        ..createShape(
          Circle(radius: kGearRadius),
          ShapeDef(
            isSensor: true,
            enableSensorEvents: true,
            filter: Filter(
              categoryBits: kCategoryCollectible,
              maskBits: kMaskCollectible,
            ),
            userData: ref,
          ),
        );
}
