import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/mechanisms/movement_path.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

void main() {
  const line = [Vec2.zero, Vec2(4, 0)];

  Matcher near(double x, double y) => predicate<Vector2>(
    (v) => v.distanceTo(Vector2(x, y)) < 1e-9,
    'near ($x, $y)',
  );

  test('pingpong goes out and back within one period', () {
    final path = MovementPath(const MovementDef(path: line, period: 2));
    expect(path.positionAt(0), near(0, 0));
    expect(path.positionAt(30), near(2, 0)); // 0.5 s
    expect(path.positionAt(60), near(4, 0)); // 1 s: far end
    expect(path.positionAt(90), near(2, 0));
    expect(path.positionAt(120), near(0, 0));
  });

  test('loop returns to the start along a closing segment', () {
    final path = MovementPath(
      const MovementDef(
        path: [Vec2.zero, Vec2(3, 0), Vec2(3, 4)],
        period: 1.2,
        mode: MovementMode.loop,
      ),
    );
    // Closed length 3 + 4 + 5 = 12 m in 72 ticks: 1/6 m per tick.
    expect(path.positionAt(18), near(3, 0));
    expect(path.positionAt(36), near(3, 3));
    expect(path.positionAt(72), near(0, 0));
  });

  test('phase shifts the cycle by a fraction of the period', () {
    final path = MovementPath(
      const MovementDef(path: line, period: 2, phase: 0.5),
    );
    expect(path.positionAt(0), near(4, 0));
  });

  test('is a pure function of tick', () {
    final path = MovementPath(const MovementDef(path: line, period: 3));
    final a = [for (var t = 500; t >= 0; t -= 7) path.positionAt(t)];
    final b = [for (var t = 500; t >= 0; t -= 7) path.positionAt(t)];
    expect(a, b);
  });

  test('velocityTowards lands on the next position in one step', () {
    final path = MovementPath(const MovementDef(path: line, period: 2));
    final v = path.velocityTowards(Vector2.zero(), 1);
    expect(v * kFixedDt, near(4 / 60, 0));
  });

  test('a single point never moves', () {
    final path = MovementPath(const MovementDef(path: [Vec2(1, 2)], period: 1));
    expect(path.positionAt(17), near(1, 2));
  });
}
