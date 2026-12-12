import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/game/input/input_router.dart';
import 'package:hook_it/simulation/commands.dart';

/// A plain game whose camera shows 50 px per metre around the origin.
class _TestGame extends FlameGame {
  _TestGame(this.harness);

  final _Harness harness;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.zoom = 50;
    await world.add(harness.router);
  }
}

class _Harness {
  _Harness({
    this.attached = false,
    this.aimAllowed = true,
    this.minAngle = -math.pi,
    this.maxAngle = math.pi,
  }) {
    router = InputRouter(
      enqueue: commands.add,
      currentTick: () => tick,
      isAttached: () => attached,
      canAim: () => aimAllowed,
      launcherPivot: pivot,
      minAngle: minAngle,
      maxAngle: maxAngle,
      position: Vector2(-10, -10),
      size: Vector2(20, 20),
      elapsed: () => now,
      onAim: (angle, {required clamped}) => aims.add((angle, clamped)),
    );
  }

  static final Vector2 pivot = Vector2(0, 4);

  final commands = <GameCommand>[];
  final aims = <(double?, bool)>[];
  int tick = 7;
  bool attached;
  bool aimAllowed;
  final double minAngle;
  final double maxAngle;
  Duration now = Duration.zero;
  late final InputRouter router;
}

Offset _screen(FlameGame game, Vector2 world) =>
    game.camera.localToGlobal(world).toOffset();

void main() {
  Future<_TestGame> boot(WidgetTester tester, _Harness h) async {
    final game = _TestGame(h);
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      await game.ready();
      await tester.pump();
    });
    return game;
  }

  Future<void> drag(
    WidgetTester tester,
    FlameGame game,
    Vector2 from,
    Vector2 to,
  ) async {
    final g = await tester.startGesture(_screen(game, from));
    await tester.pump();
    const steps = 5;
    final a = _screen(game, from);
    final b = _screen(game, to);
    for (var i = 1; i <= steps; i++) {
      await g.moveTo(Offset.lerp(a, b, i / steps)!);
      await tester.pump();
    }
    await g.up();
    // Let gesture timers (long-tap delay) run out.
    await tester.pump(const Duration(seconds: 1));
  }

  group('InputRouter', () {
    testWidgets('drag then lift fires at the quantised angle, next tick', (
      tester,
    ) async {
      final h = _Harness();
      final game = await boot(tester, h);
      await drag(tester, game, Vector2(-3, -3), Vector2(3, -2));

      final expected = quantiseAngle(aimAngle(_Harness.pivot, Vector2(3, -2)));
      expect(h.commands, hasLength(1));
      final fire = h.commands.single as FireCommand;
      expect(fire.tick, 8);
      expect(fire.angleRad, closeTo(expected, 0.02));
      expect(fire.angleRad, quantiseAngle(fire.angleRad));
      // The aim line followed the finger and hid on lift.
      expect(h.aims.where((a) => a.$1 != null), isNotEmpty);
      expect(h.aims.last, (null, false));
      expect(h.router.isAiming, isFalse);
    });

    testWidgets('aim is clamped to the launcher limits', (tester) async {
      final h = _Harness(minAngle: -2.5, maxAngle: -0.6);
      final game = await boot(tester, h);
      // Finger to the right of and level with the pivot: angle 0.
      await drag(tester, game, Vector2(-3, -3), Vector2(5, 4));
      final fire = h.commands.single as FireCommand;
      expect(fire.angleRad, closeTo(-0.6, 1e-3));
      expect(h.aims.where((a) => a.$1 != null).last.$2, isTrue);
    });

    testWidgets('dragging back to the launcher cancels', (tester) async {
      final h = _Harness();
      final game = await boot(tester, h);
      await drag(
        tester,
        game,
        Vector2(-3, -3),
        _Harness.pivot + Vector2(kAimCancelRadius / 2, 0),
      );
      expect(h.commands, isEmpty);
    });

    testWidgets('no aim while canAim is false', (tester) async {
      final h = _Harness(aimAllowed: false);
      final game = await boot(tester, h);
      await drag(tester, game, Vector2(-3, -3), Vector2(3, -2));
      expect(h.commands, isEmpty);
      expect(h.aims, isEmpty);
    });

    // Regression (WP K, play-test bug "a move counted twice"): every exit
    // path of a drag must enqueue at most one fire, and only a lift fires.
    testWidgets('a cancelled drag does not fire', (tester) async {
      final h = _Harness();
      final game = await boot(tester, h);
      final a = _screen(game, Vector2(-3, -3));
      final b = _screen(game, Vector2(3, -2));
      final g = await tester.startGesture(a);
      await tester.pump();
      for (var i = 1; i <= 5; i++) {
        await g.moveTo(Offset.lerp(a, b, i / 5)!);
        await tester.pump();
      }
      expect(h.router.isAiming, isTrue);
      await g.cancel();
      await tester.pump(const Duration(seconds: 1));
      expect(h.commands, isEmpty);
      expect(h.router.isAiming, isFalse);
      expect(h.aims.last, (null, false));
    });

    testWidgets('a second finger neither re-aims nor fires again', (
      tester,
    ) async {
      final h = _Harness();
      final game = await boot(tester, h);
      final a0 = _screen(game, Vector2(-3, -3));
      final a1 = _screen(game, Vector2(3, -2));
      final b0 = _screen(game, Vector2(-4, 6));
      final b1 = _screen(game, Vector2(-6, 8));
      final first = await tester.startGesture(a0);
      await tester.pump();
      final second = await tester.startGesture(b0, pointer: 2);
      await tester.pump();
      for (var i = 1; i <= 5; i++) {
        await first.moveTo(Offset.lerp(a0, a1, i / 5)!);
        await second.moveTo(Offset.lerp(b0, b1, i / 5)!);
        await tester.pump();
      }
      await first.up();
      await tester.pump();
      await second.up();
      await tester.pump(const Duration(seconds: 1));

      final expected = quantiseAngle(aimAngle(_Harness.pivot, Vector2(3, -2)));
      expect(h.commands, hasLength(1));
      expect(
        (h.commands.single as FireCommand).angleRad,
        closeTo(expected, 0.02),
      );
    });

    testWidgets('a drag that started while the hook flew never fires', (
      tester,
    ) async {
      final h = _Harness(aimAllowed: false);
      final game = await boot(tester, h);
      final a = _screen(game, Vector2(-3, -3));
      final b = _screen(game, Vector2(3, -2));
      final g = await tester.startGesture(a);
      await tester.pump();
      // Past the drag slop, so the drag has started while aiming was off.
      await g.moveTo(Offset.lerp(a, b, 0.2)!);
      await tester.pump();
      // The hook lands mid-drag: aiming becomes possible again.
      h.aimAllowed = true;
      for (var i = 2; i <= 5; i++) {
        await g.moveTo(Offset.lerp(a, b, i / 5)!);
        await tester.pump();
      }
      await g.up();
      await tester.pump(const Duration(seconds: 1));
      expect(h.commands, isEmpty);
    });

    testWidgets('tap while attached releases on the next tick', (tester) async {
      final h = _Harness(attached: true);
      final game = await boot(tester, h);
      await tester.tapAt(_screen(game, Vector2(2, -2)));
      await tester.pump(const Duration(seconds: 1));
      expect(h.commands, [const ReleaseCommand(8)]);
    });

    testWidgets('tap while idle does nothing', (tester) async {
      final h = _Harness();
      final game = await boot(tester, h);
      await tester.tapAt(_screen(game, Vector2(2, -2)));
      await tester.pump(const Duration(seconds: 1));
      expect(h.commands, isEmpty);
    });

    testWidgets('a long press is not a tap', (tester) async {
      final h = _Harness(attached: true);
      final game = await boot(tester, h);
      final g = await tester.startGesture(_screen(game, Vector2(2, -2)));
      await tester.pump();
      h.now = const Duration(milliseconds: kTapMaxDurationMs + 50);
      await g.up();
      await tester.pump(const Duration(seconds: 1));
      expect(h.commands, isEmpty);
    });
  });
}
