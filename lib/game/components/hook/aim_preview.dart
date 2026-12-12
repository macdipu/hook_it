import 'package:flame/components.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:material_ui/material_ui.dart';

/// How the aim line is coloured.
enum AimTone {
  /// The normal white line.
  normal,

  /// Grey: the requested angle is past the launcher limits.
  clamped,

  /// Red: the hook would hit the payload the rope already holds.
  heldPayload,
}

/// Picks the aim line tone for a trace that snaps to [snapTarget] while
/// the rope is in [rope].
///
/// [AimTone.clamped] wins when [clamped] is true. Otherwise the line is
/// [AimTone.heldPayload] when [snapTarget] is the payload at the rope's
/// held end ([RopeState.endB] of an attached rope), else
/// [AimTone.normal].
AimTone aimToneFor({
  required EntityRef? snapTarget,
  required RopeState? rope,
  bool clamped = false,
}) {
  if (clamped) return AimTone.clamped;
  final held = rope != null && rope.isAttached ? rope.endB : null;
  return snapTarget != null &&
          snapTarget.kind == EntityKind.payload &&
          snapTarget == held
      ? AimTone.heldPayload
      : AimTone.normal;
}

/// The dotted aim line (docs/06-controls-and-ux.md §1, "Aim details").
///
/// Visual only. It asks [HookSweep.trace] where the hook would go, the same
/// resolver the hook uses, so the line ends at the first solid and glows on
/// the anchor or payload the hook will snap to.
class AimPreview extends Component {
  /// Creates a hidden preview for hooks fired from [origin].
  ///
  /// [ropeState], when given, reports the current rope so the line can turn
  /// red over the payload the rope already holds.
  AimPreview({required this.sweep, required Vector2 origin, this.ropeState})
    : origin = origin.clone();

  /// Reads the current rope state, or `null` to never show the red tone.
  final RopeState Function()? ropeState;

  /// The shared sweep resolver.
  final HookSweep sweep;

  /// The launcher pivot, in metres.
  final Vector2 origin;

  double? _angle;

  /// Whether the requested angle was past the launcher's limits; the line
  /// turns grey.
  bool clamped = false;

  HookTrace? _trace;

  /// The predicted flight for the current aim, or `null` when hidden.
  HookTrace? get trace => _trace;

  /// The aim angle in radians, or `null` when the preview is hidden.
  double? get angle => _angle;

  /// Shows the line at [angleRad], or hides it when `null`.
  set angle(double? angleRad) {
    _angle = angleRad;
    _trace = angleRad == null ? null : sweep.trace(origin, angleRad);
  }

  /// Recomputes the trace for the current angle (bodies may have moved).
  @override
  void update(double dt) {
    super.update(dt);
    final a = _angle;
    if (a != null) _trace = sweep.trace(origin, a);
  }

  /// The tone the line is drawn in now.
  AimTone get tone => aimToneFor(
    snapTarget: _trace?.snapTarget,
    rope: ropeState?.call(),
    clamped: clamped,
  );

  /// Length of one dash and of one gap, in metres (cosmetic).
  static const double dash = 0.2;

  /// Radius of the snap glow ring, in metres (cosmetic).
  static const double glowRadius = 0.5;

  static final Paint _linePaint = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..strokeWidth = 0.05;
  static final Paint _greyPaint = Paint()
    ..color = const Color(0x88909090)
    ..strokeWidth = 0.05;
  static final Paint _heldPaint = Paint()
    ..color = kAimHeldPayloadColor
    ..strokeWidth = 0.05;
  static final Paint _glowPaint = Paint()
    ..color = const Color(0xAAFFE27A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.08;

  @override
  void render(Canvas canvas) {
    final t = _trace;
    if (t == null) return;
    final paint = switch (tone) {
      AimTone.normal => _linePaint,
      AimTone.clamped => _greyPaint,
      AimTone.heldPayload => _heldPaint,
    };
    final delta = t.end - t.origin;
    final length = delta.length;
    if (length > 0) {
      final dir = delta / length;
      for (var d = 0.0; d < length; d += dash * 2) {
        final a = t.origin + dir * d;
        final b = t.origin + dir * (d + dash).clamp(0, length);
        canvas.drawLine(a.toOffset(), b.toOffset(), paint);
      }
    }
    if (t.snapTarget != null && paint == _linePaint) {
      canvas.drawCircle(t.end.toOffset(), glowRadius, _glowPaint);
    }
  }
}
