import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/simulation/contact_log.dart';
import 'package:hook_it/simulation/entity_ref.dart';

void main() {
  const p1 = EntityRef(EntityKind.payload, 'p1');
  const p2 = EntityRef(EntityKind.payload, 'p2');
  const h1 = EntityRef(EntityKind.hazard, 'h1');
  const t1 = EntityRef(EntityKind.target, 't1');

  group('ContactLog', () {
    test('drains in a fixed order regardless of record order', () {
      List<ContactEvent> run(List<ContactEvent> events) {
        final log = ContactLog();
        events.forEach(log.record);
        return log.drain();
      }

      const events = <ContactEvent>[
        SensorEntered(t1, p1),
        ContactHit(p2, p1, 4),
        ContactBegan(p2, h1),
        ContactBegan(p1, h1),
      ];
      final a = run(events);
      final b = run(events.reversed.toList());
      expect(a, b);
      expect(a.map((e) => e.runtimeType), [
        ContactBegan,
        ContactBegan,
        ContactHit,
        SensorEntered,
      ]);
      // h1 < p1 < p2 by id, so (h1,p1) comes before (h1,p2).
      expect(a.first.a, p1);
    });

    test('drain empties the log', () {
      final log = ContactLog()..record(const ContactBegan(p1, h1));
      expect(log.isEmpty, isFalse);
      log.drain();
      expect(log.isEmpty, isTrue);
    });
  });

  test('EntityRef compares by value and sorts by id', () {
    expect(const EntityRef(EntityKind.payload, 'p1'), p1);
    expect([p2, h1, p1]..sort(), [h1, p1, p2]);
  });
}
