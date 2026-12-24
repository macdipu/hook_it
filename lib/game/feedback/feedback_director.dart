import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/feedback_constants.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/render_layers.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/game/events/listens_to_visual_events.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/game/feedback/juice.dart';
import 'package:hook_it/game/fx/burst_effect.dart';
import 'package:hook_it/game/fx/delivery_effect.dart';
import 'package:hook_it/game/render/game_presentation.dart';
import 'package:hook_it/game/simulation_rules.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/win_status.dart';

/// Turns what happens in one attempt into sound, vibration, shake, hit-stop,
/// squash and bursts (docs/08-art-and-audio.md §6, ADR-0023).
///
/// It only listens and looks: it reads the attempt's visual events and
/// bodies and never changes them, so a game with a director plays exactly
/// like one without. Reduce motion turns off everything that moves the
/// picture; sounds and vibration stay.
class FeedbackDirector extends Component with ListensToVisualEvents {
  /// Creates the director of the attempt run by [rules].
  FeedbackDirector({
    required this.rules,
    required this.sink,
    required this.shake,
    required this.hitStop,
    required this.presentation,
  });

  /// The attempt.
  final SimulationRules rules;

  /// Where sounds and vibrations go.
  final FeedbackSink sink;

  /// Shakes the picture; shared by every attempt of the game.
  final ScreenShake shake;

  /// Freezes the picture; shared by every attempt of the game.
  final HitStop hitStop;

  /// The player's visual choices.
  final GamePresentation Function() presentation;

  final Map<EntityId, int> _lastHit = {};
  final Set<EntityId> _wet = {};
  EntityRef? _snapped;
  double _ropeLength = 0;
  int _reelTick = -1;
  bool _reeling = false;

  bool get _still => presentation().reduceMotion;

  /// The aim now points at [target] (`null`: at nothing to hook).
  void aimAt(EntityRef? target) {
    if (target == _snapped) return;
    _snapped = target;
    if (target == null) return;
    sink
      ..play(Sfx.aimTick)
      ..pulse(HapticPulse.light);
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final payload in rules.entities.payloads.values) {
      payload.squash.update(dt);
    }
    _listenToReel();
    _watchWater();
  }

  @override
  void onRemove() {
    if (_reeling) sink.loop(Sfx.reel, on: false);
    _reeling = false;
    super.onRemove();
  }

  /// The ratchet clicks while the rope really gets shorter, so it falls
  /// silent at the end of the reel.
  void _listenToReel() {
    final tick = rules.tick;
    final rope = rules.rope;
    // Nothing moves between two ticks: keep the sound as it is.
    if (tick == _reelTick) return;
    _reelTick = tick;
    final length = rope.maxLength;
    final on =
        rope.isAttached && rope.reeling && _isPlaying && length < _ropeLength;
    _ropeLength = length;
    if (on == _reeling) return;
    _reeling = on;
    sink.loop(Sfx.reel, on: on);
  }

  bool get _isPlaying => rules.status is InProgress;

  void _watchWater() {
    for (final zone in rules.entities.zones.values) {
      if (zone.def is! WaterZoneDef) continue;
      for (final payload in rules.entities.payloads.values) {
        if (!payload.body.isValid) continue;
        final centre = payload.body.position;
        if (!zone.coversPoint(centre)) {
          // A little way out before it can splash again.
          if (centre.y < zone.lower.y - 0.3) _wet.remove(payload.id);
          continue;
        }
        if (!_wet.add(payload.id)) continue;
        final speed = payload.body.linearVelocity.length;
        if (speed < kImpactMinSpeed) continue;
        sink.play(Sfx.splash, volume: _loudness(speed));
        if (!_still) {
          _show([BurstEffect.splash(Vector2(centre.x, zone.lower.y))]);
        }
      }
    }
  }

  @override
  void onVisualEvent(VisualEvent event) {
    switch (event) {
      case HookFired():
        sink
          ..play(Sfx.fire)
          ..pulse(HapticPulse.light);
      case HookAttached():
        sink
          ..play(Sfx.attach)
          ..pulse(HapticPulse.medium);
      case RopeRetargeted():
        sink
          ..play(Sfx.reanchor)
          ..pulse(HapticPulse.medium);
      case RopeReleased():
        sink
          ..play(Sfx.release)
          ..pulse(HapticPulse.light);
      case RopeCut():
        sink
          ..play(Sfx.snap)
          ..pulse(HapticPulse.heavy);
      case ShotMissed():
        sink.play(Sfx.miss);
      case GearPickedUp():
        sink
          ..play(Sfx.gear)
          ..pulse(HapticPulse.light);
      case final PayloadHit hit:
        _onHit(hit);
      case final PayloadRemoved lost:
        _onRemoved(lost);
      case MechanismActed(:final act):
        sink.play(switch (act) {
          MechanismAct.lever => Sfx.lever,
          MechanismAct.button => Sfx.button,
          MechanismAct.machine => Sfx.gate,
          MechanismAct.spring => Sfx.spring,
          MechanismAct.gaveWay => Sfx.crack,
        });
        if (act != MechanismAct.machine) sink.pulse(HapticPulse.light);
      case AttemptEnded(:final won):
        won ? _onWon() : _onFailed();
    }
  }

  void _onHit(PayloadHit hit) {
    final payload = rules.entities.payloads[hit.payloadId];
    if (payload == null || hit.speed < kImpactMinSpeed) return;
    final last = _lastHit[hit.payloadId];
    if (last != null && hit.tick - last < kImpactRestTicks) return;
    _lastHit[hit.payloadId] = hit.tick;

    final other = hit.other.kind == EntityKind.payload
        ? rules.entities.payloads[hit.other.id]
        : null;
    // Two payloads report the hit twice; it sounds once.
    if (other == null || hit.payloadId.compareTo(other.id) < 0) {
      sink.play(
        impactSound(payload.kind, _materialOf(hit.other)),
        volume: _loudness(hit.speed),
      );
    }

    // A lost payload has no body to weigh any more.
    final mass = payload.body.isValid ? payload.body.mass : 0.0;
    final impulse = mass * hit.speed;
    if (impulse >= kHitStopMinImpulse) sink.pulse(HapticPulse.medium);
    if (_still) return;
    payload.squash.hit(
      hit.angleRad,
      _softness(payload.kind) * math.min(1, hit.speed / kImpactFullSpeed),
    );
    if (impulse > kShakeMinImpulse) {
      final k =
          (impulse - kShakeMinImpulse) / (kShakeFullImpulse - kShakeMinImpulse);
      shake.kick(kImpactShake * math.min(1, k));
    }
    if (impulse >= kHitStopMinImpulse) hitStop.hit(kImpactHitStop);
    if (hit.speed >= kDustMinSpeed && payload.kind != PayloadKind.balloon) {
      _show([
        BurstEffect.dust(
          Vector2(hit.x, hit.y),
          hit.angleRad + math.pi,
          math.min(1, hit.speed / kImpactFullSpeed),
        ),
      ]);
    }
  }

  void _onRemoved(PayloadRemoved lost) {
    final kind = rules.entities.payloads[lost.payloadId]?.kind;
    final at = Vector2(lost.x, lost.y);
    if (lost.how == PayloadEnd.outOfBounds) return;
    if (lost.how == PayloadEnd.exploded) {
      sink
        ..play(Sfx.boom)
        ..pulse(HapticPulse.heavy);
      if (_still) {
        _show([BurstEffect.glow(at, const Color(0xFFFFB02E), 1.6)]);
        return;
      }
      shake.kick(kBlastShake);
      hitStop.hit(kBlastHitStop);
      _show([BurstEffect.explosion(at)]);
      return;
    }
    final color = _paintOf(kind);
    sink.play(kind == PayloadKind.balloon ? Sfx.pop : Sfx.crack);
    _show([
      if (_still)
        BurstEffect.glow(at, color, 0.7)
      else
        BurstEffect.pop(at, color),
    ]);
  }

  void _onWon() {
    sink
      ..play(Sfx.win)
      ..pulse(HapticPulse.success);
    final effect = presentation().loadout.deliveryEffect;
    final done = <EntityId>{};
    for (final delivery in rules.entities.deliveries) {
      final target = rules.entities.targets[delivery.targetId];
      if (target == null || !done.add(delivery.targetId)) continue;
      final at = target.def.position;
      final top = Vector2(at.x, at.y - target.def.size.y / 2);
      _show(
        _still
            ? [BurstEffect.glow(top, const Color(0xFFFFE27A), 1.4)]
            : deliveryEffect(effect, top),
      );
    }
  }

  void _onFailed() {
    sink
      ..play(Sfx.lost)
      ..pulse(HapticPulse.heavy);
    if (!_still) shake.kick(kLostShake);
  }

  void _show(List<BurstEffect> effects) {
    final world = parent;
    if (world == null) return;
    for (final effect in effects) {
      effect.priority = kLayerEffect;
    }
    unawaited(world.addAll(effects));
  }

  static double _loudness(double speed) =>
      (speed / kImpactFullSpeed).clamp(kImpactMinVolume, 1.0);

  SolidMaterial? _materialOf(EntityRef ref) => switch (ref.kind) {
    EntityKind.solid => rules.entities.solids[ref.id]?.def.material,
    EntityKind.mechanism => SolidMaterial.metal,
    _ => null,
  };

  /// The sound of a payload of [kind] hitting [material] (`null`: another
  /// payload or something unknown).
  static Sfx impactSound(PayloadKind kind, SolidMaterial? material) =>
      switch (kind) {
        _ when material == SolidMaterial.rubber => Sfx.hitRubber,
        PayloadKind.rubberBall || PayloadKind.balloon => Sfx.hitRubber,
        PayloadKind.boomBarrel => Sfx.hitMetal,
        PayloadKind.iceBlock => Sfx.hitIce,
        PayloadKind.woodBox => Sfx.hitWood,
        // Iron is heavy: what it lands on makes the noise.
        PayloadKind.ironBall => switch (material) {
          SolidMaterial.wood => Sfx.hitWood,
          SolidMaterial.stone => Sfx.hitStone,
          SolidMaterial.ice => Sfx.hitIce,
          SolidMaterial.metal || SolidMaterial.rubber || null => Sfx.hitMetal,
        },
      };

  /// How far a kind of payload squashes at full speed.
  static double _softness(PayloadKind kind) => switch (kind) {
    PayloadKind.rubberBall => 0.34,
    PayloadKind.balloon => 0.3,
    PayloadKind.woodBox || PayloadKind.boomBarrel => 0.13,
    PayloadKind.iceBlock || PayloadKind.ironBall => 0.07,
  };

  static Color _paintOf(PayloadKind? kind) => switch (kind) {
    PayloadKind.rubberBall => const Color(0xFFE04848),
    PayloadKind.balloon => const Color(0xFFF2A0C8),
    PayloadKind.iceBlock => const Color(0xFFA8DCF0),
    PayloadKind.ironBall => const Color(0xFF9AA6B2),
    PayloadKind.boomBarrel => const Color(0xFFF08A24),
    PayloadKind.woodBox || null => const Color(0xFFC08A4E),
  };
}
