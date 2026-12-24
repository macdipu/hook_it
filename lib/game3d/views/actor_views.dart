/// 3D views of what the player handles: launcher, rope, payloads, targets,
/// anchors and gears.
library;

import 'dart:math' as math;

import 'package:flame_3d/core.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/game/components/anchors/anchor_component.dart';
import 'package:hook_it/game/components/collectibles/gear_component.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/rope_renderer.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/components/targets/target_component.dart';
import 'package:hook_it/game/render/game_loadout.dart';
import 'package:hook_it/game3d/mesh_builder.dart';
import 'package:hook_it/game3d/scene_assets.dart';
import 'package:hook_it/game3d/scene_constants.dart';
import 'package:hook_it/game3d/scene_node.dart';
import 'package:hook_it/game3d/views/entity_view.dart';
import 'package:hook_it/simulation/win_status.dart';

/// Model file of each payload kind.
const Map<PayloadKind, String> kPayloadModels = {
  PayloadKind.rubberBall: 'rubber_ball',
  PayloadKind.ironBall: 'iron_ball',
  PayloadKind.woodBox: 'wood_box',
  PayloadKind.balloon: 'balloon',
  PayloadKind.boomBarrel: 'boom_barrel',
  PayloadKind.iceBlock: 'ice_block',
};

/// Paints [node] with a hook or launcher [skin]; the free one changes
/// nothing. The tint multiplies the model's own colours, so it is lifted a
/// little to keep the metal bright.
void wearSkin(SceneNode node, CosmeticItem skin) {
  final c = skin.colors.firstOrNull;
  if (c == null) return;
  node
    ..tint.setValues(
      c.r * kSceneSkinLift,
      c.g * kSceneSkinLift,
      c.b * kSceneSkinLift,
      1,
    )
    ..emission = skin.glow;
}

/// A payload; pulses while the player has not made a move yet.
class PayloadView extends EntityView {
  /// Creates the view of [component].
  PayloadView(this.component, SceneKit kit, {required this.beckons})
    : _node = kit[kPayloadModels[component.kind]!].node() {
    // Dark iron would vanish against the dark rooms.
    if (component.kind == PayloadKind.ironBall) {
      _node.tint.setValues(1.9, 2, 2.2, 1);
    }
  }

  /// The payload.
  final PayloadComponent component;

  /// Whether to pulse to say "grab me".
  final bool Function() beckons;

  final SceneNode _node;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final pose = component.visualPose;
    final squash = component.squash;
    if (squash.isActive) {
      // Flattened along the hit, whichever way the body is turned. The scene
      // turns the other way round (y up).
      final turn = pose.angle - squash.angle;
      _node.place(
        pose.x,
        pose.y,
        angle: pose.angle,
        local: Matrix4.rotationZ(turn)
          ..scaleByDouble(squash.along, squash.across, squash.across, 1)
          ..rotateZ(-turn),
      );
    } else {
      _node.place(pose.x, pose.y, angle: pose.angle);
    }
    final pulse = beckons() ? 0.10 + 0.10 * math.sin(frame.seconds * 5) : 0.0;
    _node.flash.setValues(1, 0.95, 0.7, pulse);
  }
}

/// A basket, pad or pipe.
class TargetView extends EntityView {
  /// Creates the view of [component].
  TargetView(this.component, SceneKit kit)
    : _node = kit['target_${component.def.kind.name}'].node(),
      _fit = kit['target_${component.def.kind.name}'].fit(
        component.def.size.x,
        component.def.size.y,
      );

  /// The target.
  final TargetComponent component;

  final SceneNode _node;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    _node
      // Behind the payloads, so a delivered one is seen in front.
      ..place(p.x, p.y, angle: component.body.angle, z: -0.5, local: _fit)
      ..emission = 0.10 + 0.08 * math.sin(frame.seconds * 3);
  }
}

/// A brass ring to swing from.
class AnchorView extends EntityView {
  /// Creates the view of [component].
  AnchorView(this.component, SceneKit kit) : _ring = kit['anchor_ring'].node();

  /// The anchor.
  final AnchorComponent component;

  final SceneNode _ring;

  @override
  late final List<SceneNode> nodes = [_ring];

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    final glow = component.glow.brightness(reduceMotion: frame.reduceMotion);
    final s = 1.7 + 0.35 * glow;
    _ring
      ..place(
        p.x,
        p.y,
        angle: component.spin.angle,
        z: -0.05,
        sx: s,
        sy: s,
        sz: s,
      )
      ..flash.setValues(1, 0.85, 0.45, 0.35 * glow);
  }
}

/// A collectible gear, turning like a coin.
class GearView extends EntityView {
  /// Creates the view of [component].
  GearView(this.component, SceneKit kit) : _node = kit['gear_cog'].node();

  /// The gear.
  final GearComponent component;

  final SceneNode _node;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    final t = frame.reduceMotion ? 0.35 : frame.seconds;
    final bob = frame.reduceMotion ? 0.0 : math.sin(t * 2.2) * 0.05;
    _node
      ..place(
        p.x,
        p.y + bob,
        local: Matrix4.rotationY(t * kSceneGearSpin)
          ..scaleByDouble(1.1, 1.1, 1.6, 1),
      )
      ..emission = 0.25;
  }
}

/// The launcher with Hookie sitting on it.
class LauncherView extends EntityView {
  /// Creates the view of [component]; [status] drives Hookie's mood.
  /// Its paint and Hookie's outfit come from [loadout].
  LauncherView(
    this.component,
    SceneKit kit, {
    required this.status,
    GameLoadout loadout = const GameLoadout(),
  }) : _hat = kit.models[loadout.outfit]?.node(),
       _base = kit['launcher_base'].node(),
       _turret = kit['launcher_turret'].node(),
       _hookie = kit['hookie'].node() {
    final skin = cosmeticItem(CosmeticSlot.launcher, loadout.launcher);
    for (final node in [_base, _turret]) {
      wearSkin(node, skin);
    }
  }

  /// The launcher.
  final LauncherComponent component;

  /// The state of the attempt.
  final WinStatus Function() status;

  final SceneNode _base;
  final SceneNode _turret;
  final SceneNode _hookie;
  final SceneNode? _hat;
  double _look = 0;
  double _mood = 0;

  @override
  late final List<SceneNode> nodes = [_base, _turret, _hookie, ?_hat];

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.pivot;
    final aim = component.aimAngle;
    final shift = component.recoilShift;
    _base.place(p.x, p.y, z: -0.25);
    _turret.place(p.x + shift.dx, p.y + shift.dy, angle: aim, z: 0.1);

    final t = frame.seconds;
    final result = status();
    final target = switch (result) {
      Won() => 1.0,
      Failed() => -1.0,
      InProgress() => 0.0,
    };
    final follow = math.min(1, frame.dt * 8).toDouble();
    _mood += (target - _mood) * follow;
    _look += (math.cos(aim) * 0.75 - _look) * follow;
    final still = frame.reduceMotion;
    final hop = still
        ? 0.0
        : math.max(0, _mood) * math.sin(t * 11).abs() * 0.28;
    final breathe = still ? 0.0 : math.sin(t * 2.6) * 0.02;
    final squash = 1 + breathe - math.max(0, -_mood) * 0.18;
    _hookie.place(
      p.x,
      p.y - 0.62 - hop,
      angle: still ? 0 : _mood * math.sin(t * 11) * 0.12 + shift.dx * 0.8,
      z: -0.1,
      local: Matrix4.rotationY(_look)
        ..rotateX(math.sin(aim) * 0.3 + math.max(0, -_mood) * 0.35)
        ..scaleByDouble(1.05 / squash, 1.05 * squash, 1.05, 1),
    );
    // Hats are modelled in Hookie's own frame.
    _hat?.matrix.setFrom(_hookie.matrix);
  }
}

/// The rope and the grappling hook on its end.
class RopeView extends EntityView {
  /// Creates the view of [rope] and [hook], fired from [launcher].
  RopeView({
    required this.rope,
    required this.hook,
    required this.launcher,
    required this.payloadRadius,
    required SceneKit kit,
    GameLoadout loadout = const GameLoadout(),
  }) : _claw = kit['hook'].node(),
       _links = [
         for (var i = 0; i < kRopeVisualSegments - 1; i++)
           SceneNode(MeshBuilder.cylinder(), texture: SceneAssets.matt),
       ] {
    wearSkin(_claw, cosmeticItem(CosmeticSlot.hook, loadout.hook));
    final skin = cosmeticItem(CosmeticSlot.rope, loadout.rope);
    for (final (i, link) in _links.indexed) {
      // Alternating colours, so the rope reads as twisted and its motion is
      // visible.
      final c = skin.colors[i % skin.colors.length];
      link
        ..tint.setValues(c.r, c.g, c.b, 1)
        ..emission = skin.glow;
    }
  }

  /// The hanging rope's points.
  final RopeRenderer rope;

  /// The hook in flight.
  final HookProjectile hook;

  /// Where the rope starts.
  final LauncherComponent launcher;

  /// How far from the rope's end the claw grips.
  final double Function() payloadRadius;

  final SceneNode _claw;
  final List<SceneNode> _links;

  @override
  late final List<SceneNode> nodes = [..._links, _claw];

  @override
  bool get isGone => false;

  @override
  void sync(SceneFrame frame) {
    for (final link in _links) {
      link.visible = false;
    }
    final points = rope.points;
    final aim = launcher.aimAngle;
    if (hook.isActive) {
      final tip = hook.visualPosition;
      final from = hook.origin;
      _link(_links.first, from.x, from.y, tip.x, tip.y);
      final d = tip - from;
      _clawAt(tip.x, tip.y, d.length2 > 0 ? math.atan2(d.y, d.x) : aim);
      if (points.length < 2) return;
    }
    if (points.length < 2) {
      // Loaded in the muzzle.
      final p = launcher.pivot;
      final d = kLauncherMuzzleDistance - 0.18 - launcher.recoil.offset;
      _clawAt(p.x + math.cos(aim) * d, p.y + math.sin(aim) * d, aim);
      return;
    }
    final offset = hook.isActive ? 1 : 0;
    for (var i = 0; i + 1 < points.length && i + offset < _links.length; i++) {
      final a = points[i];
      final b = points[i + 1];
      _link(_links[i + offset], a.x, a.y, b.x, b.y);
    }
    if (hook.isActive) return;
    final end = points.last;
    final before = points[points.length - 2];
    final d = end - before;
    final angle = d.length2 > 1e-9 ? math.atan2(d.y, d.x) : math.pi / 2;
    final grip = payloadRadius() + 0.2;
    _clawAt(
      end.x - math.cos(angle) * grip,
      end.y - math.sin(angle) * grip,
      angle,
    );
  }

  void _clawAt(double x, double y, double angle) =>
      _claw.place(x, y, angle: angle, z: 0.12, sx: 0.95, sy: 0.95, sz: 0.95);

  void _link(SceneNode node, double ax, double ay, double bx, double by) {
    final dx = bx - ax;
    final dy = by - ay;
    final length = math.sqrt(dx * dx + dy * dy);
    node.visible = length > 1e-4;
    if (!node.visible) return;
    node.place(
      ax,
      ay,
      angle: math.atan2(dy, dx),
      z: 0.06,
      // A little overlap hides the joints.
      sx: length + 0.02,
      sy: kSceneRopeRadius,
      sz: kSceneRopeRadius,
    );
  }
}
