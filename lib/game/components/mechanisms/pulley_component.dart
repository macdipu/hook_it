import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/world_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/pulley_art.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// Two platforms joined by a pulley (docs/05 §3.6, docs/04 §8.3, ADR-0021).
///
/// Box2D v3 has no pulley joint, so the coupling is a hidden **rocker**: a
/// shapeless body turning on a fixed pivot, with one arm for each platform.
/// Each platform slides on a vertical prismatic joint and rests on the pin
/// at the end of its arm through a horizontal slot (a wheel joint without a
/// spring). With arm lengths `a` and `ratio × a` and rocker angle θ, the
/// pins sit at heights `a·sin θ` and `−ratio·a·sin θ`, so platform B always
/// moves exactly −[PulleyDef.ratio] times platform A's [displacement]. The
/// solver handles all of it together with the contacts, so loads, impacts
/// and stacked payloads need no special code.
///
/// Platforms ignore gravity (only the payloads on them count), never tilt,
/// and collide with payloads only: the joints alone decide where they go.
/// Platform A stops at [PulleyDef.travel] either way from its start.
///
/// [preStep] sets the rail motor on platform A: a weak friction
/// ([kPulleyHoldForce]) that keeps a balanced pulley still, or a brake that
/// holds the faster platform at [kPulleyMaxSpeed].
///
/// Platform A is the main body and draws the whole pulley: [PulleyArt], or a
/// flat placeholder without the factory atlas.
class PulleyComponent extends MechanismComponent with SceneArtRendering {
  /// Creates the pulley of [def].
  PulleyComponent(this.def)
    : super(paint: Paint()..color = const Color(0xFF7A6A55));

  @override
  final PulleyDef def;

  late Body _platformB;
  late PrismaticJoint _railA;

  /// Platform A's body (the main body).
  Body get platformA => body;

  /// Platform B's body.
  Body get platformB => _platformB;

  /// Platform A's current centre, in metres.
  Vector2 get centreA => body.position;

  /// Platform B's current centre, in metres.
  Vector2 get centreB => _platformB.position;

  /// How far platform A is below its start, in metres (negative = above).
  double get displacement => _railA.translation;

  /// Platform A's downward speed, in m/s.
  double get speed => body.linearVelocity.y;

  /// The speed limit of platform A: the faster platform moves at most
  /// [kPulleyMaxSpeed].
  double get maxSpeedA =>
      def.ratio > 1 ? kPulleyMaxSpeed / def.ratio : kPulleyMaxSpeed;

  /// Which way the brake is holding (±1), or 0 when it is off.
  double _braking = 0;

  @override
  void preStep(int tick) {
    final v = speed;
    // Once on, the brake stays on while it still pushes against the motion;
    // when the load no longer drives the pulley past the limit it lets go.
    final holding = _braking != 0 && _railA.motorForce * _braking < 0;
    final next = v.abs() > maxSpeedA
        ? v.sign
        : holding
        ? _braking
        : 0.0;
    if (next == _braking) return;
    _braking = next;
    _railA
      ..motorSpeed = next * maxSpeedA
      ..maxMotorForce = next == 0 ? kPulleyHoldForce : kPulleyBrakeForce;
  }

  @override
  Body buildBody() {
    final startA = def.platformA.position.vector;
    final startB = def.platformB.position.vector;
    final armA = def.travel * kPulleyArmPerTravel;
    final armB = armA * def.ratio;
    final maxAngle = math.asin(1 / kPulleyArmPerTravel);

    Body platform(PulleyPlatformDef p, {required bool extra}) {
      final definition = BodyDef(
        type: BodyType.dynamic,
        position: p.position.vector,
        gravityScale: 0,
        fixedRotation: true,
        userData: ref,
      );
      final b = extra
          ? createExtraBody(definition)
          : world.createBody(definition);
      return b..createShape(
        Polygon.box(p.size.x / 2, p.size.y / 2),
        partShape(density: kPulleyPlatformDensity)
          ..filter = Filter(
            categoryBits: kCategoryMechanism,
            maskBits: kMaskPulleyPlatform,
          ),
      );
    }

    final a = platform(def.platformA, extra: false);
    _platformB = platform(def.platformB, extra: true);

    // The rocker turns around platform A's start point. It has no shape, so
    // where it is does not matter.
    final root = createExtraBody(BodyDef(position: startA, userData: ref));
    final rocker =
        createExtraBody(
            BodyDef(
              type: BodyType.dynamic,
              position: startA,
              gravityScale: 0,
              userData: ref,
            ),
          )
          ..massData = MassData(
            mass: kPulleyRockerMass,
            center: Vector2.zero(),
            rotationalInertia: kPulleyRockerMass * armA * armA,
          );

    final physics = world.physicsWorld;
    _railA = physics.createPrismaticJoint(
      PrismaticJointDef(
        bodyA: root,
        bodyB: a,
        localAxisA: Vector2(0, 1),
        enableLimit: true,
        lowerTranslation: -def.travel,
        upperTranslation: def.travel,
        enableMotor: true,
        maxMotorForce: kPulleyHoldForce,
      ),
    );
    physics
      ..createPrismaticJoint(
        PrismaticJointDef(
          bodyA: root,
          bodyB: _platformB,
          localAnchorA: startB - startA,
          localAxisA: Vector2(0, 1),
          enableLimit: true,
          lowerTranslation: -def.travel * def.ratio,
          upperTranslation: def.travel * def.ratio,
        ),
      )
      ..createRevoluteJoint(
        RevoluteJointDef(
          bodyA: root,
          bodyB: rocker,
          enableLimit: true,
          lowerAngle: -maxAngle,
          upperAngle: maxAngle,
        ),
      )
      ..createWheelJoint(
        WheelJointDef(
          bodyA: a,
          bodyB: rocker,
          localAnchorB: Vector2(armA, 0),
          localAxisA: Vector2(1, 0),
          enableSpring: false,
        ),
      )
      ..createWheelJoint(
        WheelJointDef(
          bodyA: _platformB,
          bodyB: rocker,
          localAnchorA: startA - startB,
          localAnchorB: Vector2(-armB, 0),
          localAxisA: Vector2(1, 0),
          enableSpring: false,
        ),
      );
    return a;
  }

  // ---- Rendering (visual only) ----

  static final Paint _rope = Paint()
    ..color = const Color(0xFFB8A888)
    ..strokeWidth = 0.05;

  static Offset _offset(Vector2 v) => Offset(v.x, v.y);

  /// The pulley art, or `null` to draw the placeholder.
  PulleyArt? art;

  /// Where the art hangs its wheels.
  late final PulleyRig rig = PulleyRig(
    startA: _offset(def.platformA.position.vector),
    startB: _offset(def.platformB.position.vector),
    sizeA: Size(def.platformA.size.x, def.platformA.size.y),
    sizeB: Size(def.platformB.size.x, def.platformB.size.y),
    travelA: def.travel,
    travelB: def.travel * def.ratio,
  );

  @override
  void resolveArt(HookItAtlas? atlas) => art ??= PulleyArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      _renderPlaceholder(canvas);
      return;
    }
    // The art draws in the level frame; platform A never tilts.
    canvas
      ..save()
      ..translate(-centreA.x, -centreA.y);
    a.render(canvas, rig, centreA: _offset(centreA), centreB: _offset(centreB));
    canvas.restore();
  }

  /// Draws both platforms and their ropes, in platform A's frame.
  void _renderPlaceholder(Canvas canvas) {
    super.render(canvas);
    final a = centreA;
    final b = centreB - a;
    final top =
        [
          def.platformA.position.y - def.travel,
          def.platformB.position.y - def.travel * def.ratio,
        ].reduce((x, y) => x < y ? x : y) -
        kPulleyPlaceholderRopeGap -
        a.y;
    final size = def.platformB.size;
    canvas
      ..drawRect(
        Rect.fromCenter(
          center: Offset(b.x, b.y),
          width: size.x,
          height: size.y,
        ),
        paint,
      )
      ..drawLine(Offset.zero, Offset(0, top), _rope)
      ..drawLine(Offset(b.x, b.y), Offset(b.x, top), _rope)
      ..drawLine(Offset(0, top), Offset(b.x, top), _rope);
  }
}
