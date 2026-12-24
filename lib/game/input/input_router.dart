import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:hook_it/core/constants/gameplay_constants.dart';
import 'package:hook_it/game/components/launcher/aim_math.dart';
import 'package:hook_it/simulation/commands.dart';

/// Reports the aim line: a quantised, clamped [angleRad], or `null` when
/// the aim is hidden (no drag, or the drag is inside the cancel radius).
/// [clamped] is true when the finger is past the launcher's limits.
typedef AimListener = void Function(double? angleRad, {required bool clamped});

/// Turns gestures on the play field into commands
/// (docs/06-controls-and-ux.md §1, docs/03-low-level-design.md §2.10).
///
/// - Drag aims from the launcher pivot toward the finger.
/// - Lifting the finger after moving at least [kTapMaxMovePx] fires:
///   `FireCommand(currentTick + 1, angle)`.
/// - Lifting within [kAimCancelRadius] metres of the launcher cancels, and
///   so does a cancelled drag (the system took the pointer).
/// - Only the first finger aims; one drag fires at most once.
/// - A tap (moved under [kTapMaxMovePx] logical pixels and held under
///   [kTapMaxDurationMs]) while attached releases:
///   `ReleaseCommand(currentTick + 1)`.
///
/// It knows nothing about blocs or the rope rules; it only calls [enqueue].
/// Positions are converted to world metres through the game camera, so the
/// router can sit in the world or in the viewport.
class InputRouter extends PositionComponent
    with DragCallbacks, TapCallbacks, HasGameReference<FlameGame> {
  /// Creates a router covering [size] (in the parent's units) at
  /// [position], for a launcher at [launcherPivot] (metres) whose aim is
  /// limited to [minAngle]..[maxAngle] (radians).
  InputRouter({
    required this.enqueue,
    required this.currentTick,
    required this.isAttached,
    required Vector2 launcherPivot,
    required this.minAngle,
    required this.maxAngle,
    super.size,
    super.position,
    this.canAim = _always,
    this.onAim,
    this.onTouch,
    Duration Function()? elapsed,
  }) : launcherPivot = launcherPivot.clone(),
       _elapsed = elapsed ?? _stopwatchElapsed();

  /// Queues a command for the game.
  final void Function(GameCommand command) enqueue;

  /// The tick about to run; commands go to `currentTick() + 1`.
  final int Function() currentTick;

  /// Whether the rope is attached (taps release only then).
  final bool Function() isAttached;

  /// Whether a drag may aim now (false while the hook is flying).
  final bool Function() canAim;

  /// Receives aim-line updates for the preview and the launcher turret.
  final AimListener? onAim;

  /// Called when a finger comes down.
  final void Function()? onTouch;

  /// The launcher pivot in world metres.
  final Vector2 launcherPivot;

  /// The most counter-clockwise aim angle, in radians.
  final double minAngle;

  /// The most clockwise aim angle, in radians.
  final double maxAngle;

  final Duration Function() _elapsed;

  /// The pointer of the drag that is aiming, or `null` when none is.
  ///
  /// Only this drag moves the aim and only its lift fires, so one gesture
  /// enqueues at most one `FireCommand`, whatever other fingers do.
  int? _aimPointer;
  Vector2 _dragStartCanvas = Vector2.zero();
  Vector2 _fingerCanvas = Vector2.zero();
  double _dragMovedPx = 0;
  double? _angle;
  bool _cancelled = false;

  Vector2 _tapStartCanvas = Vector2.zero();
  Duration _tapStartTime = Duration.zero;

  /// Whether a drag is aiming right now.
  bool get isAiming => _aimPointer != null;

  static bool _always() => true;

  static Duration Function() _stopwatchElapsed() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (_aimPointer != null || !canAim()) return;
    _aimPointer = event.pointerId;
    _dragStartCanvas = event.canvasPosition.clone();
    _fingerCanvas = event.canvasPosition.clone();
    _dragMovedPx = 0;
    _aimAt(event.canvasPosition);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (event.pointerId != _aimPointer) return;
    // Track the finger by summing deltas: on Flame 1.38 the update event's
    // start/end positions are offset by one delta from the real finger.
    _fingerCanvas.add(event.canvasDelta);
    final moved = _fingerCanvas.distanceTo(_dragStartCanvas);
    if (moved > _dragMovedPx) _dragMovedPx = moved;
    _aimAt(_fingerCanvas);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (event.pointerId != _aimPointer) return;
    _aimPointer = null;
    onAim?.call(null, clamped: false);
    final angle = _angle;
    // A press that barely moved is a tap (handled by onTapUp) or a held
    // press; neither fires.
    if (_dragMovedPx < kTapMaxMovePx) return;
    if (_cancelled || angle == null) return;
    enqueue(FireCommand(currentTick() + 1, angle));
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    // A cancelled drag never fires. Forget the aim first: the mixin's
    // onDragCancel forwards to onDragEnd, which would otherwise fire.
    final aiming = event.pointerId == _aimPointer;
    if (aiming) _aimPointer = null;
    super.onDragCancel(event);
    if (aiming) onAim?.call(null, clamped: false);
  }

  @override
  void onTapDown(TapDownEvent event) {
    _tapStartCanvas = event.canvasPosition.clone();
    _tapStartTime = _elapsed();
    onTouch?.call();
  }

  @override
  void onTapUp(TapUpEvent event) {
    final moved = event.canvasPosition.distanceTo(_tapStartCanvas);
    if (!_isTap(moved, _elapsed() - _tapStartTime)) return;
    if (!isAttached()) return;
    enqueue(ReleaseCommand(currentTick() + 1));
  }

  static bool _isTap(double movedPx, Duration held) =>
      movedPx < kTapMaxMovePx &&
      held < const Duration(milliseconds: kTapMaxDurationMs);

  void _aimAt(Vector2 canvasPosition) {
    final world = game.camera.globalToLocal(canvasPosition);
    _cancelled = world.distanceTo(launcherPivot) <= kAimCancelRadius;
    if (_cancelled) {
      _angle = null;
      onAim?.call(null, clamped: false);
      return;
    }
    final raw = aimAngle(launcherPivot, world);
    final clamped = isAimClamped(raw, minAngle, maxAngle);
    final angle = quantiseAngle(clampAimAngle(raw, minAngle, maxAngle));
    _angle = angle;
    onAim?.call(angle, clamped: clamped);
  }
}
