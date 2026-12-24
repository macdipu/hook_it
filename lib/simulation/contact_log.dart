/// Contact events recorded after each physics step (ADR-0017,
/// docs/03-low-level-design.md §2.9).
library;

import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// A contact or sensor event between two entities, read from Box2D after
/// the step. Never change the world while recording these.
@immutable
sealed class ContactEvent {
  const ContactEvent(this.a, this.b);

  /// The first entity; for sensor events, the sensor.
  final EntityRef a;

  /// The second entity; for sensor events, the visitor.
  final EntityRef b;

  /// The processing order within one tick; lower runs first.
  int get _order;
}

/// Two solid shapes started touching.
final class ContactBegan extends ContactEvent {
  /// Creates the event.
  const ContactBegan(super.a, super.b);

  @override
  int get _order => 0;
}

/// Two solid shapes stopped touching.
final class ContactEnded extends ContactEvent {
  /// Creates the event.
  const ContactEnded(super.a, super.b);

  @override
  int get _order => 1;
}

/// Two shapes hit each other faster than the world's hit threshold.
final class ContactHit extends ContactEvent {
  /// Creates the event.
  const ContactHit(
    super.a,
    super.b,
    this.approachSpeed, {
    this.pointX = 0,
    this.pointY = 0,
    this.normalX = 0,
    this.normalY = 0,
  });

  /// The closing speed in m/s (Box2D v3 reports speed, not impulse).
  final double approachSpeed;

  /// Where they met, in metres. For effects only, like the normal: no rule
  /// reads them.
  final double pointX;

  /// See [pointX].
  final double pointY;

  /// The unit direction from [a] to [b].
  final double normalX;

  /// See [normalX].
  final double normalY;

  @override
  int get _order => 2;
}

/// A visitor entered a sensor (target, gear, zone, hazard sensor).
final class SensorEntered extends ContactEvent {
  /// Creates the event for visitor [b] entering sensor [a].
  const SensorEntered(super.a, super.b);

  @override
  int get _order => 3;
}

/// A visitor left a sensor.
final class SensorExited extends ContactEvent {
  /// Creates the event for visitor [b] leaving sensor [a].
  const SensorExited(super.a, super.b);

  @override
  int get _order => 4;
}

/// The contact events of one tick, recorded in `postStep` and drained in a
/// deterministic order.
class ContactLog {
  final List<ContactEvent> _events = [];

  /// Whether nothing was recorded since the last [drain].
  bool get isEmpty => _events.isEmpty;

  /// Records one event.
  void record(ContactEvent event) => _events.add(event);

  /// Returns the recorded events sorted by event type, then by the ordered
  /// entity pair, and clears the log.
  ///
  /// Box2D reports events in an order that depends on internal ids, so
  /// sorting keeps processing identical between runs.
  List<ContactEvent> drain() {
    final sorted = [..._events]..sort(_compare);
    _events.clear();
    return sorted;
  }

  static int _compare(ContactEvent x, ContactEvent y) {
    final byType = x._order.compareTo(y._order);
    if (byType != 0) return byType;
    final (xLo, xHi) = _ordered(x);
    final (yLo, yHi) = _ordered(y);
    final byLo = xLo.compareTo(yLo);
    return byLo != 0 ? byLo : xHi.compareTo(yHi);
  }

  static (EntityRef, EntityRef) _ordered(ContactEvent e) =>
      e.a.compareTo(e.b) <= 0 ? (e.a, e.b) : (e.b, e.a);
}
