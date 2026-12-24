import 'dart:developer' as developer;
import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/foundation.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/feedback/juice.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/payload_art.dart';
import 'package:hook_it/game/render/render_math.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:hook_it/simulation/entity_ref.dart';

/// Draws a payload body with its atlas sprites (docs/14-art-pipeline.md §3,
/// ADR-0015).
///
/// Visual only: it reads the body's transform and casts a read-only ray for
/// the shadow, and never changes a body. The sprites come from the game's
/// [AtlasProvider] in `onLoad`. Without an atlas, or without frames for
/// [kind], the placeholder collider drawing of [BodyComponent] is kept.
///
/// The body is drawn from an interpolated pose: two snapshots are taken in
/// `update` when the tick changes, and [snapshotBlend] picks the point
/// between them from the [LevelWorld] tick clock.
mixin PayloadArtRendering on BodyComponent {
  /// The payload kind whose frames to draw.
  PayloadKind get kind;

  /// The reference on this payload's shapes; the shadow ray skips them.
  EntityRef get ref;

  /// How the picture is squashed by the last hit.
  ImpactSquash get squash;

  /// The resolved sprites, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas in `onLoad`; tests may set it directly.
  PayloadArt? art;

  static final Set<PayloadKind> _warned = {};

  final Vector2 _prevPos = Vector2.zero();
  final Vector2 _currPos = Vector2.zero();
  double _prevAngle = 0;
  double _currAngle = 0;
  int _prevTick = -1;
  int _currTick = -1;

  final Vector2 _drawPos = Vector2.zero();
  final Vector2 _shadowPoint = Vector2.zero();
  bool _hasShadow = false;
  double _shadowOpacity = 0;

  static final QueryFilter _shadowFilter = QueryFilter(
    categoryBits: kQueryCategoryBits,
    maskBits: kCategorySolid | kCategoryMechanism | kCategoryPayload,
  );

  bool _resolved = false;

  /// Whether the sprites are settled: [art] is set, or the atlas finished
  /// loading (or there is none) and the placeholder is used.
  bool get artResolved => _resolved;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _resolveArt();
  }

  /// Picks [art] from the game's atlas once it is no longer loading.
  void _resolveArt() {
    if (_resolved) return;
    final Object g = game;
    if (art == null && g is AtlasProvider && g.atlasPending) return;
    _resolved = true;
    art ??= PayloadArt.resolve(g is AtlasProvider ? g.atlas : null, kind);
    if (art == null && kDebugMode && _warned.add(kind)) {
      developer.log(
        'No atlas sprites for ${kind.name}; drawing the placeholder.',
        name: 'hook_it.render',
      );
    }
    if (art != null && body.isValid) _snapshot();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _resolveArt();
    if (art == null || !body.isValid) return;
    _snapshot();
    _castShadow();
  }

  void _snapshot() {
    final w = world;
    final tick = w is LevelWorld ? w.clock.tick : _currTick + 1;
    if (tick == _currTick) return;
    final p = body.position;
    final a = body.angle;
    if (_currTick < 0) {
      _prevPos.setFrom(p);
      _prevAngle = a;
      _prevTick = tick;
    } else {
      _prevPos.setFrom(_currPos);
      _prevAngle = _currAngle;
      _prevTick = _currTick;
    }
    _currPos.setFrom(p);
    _currAngle = a;
    _currTick = tick;
  }

  /// Where to draw the payload now: its body's pose, interpolated between
  /// the last two ticks. The body must be valid when nothing was snapshot.
  ({double x, double y, double angle}) get visualPose {
    if (_currTick < 0) {
      final p = body.position;
      return (x: p.x, y: p.y, angle: body.angle);
    }
    final w = world;
    final t = w is LevelWorld
        ? snapshotBlend(
            prevTick: _prevTick,
            currTick: _currTick,
            clockTick: w.clock.tick,
            alpha: w.clock.alpha,
          )
        : 1.0;
    return (
      x: _prevPos.x + (_currPos.x - _prevPos.x) * t,
      y: _prevPos.y + (_currPos.y - _prevPos.y) * t,
      angle: _prevAngle + shortestAngleDelta(_prevAngle, _currAngle) * t,
    );
  }

  void _castShadow() {
    final from = _currPos;
    var best = double.infinity;
    Vector2? point;
    for (final hit in world.castRayAll(
      from,
      Vector2(0, kShadowMaxDrop),
      filter: _shadowFilter,
    )) {
      if (entityRefOf(hit.shape) == ref) continue;
      if (hit.fraction < best) {
        best = hit.fraction;
        point = hit.point;
      }
    }
    _hasShadow = point != null;
    if (point != null) {
      _shadowPoint.setFrom(point);
      _shadowOpacity = kShadowMaxOpacity * (1 - best);
    }
  }

  @override
  void renderTree(Canvas canvas) {
    // Nothing until the atlas settles, so placeholders never flash.
    if (!_resolved) return;
    // The rules destroy a lost payload's body in postStep and Flame removes
    // the component only on the next update: skip that one frame.
    if (isLoaded && !body.isValid) return;
    final a = art;
    if (a == null || _currTick < 0) {
      super.renderTree(canvas);
      return;
    }
    if (Scene3dHost.isOn(this)) return;
    final pose = visualPose;
    _drawPos.setValues(pose.x, pose.y);
    final squashed = squash.isActive;
    if (squashed) {
      canvas
        ..save()
        ..translate(pose.x, pose.y)
        ..rotate(squash.angle)
        ..scale(squash.along, squash.across)
        ..rotate(-squash.angle)
        ..translate(-pose.x, -pose.y);
    }
    a.render(
      canvas,
      position: _drawPos,
      angle: pose.angle,
      shadowAt: _hasShadow ? _shadowPoint : null,
      shadowOpacity: _shadowOpacity,
    );
    if (squashed) canvas.restore();
  }
}
