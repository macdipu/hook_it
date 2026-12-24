import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:hook_it/core/constants/coach_constants.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:material_ui/material_ui.dart';

/// Points at things on the play field: an arrow over every goal, a ring
/// round what the coach talks about, and a hand showing the gesture.
///
/// Visual only (docs/06-controls-and-ux.md §5).
class CoachOverlay extends Component {
  /// Creates the overlay for one attempt.
  CoachOverlay({
    required this.entities,
    required this.tip,
    required this.isAiming,
    required this.reduceMotion,
    required this.showGoal,
  });

  /// The entities of the attempt.
  final LevelEntities entities;

  /// The tip on show.
  final CoachTip? Function() tip;

  /// Whether a finger is aiming; the hand gets out of its way.
  final bool Function() isAiming;

  /// Whether to stand still.
  final bool Function() reduceMotion;

  /// Whether the goals still need pointing out.
  final bool Function() showGoal;

  double _time = 0;

  static final Paint _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.09;
  static final Paint _arrow = Paint()..color = const Color(0xFFFFC83D);
  static final Paint _arrowEdge = Paint()
    ..color = const Color(0xFF5A3200)
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.1;

  static final Path _chevron = Path()
    ..moveTo(0, 0.5)
    ..lineTo(-0.55, -0.1)
    ..lineTo(-0.22, -0.1)
    ..lineTo(-0.22, -0.6)
    ..lineTo(0.22, -0.6)
    ..lineTo(0.22, -0.1)
    ..lineTo(0.55, -0.1)
    ..close();

  /// The hand glyph, painted large and scaled down to metres.
  static final TextPainter _hand = _glyph(null);
  static final TextPainter _handEdge = _glyph(
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 5
      ..color = const Color(0xFF2B1A0C),
  );

  static TextPainter _glyph(Paint? foreground) => TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(Icons.touch_app.codePoint),
      style: TextStyle(
        fontFamily: Icons.touch_app.fontFamily,
        package: Icons.touch_app.fontPackage,
        fontSize: _glyphSize,
        color: foreground == null ? Colors.white : null,
        foreground: foreground,
      ),
    ),
  )..layout();

  static const double _glyphSize = 64;

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final still = reduceMotion();
    if (showGoal()) _drawGoals(canvas, still: still);
    final tip = this.tip();
    if (tip == null) return;
    final at = _positionOf(tip.highlight);
    if (at != null) _drawRing(canvas, at, still: still);
    if (isAiming()) return;
    switch (tip.gesture) {
      case CoachGesture.drag when at != null:
        _drawDrag(canvas, at, still: still);
      case CoachGesture.tap:
        final press = still ? 0.0 : math.sin(_time * 6) * 0.12;
        _drawHand(canvas, const Offset(5, 10.5), scale: 1.25 + press);
      case CoachGesture.drag || CoachGesture.reel || CoachGesture.none:
        break;
    }
  }

  void _drawGoals(Canvas canvas, {required bool still}) {
    final bob = still ? 0.0 : math.sin(_time * 5) * 0.14;
    for (final target in entities.targets.values) {
      final def = target.def;
      final above = def.position.y - def.size.y / 2 - 1.35;
      // A target under the ceiling gets its arrow from below.
      final fits = above > 0.9;
      final y = fits
          ? above + bob
          : def.position.y + def.size.y / 2 + 0.7 - bob;
      canvas
        ..save()
        ..translate(def.position.x, y)
        ..scale(kGoalArrowSize / 0.55, (fits ? 1 : -1) * kGoalArrowSize / 0.55)
        ..drawPath(_chevron, _arrowEdge)
        ..drawPath(_chevron, _arrow)
        ..restore();
    }
  }

  void _drawRing(Canvas canvas, Offset at, {required bool still}) {
    final t = still ? 0.0 : (_time % 1.1) / 1.1;
    _ring.color = Color.fromRGBO(255, 244, 200, still ? 0.9 : 1 - t);
    canvas.drawCircle(at, kCoachRingRadius * (0.8 + 0.5 * t), _ring);
    _ring.color = const Color(0xE6FFF4C8);
    canvas.drawCircle(at, kCoachRingRadius * 0.8, _ring);
  }

  /// The hand slides from the launcher to [to] and lifts there.
  void _drawDrag(Canvas canvas, Offset to, {required bool still}) {
    final pivot = entities.launcher.pivot;
    final from = Offset(pivot.x, pivot.y);
    final t = still ? 1.0 : (_time % kCoachHandSeconds) / kCoachHandSeconds;
    final move = Curves.easeInOut.transform((t / 0.7).clamp(0.0, 1.0));
    final lift = still ? 0.0 : ((t - 0.75) / 0.25).clamp(0.0, 1.0);
    final at = Offset.lerp(from, to, 0.15 + 0.85 * move)!;
    _drawHand(canvas, at, scale: 1 + lift * 0.25, opacity: 1 - lift);
  }

  /// Draws the hand with its fingertip at [tip].
  void _drawHand(
    Canvas canvas,
    Offset tip, {
    double scale = 1,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final s = kCoachHandSize * scale / _glyphSize;
    canvas
      ..save()
      ..translate(tip.dx, tip.dy)
      ..scale(s)
      // The fingertip is up and left of the middle of the glyph.
      ..translate(-_glyphSize * 0.4, -_glyphSize * 0.2);
    if (opacity < 1) {
      canvas.saveLayer(
        const Rect.fromLTWH(-8, -8, _glyphSize + 16, _glyphSize + 16),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }
    _handEdge.paint(canvas, Offset.zero);
    _hand.paint(canvas, Offset.zero);
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  Offset? _positionOf(EntityId? id) {
    if (id == null) return null;
    if (entities.payloads[id] case final payload? when payload.body.isValid) {
      final pose = payload.visualPose;
      return Offset(pose.x, pose.y);
    }
    final body = entities.anchors[id]?.body ?? entities.mechanisms[id]?.body;
    if (body != null && body.isValid) {
      return Offset(body.position.x, body.position.y);
    }
    final target = entities.targets[id]?.def.position;
    return target == null ? null : Offset(target.x, target.y);
  }
}
