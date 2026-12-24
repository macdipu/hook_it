/// 3D views of mechanisms and solid hazards.
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flame_3d/core.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/hazards/hazard_component.dart';
import 'package:hook_it/game/components/mechanisms/branch_component.dart';
import 'package:hook_it/game/components/mechanisms/button_component.dart';
import 'package:hook_it/game/components/mechanisms/cog_component.dart';
import 'package:hook_it/game/components/mechanisms/conveyor_component.dart';
import 'package:hook_it/game/components/mechanisms/falling_platform_component.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/components/mechanisms/platform_component.dart';
import 'package:hook_it/game/components/mechanisms/pulley_component.dart';
import 'package:hook_it/game/components/mechanisms/seesaw_component.dart';
import 'package:hook_it/game/components/mechanisms/spring_component.dart';
import 'package:hook_it/game3d/mesh_builder.dart';
import 'package:hook_it/game3d/scene_assets.dart';
import 'package:hook_it/game3d/scene_constants.dart';
import 'package:hook_it/game3d/scene_node.dart';
import 'package:hook_it/game3d/views/entity_view.dart';
import 'package:hook_it/levels/model/entity_defs.dart';

/// The model files the view of [def] needs.
List<String> machineModels(MechanismDef def) => switch (def) {
  LeverDef() => const ['lever_base', 'lever_arm', 'lever_handle'],
  GateDef() => const ['gate'],
  PlatformDef() => const ['platform'],
  PulleyDef() => const ['pulley_platform', 'pulley_wheel'],
  SeesawDef() => const ['seesaw_plank', 'seesaw_pivot'],
  SpringDef() => const ['spring'],
  ButtonDef() => const ['button'],
  ConveyorDef() => const ['conveyor_roller'],
  CogDef() => const ['cog_body', 'cog_tooth', 'cog_hub'],
  FallingPlatformDef() => const ['falling_platform'],
  BranchDef() => const ['branch_limb', 'anchor_ring'],
};

/// The view of [c], whatever kind it is.
EntityView machineView(MechanismComponent c, SceneKit kit) => switch (c) {
  LeverComponent() => _LeverView(c, kit),
  GateComponent(:final def) => _SlabView(
    c,
    kit['gate'],
    def.size.x,
    def.size.y,
  ),
  PlatformComponent(:final def) => _SlabView(
    c,
    kit['platform'],
    def.size.x,
    def.size.y,
  ),
  PulleyComponent() => _PulleyView(c, kit),
  SeesawComponent() => _SeesawView(c, kit),
  SpringComponent() => _SpringView(c, kit),
  ButtonComponent() => _ButtonView(c, kit),
  ConveyorComponent() => _ConveyorView(c, kit),
  CogComponent() => _CogView(c, kit),
  FallingPlatformComponent() => _FallingView(c, kit),
  BranchComponent() => _BranchView(c, kit),
  _ => throw ArgumentError('No 3D view for ${c.runtimeType}'),
};

abstract class _BodyView<T extends MechanismComponent> extends EntityView {
  _BodyView(this.component);

  final T component;

  @override
  bool get isGone => !component.body.isValid;
}

/// A box-shaped mechanism that only moves: gates and platforms.
class _SlabView extends _BodyView<MechanismComponent> {
  _SlabView(super.component, SceneModel model, double width, double height)
    : _node = model.node(),
      _fit = model.fit(width, height, depth: 0.9);

  final SceneNode _node;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    _node.place(p.x, p.y, angle: component.body.angle, z: -0.25, local: _fit);
  }
}

class _LeverView extends _BodyView<LeverComponent> {
  _LeverView(super.component, SceneKit kit)
    : _base = kit['lever_base'].node(),
      _arm = kit['lever_arm'].node(),
      _knob = kit['lever_handle'].node(),
      _fit = kit['lever_arm'].fit(
        component.def.handleLength,
        kLeverArmThickness,
      );

  final SceneNode _base;
  final SceneNode _arm;
  final SceneNode _knob;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_base, _arm, _knob];

  @override
  void sync(SceneFrame frame) {
    final tip = component.body.position;
    final pivot = component.def.position;
    final angle = component.body.angle;
    _base.place(pivot.x, pivot.y, z: -0.15, sx: 1.3, sy: 1.3, sz: 1.3);
    _arm.place(
      (tip.x + pivot.x) / 2,
      (tip.y + pivot.y) / 2,
      angle: angle,
      local: _fit,
    );
    // The knob asks to be pulled until the lever has fired.
    final pulse = component.fired
        ? 0.0
        : 0.5 + 0.5 * math.sin(frame.seconds * 4);
    final s = 1.15 + 0.12 * pulse;
    _knob
      ..place(tip.x, tip.y, sx: s, sy: s, sz: s)
      ..flash.setValues(1, 0.7, 0.5, 0.25 * pulse);
    if (component.fired) _knob.tint.setValues(0.45, 1.3, 0.5, 1);
  }
}

class _PulleyView extends _BodyView<PulleyComponent> {
  _PulleyView(super.component, SceneKit kit)
    : _a = kit['pulley_platform'].node(),
      _b = kit['pulley_platform'].node(),
      _wheelA = kit['pulley_wheel'].node(),
      _wheelB = kit['pulley_wheel'].node(),
      _fitA = kit['pulley_platform'].fit(
        component.def.platformA.size.x,
        component.def.platformA.size.y,
        depth: 0.9,
      ),
      _fitB = kit['pulley_platform'].fit(
        component.def.platformB.size.x,
        component.def.platformB.size.y,
        depth: 0.9,
      );

  final SceneNode _a;
  final SceneNode _b;
  final SceneNode _wheelA;
  final SceneNode _wheelB;
  final Matrix4 _fitA;
  final Matrix4 _fitB;
  // Slings of A and B, their two hoists, and the run between the wheels.
  final List<SceneNode> _cables = [
    for (var i = 0; i < 7; i++)
      SceneNode(MeshBuilder.cylinder(), texture: SceneAssets.matt)
        ..tint.setValues(0.55, 0.58, 0.62, 1),
  ];

  @override
  late final List<SceneNode> nodes = [_a, _b, _wheelA, _wheelB, ..._cables];

  @override
  bool get isGone => !component.body.isValid || !component.platformB.isValid;

  @override
  void sync(SceneFrame frame) {
    final a = component.centreA;
    final b = component.centreB;
    final rig = component.rig;
    _a.place(a.x, a.y, z: -0.25, local: _fitA);
    _b.place(b.x, b.y, z: -0.25, local: _fitB);
    // Wide enough to see even when the trays are nearly in line.
    final r = math.max(rig.wheelRadius, 0.22);
    final s = r / 0.3;
    final turn = component.displacement / r;
    _wheelA.place(
      rig.wheelA.dx,
      rig.wheelA.dy,
      angle: turn,
      z: -0.25,
      sx: s,
      sy: s, //
    );
    _wheelB.place(
      rig.wheelB.dx,
      rig.wheelB.dy,
      angle: turn,
      z: -0.25,
      sx: s,
      sy: s, //
    );
    _sling(0, a.x, a.y - rig.sizeA.height / 2, rig.sizeA.width, rig.wheelA.dy);
    _sling(3, b.x, b.y - rig.sizeB.height / 2, rig.sizeB.width, rig.wheelB.dy);
    _cable(
      _cables[6],
      rig.wheelA.dx,
      rig.wheelA.dy - rig.wheelRadius,
      rig.wheelB.dx,
      rig.wheelB.dy - rig.wheelRadius,
    );
  }

  void _sling(int i, double x, double top, double width, double wheelY) {
    final knot = top - kPulleySlingHeight;
    final w = width * 0.44;
    _cable(_cables[i], x - w, top, x, knot);
    _cable(_cables[i + 1], x + w, top, x, knot);
    _cable(_cables[i + 2], x, knot, x, wheelY);
  }
}

void _cable(SceneNode node, double ax, double ay, double bx, double by) {
  final dx = bx - ax;
  final dy = by - ay;
  final length = math.sqrt(dx * dx + dy * dy);
  node
    ..visible = length > 1e-4
    ..place(
      ax,
      ay,
      angle: math.atan2(dy, dx),
      z: -0.25,
      sx: length,
      sy: 0.03,
      sz: 0.03,
    );
}

class _SeesawView extends _BodyView<SeesawComponent> {
  _SeesawView(super.component, SceneKit kit)
    : _plank = kit['seesaw_plank'].node(),
      _pivot = kit['seesaw_pivot'].node(),
      _fit = kit['seesaw_plank'].fit(
        component.def.size.x,
        component.def.size.y,
        depth: 0.8,
      );

  final SceneNode _plank;
  final SceneNode _pivot;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_plank, _pivot];

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    _plank.place(p.x, p.y, angle: component.body.angle, z: -0.2, local: _fit);
    final pivot = component.def.pivot;
    _pivot.place(pivot.x, pivot.y, z: -0.2, sz: 2.4);
  }
}

class _SpringView extends _BodyView<SpringComponent> {
  _SpringView(super.component, SceneKit kit)
    : _node = kit['spring'].node(),
      _model = kit['spring'];

  final SceneNode _node;
  final SceneModel _model;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    final since = component.secondsSinceFire;
    // Overshoots when it fires, then settles.
    final kick = since == null
        ? 0.0
        : math.exp(-since * 7) * math.cos(since * 26) * 1.6;
    final height = kSpringPadHeight * (1 + kick).clamp(0.4, 3.0);
    final n = component.normal;
    final lift = (height - kSpringPadHeight) / 2;
    _node.place(
      p.x + n.x * lift,
      p.y + n.y * lift,
      angle: component.angleRad,
      z: -0.2,
      local: _model.fit(kSpringPadWidth, height, depth: 0.8),
    );
  }
}

class _ButtonView extends _BodyView<ButtonComponent> {
  _ButtonView(super.component, SceneKit kit)
    : _node = kit['button'].node(),
      _fit = kit['button'].fit(
        component.def.size.x,
        component.def.size.y,
        depth: 0.8,
      );

  final SceneNode _node;
  final Matrix4 _fit;
  double _down = 0;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  void sync(SceneFrame frame) {
    final p = component.def.position;
    final h = component.def.size.y;
    final goal = component.pressed ? 1.0 : 0.0;
    _down += (goal - _down) * math.min(1, frame.dt * 18);
    _node.place(
      p.x,
      p.y + h * 0.22 * _down,
      z: -0.2,
      sy: 1 - 0.45 * _down,
      local: _fit,
    );
    if (component.pressed) {
      _node.flash.setValues(0.4, 1, 0.5, 0.45);
    } else {
      _node.flash.setValues(1, 0.6, 0.5, 0.08);
    }
  }
}

class _ConveyorView extends _BodyView<ConveyorComponent> {
  _ConveyorView(super.component, SceneKit kit)
    : _rollers = [
        kit['conveyor_roller'].node(),
        kit['conveyor_roller'].node(),
      ] {
    final size = component.def.size;
    _belt = SceneNode(
      MeshBuilder.box(size.x, size.y, front: 0.18, back: -0.8),
      texture: SceneAssets.solid(const Color(0xFF2C3138), rough: 0.85),
      shading: SceneShading.tiled,
    );
    final count = math.max(3, (size.x / _spacing).ceil());
    _cleats = [
      for (var i = 0; i < count; i++)
        SceneNode(
          MeshBuilder.box(0.12, 0.05, front: 0.2, back: -0.8),
          texture: SceneAssets.solid(const Color(0xFF6A7480)),
          shading: SceneShading.tiled,
        ),
    ];
    _arrows = [
      for (var i = 0; i < count; i++)
        SceneNode(
          MeshBuilder.prism(
            [Vector2(-0.09, -0.1), Vector2(0.12, 0), Vector2(-0.09, 0.1)],
            uv: (_) => Vector2(0.1, 0.5),
            front: 0.21,
            back: 0.17,
            bevel: 0.01,
          ),
          texture: SceneAssets.solid(const Color(0xFFFFB02E), glow: 1),
          castsShadow: false,
        ),
    ];
  }

  static const double _spacing = 0.6;

  final List<SceneNode> _rollers;
  late final SceneNode _belt;
  late final List<SceneNode> _cleats;
  late final List<SceneNode> _arrows;

  @override
  late final List<SceneNode> nodes = [
    _belt,
    ..._cleats,
    ..._arrows,
    ..._rollers,
  ];

  @override
  void sync(SceneFrame frame) {
    final p = component.def.position;
    final size = component.def.size;
    final travel = component.surfaceTravel;
    final running = component.running;
    _belt.place(p.x, p.y);
    final n = _cleats.length;
    final direction = component.def.speed >= 0 ? 1.0 : -1.0;
    final step = size.x / n;
    for (var i = 0; i < n; i++) {
      final along = ((i * step + travel) % size.x + size.x) % size.x;
      final x = p.x - size.x / 2 + along;
      _cleats[i].place(x, p.y - size.y / 2 - 0.005);
      _arrows[i]
        ..place(x, p.y, sx: direction, sy: (size.y / 0.3).clamp(0.6, 1.6))
        ..tint.setValues(1, 1, 1, 1);
      if (!running) _arrows[i].tint.setValues(0.35, 0.35, 0.4, 1);
    }
    final s = size.y / 0.4;
    for (final (i, roller) in _rollers.indexed) {
      roller.place(
        p.x + (i == 0 ? -1 : 1) * size.x / 2,
        p.y,
        angle: travel / (size.y / 2),
        z: 0.18,
        sx: s,
        sy: s,
      );
    }
  }
}

class _CogView extends _BodyView<CogComponent> {
  _CogView(super.component, SceneKit kit)
    : _body = kit['cog_body'].node(),
      _hub = kit['cog_hub'].node(),
      _teeth = [
        for (var i = 0; i < component.def.teeth; i++) kit['cog_tooth'].node(),
      ],
      _tooth = kit['cog_tooth'];

  final SceneNode _body;
  final SceneNode _hub;
  final List<SceneNode> _teeth;
  final SceneModel _tooth;

  @override
  late final List<SceneNode> nodes = [_body, ..._teeth, _hub];

  @override
  void sync(SceneFrame frame) {
    final p = component.def.position;
    final angle = component.body.angle;
    final shape = component.artShape;
    final s = shape.rootRadius / 0.8;
    _body.place(p.x, p.y, angle: angle, z: -0.1, sx: s, sy: s, sz: 3);
    _hub.place(p.x, p.y, z: 0.1, sx: s, sy: s);
    final height = component.def.radius - shape.rootRadius;
    // The tooth sinks into the rim a little.
    final fit = _tooth.fit(shape.toothWidth, height * 1.25, depth: 0.42);
    final reach = shape.rootRadius + height * 0.375;
    for (final (i, tooth) in _teeth.indexed) {
      final a = angle + i / _teeth.length * 2 * math.pi;
      tooth.place(
        p.x + math.cos(a) * reach,
        p.y + math.sin(a) * reach,
        // The model stands upright: up is outwards.
        angle: a + math.pi / 2,
        z: -0.1,
        local: fit,
      );
    }
  }
}

class _FallingView extends _BodyView<FallingPlatformComponent> {
  _FallingView(super.component, SceneKit kit)
    : _node = kit['falling_platform'].node(),
      _fit = kit['falling_platform'].fit(
        component.platformSize.x,
        component.platformSize.y,
        depth: 0.9,
      );

  final SceneNode _node;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_node];

  @override
  bool get isGone => component.isGone || !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.centre;
    // Shivers and reddens between the touch and the fall.
    final warned = component.isTouched && !component.isFalling;
    final shake = warned && !frame.reduceMotion
        ? math.sin(frame.seconds * 70) * 0.025
        : 0.0;
    _node.place(
      p.x + shake,
      p.y,
      angle: component.currentAngle,
      z: -0.25,
      local: _fit,
    );
    _node.flash.setValues(1, 0.3, 0.15, warned ? 0.3 : 0);
  }
}

class _BranchView extends _BodyView<BranchComponent> {
  _BranchView(super.component, SceneKit kit)
    : _limb = kit['branch_limb'].node(),
      _ring = kit['anchor_ring'].node(),
      _fit = kit['branch_limb'].fit(
        component.def.length,
        kBranchThickness * 1.3,
      );

  final SceneNode _limb;
  final SceneNode _ring;
  final Matrix4 _fit;

  @override
  late final List<SceneNode> nodes = [_limb, _ring];

  @override
  bool get isGone => component.isGone || !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final tip = component.tip;
    final angle = component.limbAngle;
    final half = component.def.length / 2;
    _limb.place(
      tip.x - math.cos(angle) * half,
      tip.y - math.sin(angle) * half,
      angle: angle,
      z: -0.1,
      local: _fit,
    );
    _ring
      ..visible = !component.isBroken
      ..place(tip.x, tip.y, sx: 1.6, sy: 1.6, sz: 1.6);
  }
}

/// Spikes and saws. Fire and electricity stay 2D effects over the scene.
class HazardView extends EntityView {
  /// Creates the view of [component].
  HazardView(this.component, SceneKit kit) {
    final node = switch (component.def) {
      SpikesDef(:final size) => SceneNode(
        MeshBuilder.spikes(size.x, size.y, math.max(2, (size.x / 0.3).round())),
        texture: SceneAssets.solid(
          const Color(0xFFD9483B),
          metal: 0.35,
          rough: 0.35,
          glow: 0.12,
        ),
      ),
      _ => kit['saw'].node(),
    };
    nodes = [node];
  }

  /// Whether [def] has a 3D look.
  static bool supports(HazardDef def) => def is SpikesDef || def is SawDef;

  /// The hazard.
  final HazardComponent component;

  @override
  late final List<SceneNode> nodes;

  @override
  bool get isGone => !component.body.isValid;

  @override
  void sync(SceneFrame frame) {
    final p = component.body.position;
    final node = nodes.first;
    switch (component.def) {
      case SawDef(:final radius):
        final s = radius / 0.5;
        node.place(
          p.x,
          p.y,
          angle: component.spin,
          sx: s,
          sy: s,
          sz: kSceneSolidFront / 0.1,
        );
      default:
        node.place(p.x, p.y, angle: component.body.angle);
    }
  }
}
