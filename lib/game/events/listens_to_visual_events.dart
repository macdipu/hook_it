import 'package:flame/components.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/game/events/visual_event_bus.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/simulation_rules.dart';

/// A visual component that reacts to the [VisualEvent]s of the attempt it
/// lives in (ADR-0018).
///
/// It subscribes to the attempt's [VisualEventBus] once it is mounted in a
/// `LevelWorld` run by `SimulationRules` (retrying each update until it
/// is), and unsubscribes when removed. Outside a level (tests, previews) it
/// never hears anything. [onVisualEvent] runs at the end of a fixed tick,
/// so it must stay visual only: start timers, add cosmetic components,
/// never touch a body or the rules.
mixin ListensToVisualEvents on Component {
  VisualEventBus? _bus;

  /// The bus this component listens to, or `null` while it has none.
  VisualEventBus? get visualEventBus => _bus;

  /// Handles one event of this component's attempt.
  void onVisualEvent(VisualEvent event);

  void _subscribe() {
    if (_bus != null) return;
    final rules = findParent<LevelWorld>()?.rules;
    if (rules is! SimulationRules) return;
    _bus = rules.visualEvents..addListener(onVisualEvent);
  }

  @override
  void onMount() {
    super.onMount();
    _subscribe();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _subscribe();
  }

  @override
  void onRemove() {
    _bus?.removeListener(onVisualEvent);
    _bus = null;
    super.onRemove();
  }
}
