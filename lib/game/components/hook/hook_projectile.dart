import 'package:flame/components.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:material_ui/material_ui.dart';

/// The logical hook in flight (ADR-0013, docs/03-low-level-design.md §2.4).
///
/// Not a physics body: each tick [preStep] sweeps one segment with
/// [HookSweep]. It only moves inside fixed ticks; [update] never changes its
/// state. Rendering interpolates between the last two tick positions with
/// [alpha], which the owner may set from the tick clock.
class HookProjectile extends Component {
  /// Creates an idle hook that sweeps with [sweep].
  HookProjectile(this.sweep);

  /// The shared sweep resolver (also used by the aim preview).
  final HookSweep sweep;

  Vector2 _origin = Vector2.zero();
  Vector2 _direction = Vector2(1, 0);
  Vector2 _position = Vector2.zero();
  Vector2 _previous = Vector2.zero();
  double _travelled = 0;
  bool _active = false;

  /// Fraction of a tick since the last [preStep], for render interpolation.
  double alpha = 0;

  /// Whether the hook is flying.
  bool get isActive => _active;

  /// The hook position after the last tick, in metres.
  Vector2 get position => _position;

  /// The launcher pivot the hook was fired from.
  Vector2 get origin => _origin;

  /// The distance flown so far, in metres.
  double get travelled => _travelled;

  /// Starts a flight from [origin] at [angleRad] (0 = +x, clockwise).
  void launch(Vector2 origin, double angleRad) {
    _origin = origin.clone();
    _direction = HookSweep.directionOf(angleRad);
    _position = origin.clone();
    _previous = origin.clone();
    _travelled = 0;
    _active = true;
  }

  /// Stops the flight and hides the hook.
  void despawn() => _active = false;

  /// Advances the hook by one tick; returns `null` when it is not flying.
  ///
  /// On a [HookHit] or [HookMissed] the hook stays where it stopped until
  /// [despawn] is called, so the rope rules decide what happens next.
  HookStep? preStep(int tick) {
    if (!_active) return null;
    final s = sweep.step(_position, _direction, _travelled);
    _previous = _position;
    switch (s) {
      case HookFlying(:final position, :final travelled):
        _position = position;
        _travelled = travelled;
      case HookHit(:final point):
        _position = point.clone();
      case HookMissed(:final position):
        _position = position;
    }
    alpha = 0;
    return s;
  }

  /// Where to draw the hook now, between its last two ticks.
  Vector2 get visualPosition =>
      _previous + (_position - _previous) * alpha.clamp(0.0, 1.0);

  static final Paint _linePaint = Paint()
    ..color = const Color(0xFFEDE3CF)
    ..strokeWidth = 0.04;
  final Paint _headPaint = Paint()..color = const Color(0xFFB8C0C8);

  /// The colour of the hook, as equipped.
  Color get color => _headPaint.color;
  set color(Color value) => _headPaint.color = value;

  /// Radius of the drawn hook head, in metres (cosmetic).
  static const double headRadius = 0.12;

  @override
  void render(Canvas canvas) {
    if (!_active || Scene3dHost.isOn(this)) return;
    final p = visualPosition;
    canvas
      ..drawLine(_origin.toOffset(), p.toOffset(), _linePaint)
      ..drawCircle(p.toOffset(), headRadius, _headPaint);
  }
}
