import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/events/visual_event.dart';
import 'package:hook_it/game/events/visual_event_bus.dart';

void main() {
  test('keeps nothing while nothing listens', () {
    final bus = VisualEventBus()
      ..record(const ShotMissed(1))
      ..recordAll(const [ShotMissed(2)]);
    expect(bus.hasListeners, isFalse);
    expect(bus.pending, isEmpty);
    bus.flush();
  });

  test('delivers recorded events on flush, in order, once', () {
    final heard = <VisualEvent>[];
    final bus = VisualEventBus()
      ..addListener(heard.add)
      ..record(const HookFired(1, 0.5))
      ..recordAll(const [ShotMissed(1), GearPickedUp(1, 'g1')]);
    expect(heard, isEmpty);
    expect(bus.pending, hasLength(3));
    bus.flush();
    expect(heard.map((e) => e.runtimeType), [
      HookFired,
      ShotMissed,
      GearPickedUp,
    ]);
    expect(bus.pending, isEmpty);
    bus.flush();
    expect(heard, hasLength(3));
  });

  test('a removed listener hears nothing more', () {
    final heard = <VisualEvent>[];
    final bus = VisualEventBus()
      ..addListener(heard.add)
      ..record(const ShotMissed(1))
      ..flush()
      ..removeListener(heard.add)
      ..record(const ShotMissed(2))
      ..flush();
    expect(heard, hasLength(1));
    expect(bus.hasListeners, isFalse);
  });

  test('a listener may unsubscribe while events are delivered', () {
    final bus = VisualEventBus();
    final heard = <VisualEvent>[];
    void once(VisualEvent e) {
      heard.add(e);
      bus.removeListener(once);
    }

    bus
      ..addListener(once)
      ..addListener((_) {})
      ..record(const ShotMissed(1))
      ..record(const ShotMissed(2))
      ..flush();
    expect(heard, hasLength(1));
  });
}
