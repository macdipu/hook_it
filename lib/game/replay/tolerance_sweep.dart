/// Deterministic tolerance sweeps over a recorded solution: how far each
/// command's fire angle and tick can move (others fixed) and still win
/// (docs/07-level-design-guide.md §9, "Tolerance analysis").
///
/// Everything here is pure: the caller passes a `wins` predicate that
/// replays a command list (in `test/replay/difficulty_report_test.dart` it
/// is `replay(...).matches(...)`), so the sweep logic is unit-testable
/// without Box2D.
library;

import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:meta/meta.dart';

/// Replays [commands] and says whether they still reach the expected result.
typedef WinPredicate = bool Function(List<GameCommand> commands);

/// The widest contiguous run of winning offsets around 0, in sweep units
/// (angle quanta or ticks).
///
/// [low] ≤ 0 ≤ [high] when the recorded value wins. A capped side hit the
/// sweep limit (or a neighbouring command) before it hit a failure, so the
/// true window on that side is at least that wide.
@immutable
final class ToleranceWindow {
  /// Creates a window from [low] to [high] offsets.
  const ToleranceWindow({
    required this.low,
    required this.high,
    this.lowCapped = false,
    this.highCapped = false,
  });

  /// A window for a recorded value that does not win at all.
  const ToleranceWindow.none()
    : low = 0,
      high = -1,
      lowCapped = false,
      highCapped = false;

  /// The most negative winning offset.
  final int low;

  /// The most positive winning offset.
  final int high;

  /// Whether [low] stopped at the sweep limit instead of a failure.
  final bool lowCapped;

  /// Whether [high] stopped at the sweep limit instead of a failure.
  final bool highCapped;

  /// Whether the recorded value itself wins.
  bool get isEmpty => high < low;

  /// The number of winning offsets, inclusive (0 when [isEmpty]).
  int get width => isEmpty ? 0 : high - low + 1;

  /// The distance from [low] to [high] (0 when [isEmpty] or a single
  /// point). Used for angle windows, which are swept on a coarser grid.
  int get span => isEmpty ? 0 : high - low;

  /// Whether either side hit the sweep limit.
  bool get capped => lowCapped || highCapped;

  @override
  bool operator ==(Object other) =>
      other is ToleranceWindow &&
      other.low == low &&
      other.high == high &&
      other.lowCapped == lowCapped &&
      other.highCapped == highCapped;

  @override
  int get hashCode => Object.hash(low, high, lowCapped, highCapped);

  @override
  String toString() =>
      '[${lowCapped ? '≤' : ''}$low, ${highCapped ? '≥' : ''}$high]';
}

/// Walks outward from offset 0 in [step]-sized steps, in both directions,
/// while [wins] holds, and returns the contiguous window.
///
/// Offsets go no further than [minOffset] and [maxOffset]; a side that
/// reaches its limit while still winning is marked capped. The window's
/// edges are the last winning offsets on the [step] grid, so the true edge
/// lies within one [step] outside them. Returns [ToleranceWindow.none]
/// when offset 0 fails.
ToleranceWindow contiguousWindow(
  bool Function(int offset) wins, {
  required int minOffset,
  required int maxOffset,
  int step = 1,
}) {
  if (step < 1) throw ArgumentError.value(step, 'step', 'must be ≥ 1');
  if (minOffset > 0 || maxOffset < 0) {
    throw ArgumentError('minOffset ≤ 0 ≤ maxOffset required');
  }
  if (!wins(0)) return const ToleranceWindow.none();
  var high = 0;
  var highCapped = true;
  for (var o = step; o <= maxOffset; o += step) {
    if (!wins(o)) {
      highCapped = false;
      break;
    }
    high = o;
  }
  var low = 0;
  var lowCapped = true;
  for (var o = -step; o >= minOffset; o -= step) {
    if (!wins(o)) {
      lowCapped = false;
      break;
    }
    low = o;
  }
  return ToleranceWindow(
    low: low,
    high: high,
    lowCapped: lowCapped,
    highCapped: highCapped,
  );
}

/// Returns [command] moved by [tickOffset] ticks and, for a fire, turned
/// by [angleSteps] × [kAngleQuantum] (re-quantised).
GameCommand shiftCommand(
  GameCommand command, {
  int tickOffset = 0,
  int angleSteps = 0,
}) {
  final tick = command.tick + tickOffset;
  return switch (command) {
    FireCommand(:final angleRad) => FireCommand(
      tick,
      quantiseAngle(angleRad + angleSteps * kAngleQuantum),
    ),
    AimCommand(:final angleRad) => AimCommand(tick, angleRad),
    ReleaseCommand() => ReleaseCommand(tick),
    ReelStartCommand() => ReelStartCommand(tick),
    ReelStopCommand() => ReelStopCommand(tick),
  };
}

/// Returns [commands] with the command at [index] replaced by
/// [shiftCommand] of it.
List<GameCommand> withShiftedCommand(
  List<GameCommand> commands,
  int index, {
  int tickOffset = 0,
  int angleSteps = 0,
}) => List.of(commands)
  ..[index] = shiftCommand(
    commands[index],
    tickOffset: tickOffset,
    angleSteps: angleSteps,
  );

/// The tick offsets command [index] may take without leaving tick 0 or
/// passing a neighbour (ties allowed), clamped to ±[maxTicks].
///
/// Returns `(min, max)` with `min ≤ 0 ≤ max`.
(int, int) tickBounds(List<GameCommand> commands, int index, int maxTicks) {
  final tick = commands[index].tick;
  final previous = index == 0 ? 0 : commands[index - 1].tick;
  final next = index == commands.length - 1 ? null : commands[index + 1].tick;
  final min = -maxTicks < previous - tick ? previous - tick : -maxTicks;
  final max = next == null || maxTicks < next - tick ? maxTicks : next - tick;
  return (min, max);
}

/// One command's tolerance: its tick window and, for a fire, its angle
/// window.
@immutable
final class CommandTolerance {
  /// Creates the tolerance of [command] at [index].
  const CommandTolerance({
    required this.index,
    required this.command,
    required this.ticks,
    required this.tickLimit,
    this.angle,
  });

  /// The command's position in the solution.
  final int index;

  /// The recorded command.
  final GameCommand command;

  /// Winning tick offsets (other commands fixed).
  final ToleranceWindow ticks;

  /// True when [ticks] was capped by a neighbouring command rather than the
  /// sweep limit, so it says "order-bound", not "huge".
  final bool tickLimit;

  /// Winning angle offsets in [kAngleQuantum] steps, for fire commands.
  final ToleranceWindow? angle;

  /// [angle]'s span in radians, or null for non-fire commands.
  double? get angleWidthRad =>
      angle == null ? null : angle!.span * kAngleQuantum;
}

/// Sweep settings.
typedef SweepLimits = ({int maxTicks, int maxAngleSteps, int angleStep});

/// Default sweep: ±120 ticks in 1-tick steps; ±0.5 rad in 0.005 rad steps.
const SweepLimits kDefaultSweepLimits = (
  maxTicks: 120,
  maxAngleSteps: 500,
  angleStep: 5,
);

/// Sweeps every command in [commands] (one at a time, others fixed) with
/// [wins] and returns their tolerances, in command order.
List<CommandTolerance> sweepSolution(
  List<GameCommand> commands,
  WinPredicate wins, {
  SweepLimits limits = kDefaultSweepLimits,
}) => [
  for (var i = 0; i < commands.length; i++)
    () {
      final (minTick, maxTick) = tickBounds(commands, i, limits.maxTicks);
      final ticks = contiguousWindow(
        (o) => wins(withShiftedCommand(commands, i, tickOffset: o)),
        minOffset: minTick,
        maxOffset: maxTick,
      );
      final orderBound =
          (ticks.lowCapped && minTick > -limits.maxTicks) ||
          (ticks.highCapped && maxTick < limits.maxTicks);
      final angle = commands[i] is FireCommand
          ? contiguousWindow(
              (o) => wins(withShiftedCommand(commands, i, angleSteps: o)),
              minOffset: -limits.maxAngleSteps,
              maxOffset: limits.maxAngleSteps,
              step: limits.angleStep,
            )
          : null;
      return CommandTolerance(
        index: i,
        command: commands[i],
        ticks: ticks,
        tickLimit: orderBound,
        angle: angle,
      );
    }(),
];

/// The jitter levels of the difficulty report: angle alone (±0.01, 0.02,
/// 0.03, 0.05, 0.08 rad) then ticks alone (±3, 6, 12).
const List<({int angleSteps, int tickJitter})> kJitterCurve = [
  (angleSteps: 10, tickJitter: 0),
  (angleSteps: 20, tickJitter: 0),
  (angleSteps: 30, tickJitter: 0),
  (angleSteps: 50, tickJitter: 0),
  (angleSteps: 80, tickJitter: 0),
  (angleSteps: 0, tickJitter: 3),
  (angleSteps: 0, tickJitter: 6),
  (angleSteps: 0, tickJitter: 12),
];

/// The tightest window of a level: the narrowest fire-angle window in
/// radians and the narrowest tick window, over all its commands.
typedef LevelTightness = ({double? angleRad, int? ticks});

/// The tightest angle and tick windows in [tolerances].
LevelTightness tightest(List<CommandTolerance> tolerances) {
  double? angle;
  int? ticks;
  for (final t in tolerances) {
    final a = t.angleWidthRad;
    if (a != null && (angle == null || a < angle)) angle = a;
    // Order-bound or limit-capped windows don't measure tightness.
    if (!t.ticks.capped && (ticks == null || t.ticks.width < ticks)) {
      ticks = t.ticks.width;
    }
  }
  return (angleRad: angle, ticks: ticks);
}

/// Sorts level ids by tightness: narrowest tick window first (timing
/// separates W1 levels better than angle), then narrowest angle window.
/// Levels with no measured window sort last.
List<String> rankByTightness(Map<String, LevelTightness> levels) {
  int cmp(num? a, num? b) => a == null
      ? (b == null ? 0 : 1)
      : b == null
      ? -1
      : a.compareTo(b);
  return levels.keys.toList()..sort((a, b) {
    final x = levels[a]!;
    final y = levels[b]!;
    final byTicks = cmp(x.ticks, y.ticks);
    if (byTicks != 0) return byTicks;
    final byAngle = cmp(x.angleRad, y.angleRad);
    return byAngle != 0 ? byAngle : a.compareTo(b);
  });
}

/// A short label for [command]: `fire@10 1.020`, `reelStart@60`, ….
String commandLabel(GameCommand command) => switch (command) {
  FireCommand(:final tick, :final angleRad) =>
    'fire@$tick ${angleRad.toStringAsFixed(3)}',
  AimCommand(:final tick) => 'aim@$tick',
  ReleaseCommand(:final tick) => 'release@$tick',
  ReelStartCommand(:final tick) => 'reelStart@$tick',
  ReelStopCommand(:final tick) => 'reelStop@$tick',
};

/// Formats an angle window in radians, e.g. `-0.035..+0.120 (0.160)`.
String formatAngleWindow(ToleranceWindow w) {
  if (w.isEmpty) return 'none';
  String rad(int steps, bool capped, String sign) =>
      '${capped ? sign : ''}${steps >= 0 ? '+' : ''}'
      '${(steps * kAngleQuantum).toStringAsFixed(3)}';
  return '${rad(w.low, w.lowCapped, '≤')}..${rad(w.high, w.highCapped, '≥')}'
      ' (${(w.span * kAngleQuantum).toStringAsFixed(3)})';
}

/// Formats a tick window, e.g. `-4..+12 (17)`; `*` marks a side bound by a
/// neighbouring command or the sweep limit.
String formatTickWindow(ToleranceWindow w) {
  if (w.isEmpty) return 'none';
  return '${w.low}${w.lowCapped ? '*' : ''}..+${w.high}'
      '${w.highCapped ? '*' : ''} (${w.width})';
}
