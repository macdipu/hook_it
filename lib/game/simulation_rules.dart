import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/components/hook/hook_projectile.dart';
import 'package:hook_it/game/components/hook/hook_sweep.dart';
import 'package:hook_it/game/components/hook/rope_controller.dart';
import 'package:hook_it/game/components/hook/rope_effect_runner.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/events/rope_visual_events.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/game/events/visual_event_bus.dart';
import 'package:hook_it/game/level_entities.dart';
import 'package:hook_it/game/tick_rules.dart';
import 'package:hook_it/game/world_rules.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/simulation/command_log.dart';
import 'package:hook_it/simulation/command_queue.dart';
import 'package:hook_it/simulation/commands.dart';
import 'package:hook_it/simulation/contact_log.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:hook_it/simulation/game_events.dart';
import 'package:hook_it/simulation/rope_state.dart';
import 'package:hook_it/simulation/rope_state_machine.dart';
import 'package:hook_it/simulation/win_evaluator.dart';
import 'package:hook_it/simulation/win_status.dart';

/// Receives the [GameEvent]s of one attempt, in tick order.
typedef GameEventListener = void Function(GameEvent event);

/// The gameplay rules of one attempt: commands, rope, level objects and the
/// win check, run inside `LevelWorld`'s fixed ticks
/// (docs/03-low-level-design.md §2.2).
///
/// Each tick:
///
/// 1. [applyCommands] drains the [queue] for the tick and feeds every
///    command to the [ropeRules]. Commands the rope rules accept (a
///    transition that is not [RopeTransition.isNone]) are recorded in
///    [log], so `log.moveCount` always equals [moves]. Once the attempt is
///    won or failed, commands are drained and dropped.
/// 2. [preStep] runs the [worldRules] (movers, zones), shortens the rope
///    while reeling, then advances the [hook] and feeds hits and misses to
///    the rope rules.
/// 3. [postStep] runs the [worldRules] first (contacts, hazards, gears,
///    barrels, out of bounds, targets), then cuts the rope when an end body
///    was destroyed or a cutter crosses it, then updates the [win]
///    evaluator. Last, it flushes the tick's [visualEvents] (ADR-0018).
///
/// One instance serves one attempt: a reset builds a new world, new
/// entities and new rules, so there is nothing to clear.
class SimulationRules implements TickRules {
  /// Creates the rules for [entities] built in [world].
  ///
  /// Events go to [onEvent]; commands come from [queue] (a fresh queue when
  /// omitted).
  SimulationRules({
    required this.entities,
    required this.world,
    CommandQueue? queue,
    this.onEvent,
  }) : queue = queue ?? CommandQueue(),
       ropeRules = RopeStateMachine(launcher: entities.launcherRef),
       worldRules = WorldRules(entities, world),
       win = WinEvaluator(
         entities.deliveries,
         requiredPayloads: entities.requiredPayloadIds,
         payloadTags: entities.payloadTags,
       ),
       sweep = HookSweep(world.physicsWorld),
       rope = RopeController(
         world.physicsWorld,
         reelFloor: (a, b) => _leverReelFloor(entities, a, b),
       ) {
    hook = HookProjectile(sweep);
    _effects = RopeEffectRunner(
      rope: rope,
      hook: hook,
      launcherPivot: entities.launcherPosition,
      bodyOf: entities.bodyOf,
      onOtherEffect: _onOtherEffect,
    );
  }

  /// The level's entities.
  final LevelEntities entities;

  /// The world they live in.
  final Forge2DWorld world;

  /// The commands waiting for their tick.
  final CommandQueue queue;

  /// Receives the events of this attempt.
  final GameEventListener? onEvent;

  /// The rope state machine.
  final RopeStateMachine ropeRules;

  /// The level-object rules (movers, zones, hazards, gears, targets).
  final WorldRules worldRules;

  /// The win and fail rules.
  final WinEvaluator win;

  /// The hook sweep resolver, shared with the aim preview.
  final HookSweep sweep;

  /// The physics rope.
  final RopeController rope;

  /// The hook projectile.
  late final HookProjectile hook;

  late final RopeEffectRunner _effects;

  /// The accepted commands of this attempt, for recording a solution.
  final CommandLog log = CommandLog();

  /// The read-only visual event channel of this attempt (ADR-0018).
  ///
  /// Events are recorded during a tick and flushed at the end of
  /// [postStep]. Nothing here reads them back, so they never change the
  /// simulation.
  final VisualEventBus visualEvents = VisualEventBus();

  int _tick = 0;
  int _moves = 0;
  int _gears = 0;
  int? _endTick;

  /// Moves made so far (one per accepted fire, hit or miss; ADR-0011).
  int get moves => _moves;

  /// The tick last begun.
  int get tick => _tick;

  /// Gears collected so far.
  int get gears => _gears;

  /// The outcome so far.
  WinStatus get status => win.status;

  /// The rope's current state.
  RopeState get ropeState => ropeRules.state;

  /// The tick at which the attempt was won or failed, or `null` while it
  /// is in progress.
  int? get endTick => _endTick;

  /// Queues [command] for its tick; returns `false` if the tick has passed.
  bool enqueue(GameCommand command) => queue.enqueue(command);

  @override
  void applyCommands(int tick) {
    _tick = tick;
    final commands = queue.drain(tick);
    if (status is! InProgress) return;
    for (final command in commands) {
      if (command is AimCommand) continue;
      final transition = ropeRules.onCommand(command);
      if (transition.isNone) continue;
      log.record(command);
      _run(transition);
    }
  }

  @override
  void preStep(int tick) {
    _tick = tick;
    worldRules.preStep(tick);
    rope.tickReel();
    switch (hook.preStep(tick)) {
      case HookHit(:final hit):
        _run(ropeRules.onHookHit(hit));
      case HookMissed():
        _run(ropeRules.onHookMissed());
      case HookFlying() || null:
        break;
    }
  }

  @override
  void postStep(int tick) {
    _tick = tick;
    _postStep(tick);
    visualEvents.flush();
  }

  void _postStep(int tick) {
    worldRules.postStep(tick);
    final report = worldRules.lastReport;

    if (visualEvents.hasListeners) _recordWorldEvents(tick, report);
    for (final id in report.gearsCollected) {
      visualEvents.record(GearPickedUp(tick, id));
      _gears++;
      _emit(GearCollected(_gears, entities.gears.length));
    }
    for (final id in report.destroyed.toList()..sort()) {
      _emit(PayloadLost(id, FailReason.requiredPayloadDestroyed));
    }
    for (final id in report.outOfBounds.toList()..sort()) {
      _emit(PayloadLost(id, FailReason.outOfBounds));
    }

    _checkBrokenBranches(report.brokenBranches);
    _checkRopeCut();

    if (status is! InProgress) return;
    final result = win.update(
      tick,
      inTargets: report.inTargets,
      destroyed: report.destroyed,
      outOfBounds: report.outOfBounds,
    );
    switch (result) {
      case Won(:final tick):
        _endTick = tick;
        visualEvents.record(AttemptEnded(tick, won: true));
        _emit(LevelWon(moves: _moves, gears: _gears, tick: tick));
      case Failed(:final reason, :final payloadId):
        _endTick = tick;
        visualEvents.record(AttemptEnded(tick, won: false));
        _emit(LevelFailed(reason, payloadId));
      case InProgress():
        break;
    }
  }

  /// Tells the effects what the world did this tick.
  void _recordWorldEvents(int tick, WorldTickReport report) {
    for (final hit in report.events.whereType<ContactHit>()) {
      final angle = math.atan2(hit.normalY, hit.normalX);
      for (final (self, other, into) in [
        (hit.a, hit.b, angle),
        (hit.b, hit.a, angle + math.pi),
      ]) {
        if (self.kind != EntityKind.payload) continue;
        visualEvents.record(
          PayloadHit(
            tick,
            self.id,
            other,
            speed: hit.approachSpeed,
            x: hit.pointX,
            y: hit.pointY,
            angleRad: into,
          ),
        );
      }
    }
    for (final (id, act) in report.acts) {
      visualEvents.record(MechanismActed(tick, id, act));
    }
    for (final MapEntry(key: id, value: at) in report.removedAt.entries) {
      visualEvents.record(
        PayloadRemoved(
          tick,
          id,
          report.exploded.contains(id)
              ? PayloadEnd.exploded
              : report.outOfBounds.contains(id)
              ? PayloadEnd.outOfBounds
              : PayloadEnd.destroyed,
          x: at.x,
          y: at.y,
        ),
      );
    }
  }

  /// Cuts the rope when it hangs from a branch that snapped this tick
  /// (ADR-0020). The frozen [CutReason] has no branch value; the rope rules
  /// treat every reason alike, and `payloadDestroyed` is the "an end body
  /// gave way" reason.
  void _checkBrokenBranches(List<EntityId> broken) {
    if (broken.isEmpty || !ropeRules.state.isAttached) return;
    if (ropeHangsFromAny(ropeRules.state, broken)) {
      _run(ropeRules.onRopeCut(CutReason.payloadDestroyed));
    }
  }

  /// Whether one end of [state] is the tip of one of the [branches]
  /// (an anchor ref with the branch's id).
  static bool ropeHangsFromAny(RopeState state, Iterable<EntityId> branches) {
    for (final end in [state.endA, state.endB]) {
      if (end != null &&
          end.kind == EntityKind.anchor &&
          branches.contains(end.id)) {
        return true;
      }
    }
    return false;
  }

  void _checkRopeCut() {
    if (!ropeRules.state.isAttached) return;
    if (!rope.isAttached) {
      // An end body was destroyed; Box2D freed the joint with it.
      _run(ropeRules.onRopeCut(CutReason.payloadDestroyed));
      return;
    }
    final cutter = rope.findCutter();
    if (cutter == null) return;
    final isElectric =
        cutter.kind == EntityKind.hazard &&
        entities.hazards[cutter.id]?.def is ElectricDef;
    _run(
      ropeRules.onRopeCut(
        isElectric ? CutReason.electricBarrier : CutReason.hazard,
      ),
    );
  }

  void _run(RopeTransition transition) {
    if (transition.isNone) return;
    _effects.run(transition);
    if (visualEvents.hasListeners) {
      visualEvents.recordAll(ropeVisualEvents(transition, _tick));
    }
    if (transition.from.phase != transition.to.phase) {
      _emit(RopeChanged(transition.to.phase));
    }
  }

  void _onOtherEffect(RopeEffect effect) {
    if (effect is CountMove) {
      _moves++;
      _emit(MoveMade(_moves));
    }
    // PlaySfx: sounds come from the visual events (ADR-0023).
  }

  void _emit(GameEvent event) => onEvent?.call(event);

  /// The reel floor of a rope from [a] to [b]: when [b] is a lever arm, the
  /// shortest rope the arm can satisfy within its limits; otherwise 0.
  static double _leverReelFloor(LevelEntities entities, Body a, Body b) {
    for (final mechanism in entities.mechanisms.values) {
      if (mechanism is LeverComponent && mechanism.body == b) {
        return mechanism.minRopeLengthFrom(a.position);
      }
    }
    return 0;
  }
}
