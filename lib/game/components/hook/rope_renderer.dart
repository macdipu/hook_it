import 'package:flame/components.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:material_ui/material_ui.dart';

/// The visual rope: a Verlet chain pinned to the two rope ends (ADR-0008,
/// docs/03-low-level-design.md §2.6).
///
/// Visual only. It reads [ends] and never touches bodies, so it may use the
/// frame `dt`. The chain has [kRopeVisualSegments] points; each link is
/// `maxLength / (points - 1)` long, so the rope sags when slack and is
/// straight when taut.
class RopeRenderer extends Component {
  /// Creates a renderer that follows [ends].
  RopeRenderer(this.ends, {Paint? paint, this.colors = const []})
    : _paint =
          paint ??
          (Paint()
            ..color = const Color(0xFFEDE3CF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.05
            ..strokeCap = StrokeCap.round);

  /// The colours the rope is twisted from; empty keeps the plain paint.
  final List<Color> colors;

  /// The rope to draw.
  final RopeEnds ends;

  final Paint _paint;

  List<Vector2> _points = const [];
  List<Vector2> _previous = const [];

  /// The chain points from end A to end B; empty while detached.
  List<Vector2> get points => List.unmodifiable(_points);

  @override
  void update(double dt) {
    super.update(dt);
    if (!ends.isAttached) {
      _points = const [];
      _previous = const [];
      return;
    }
    // A taut rope is a straight line; a few Verlet passes cannot converge
    // to that under gravity, so snap it.
    final taut =
        ends.endA.distanceTo(ends.endB) >=
        ends.maxLength - kRopeVisualTautSlack;
    if (_points.isEmpty || taut) {
      _resetChain();
      return;
    }
    _simulate(dt.clamp(0.0, kMaxFrameDt));
  }

  void _resetChain() {
    final a = ends.endA;
    final b = ends.endB;
    const n = kRopeVisualSegments;
    _points = [for (var i = 0; i < n; i++) a + (b - a) * (i / (n - 1))];
    _previous = [for (final p in _points) p.clone()];
  }

  void _simulate(double dt) {
    final n = _points.length;
    final gravity = Vector2(0, kGravity * dt * dt);
    for (var i = 1; i < n - 1; i++) {
      final p = _points[i];
      final velocity = (p - _previous[i])..scale(kRopeVisualDamping);
      _previous[i] = p.clone();
      p
        ..add(velocity)
        ..add(gravity);
    }
    _points.first.setFrom(ends.endA);
    _points.last.setFrom(ends.endB);
    final link = ends.maxLength / (n - 1);
    for (var k = 0; k < kRopeVisualIterations; k++) {
      for (var i = 0; i < n - 1; i++) {
        final p = _points[i];
        final q = _points[i + 1];
        final delta = q - p;
        final d = delta.length;
        if (d <= link || d == 0) continue;
        final correction = delta..scale((d - link) / d);
        final pinnedP = i == 0;
        final pinnedQ = i + 1 == n - 1;
        if (pinnedP && pinnedQ) continue;
        if (pinnedP) {
          q.sub(correction);
        } else if (pinnedQ) {
          p.add(correction);
        } else {
          correction.scale(0.5);
          p.add(correction);
          q.sub(correction);
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (_points.length < 2 || Scene3dHost.isOn(this)) return;
    if (colors.isNotEmpty) {
      for (var i = 0; i + 1 < _points.length; i++) {
        _paint.color = colors[i % colors.length];
        canvas.drawLine(
          _points[i].toOffset(),
          _points[i + 1].toOffset(),
          _paint,
        );
      }
      return;
    }
    final path = Path()..moveTo(_points.first.x, _points.first.y);
    for (final p in _points.skip(1)) {
      path.lineTo(p.x, p.y);
    }
    canvas.drawPath(path, _paint);
  }
}
