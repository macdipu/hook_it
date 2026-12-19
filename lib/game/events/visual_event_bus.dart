import 'package:hook_it/game/events/visual_event.dart';

/// Receives one [VisualEvent].
typedef VisualEventListener = void Function(VisualEvent event);

/// The visual event channel of one attempt (ADR-0018).
///
/// `SimulationRules` [record]s events during a fixed tick and [flush]es
/// them once at the end of its `postStep`, so listeners see every event of
/// a tick together, after the world has settled. Delivery is synchronous,
/// in record order, on the same frame as the tick.
///
/// A one-way side channel: the simulation never reads it back, and with no
/// listeners (headless replays, fuzzing) [record] keeps nothing. Listeners
/// must be visual only: they may start effects and add cosmetic
/// components, but never touch a body or the rules (AGENTS.md rules 3, 5).
final class VisualEventBus {
  final List<VisualEventListener> _listeners = [];
  final List<VisualEvent> _pending = [];

  /// Whether anything listens.
  bool get hasListeners => _listeners.isNotEmpty;

  /// Events recorded since the last [flush].
  List<VisualEvent> get pending => List.unmodifiable(_pending);

  /// Starts sending events to [listener].
  void addListener(VisualEventListener listener) => _listeners.add(listener);

  /// Stops sending events to [listener].
  void removeListener(VisualEventListener listener) =>
      _listeners.remove(listener);

  /// Queues [event] for the next [flush]; dropped when nothing listens.
  void record(VisualEvent event) {
    if (hasListeners) _pending.add(event);
  }

  /// Queues every event in [events]; see [record].
  void recordAll(Iterable<VisualEvent> events) {
    if (hasListeners) _pending.addAll(events);
  }

  /// Sends the queued events to every listener, in order, and clears the
  /// queue. A listener may add or remove listeners while it runs; that
  /// takes effect from the next event.
  void flush() {
    if (_pending.isEmpty) return;
    final events = List.of(_pending);
    _pending.clear();
    for (final event in events) {
      for (final listener in List.of(_listeners)) {
        listener(event);
      }
    }
  }
}
