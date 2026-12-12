import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/simulation/command_queue.dart';
import 'package:hook_it/simulation/commands.dart';

void main() {
  group('CommandQueue', () {
    late CommandQueue q;
    setUp(() => q = CommandQueue());

    test('starts empty', () {
      expect(q.isEmpty, isTrue);
      expect(q.length, 0);
      expect(q.lastDrainedTick, -1);
      expect(q.drain(0), isEmpty);
    });

    test('drain returns only that tick, in insertion order', () {
      expect(q.enqueue(const ReelStopCommand(2)), isTrue);
      expect(q.enqueue(const FireCommand(1, 0.5)), isTrue);
      expect(q.enqueue(const ReleaseCommand(1)), isTrue);
      expect(q.enqueue(const AimCommand(1, 0.2)), isTrue);
      expect(q.length, 4);

      expect(q.drain(1), const [
        FireCommand(1, 0.5),
        ReleaseCommand(1),
        AimCommand(1, 0.2),
      ]);
      expect(q.length, 1);
      expect(q.drain(2), const [ReelStopCommand(2)]);
      expect(q.isEmpty, isTrue);
    });

    test('drained lists are unmodifiable', () {
      q.enqueue(const ReleaseCommand(1));
      expect(
        () => q.drain(1).add(const ReleaseCommand(1)),
        throwsUnsupportedError,
      );
    });

    test('rejects commands for ticks already drained', () {
      q.drain(5);
      expect(q.enqueue(const ReleaseCommand(5)), isFalse);
      expect(q.enqueue(const ReleaseCommand(3)), isFalse);
      expect(q.droppedCount, 2);
      expect(q.isEmpty, isTrue);
      expect(q.enqueue(const ReleaseCommand(6)), isTrue);
    });

    test('drops leftovers when drain skips ticks', () {
      q
        ..enqueue(const ReleaseCommand(1))
        ..enqueue(const ReleaseCommand(2))
        ..enqueue(const ReleaseCommand(4));
      expect(q.drain(3), isEmpty);
      expect(q.droppedCount, 2);
      expect(q.drain(4), const [ReleaseCommand(4)]);
    });

    test('lastDrainedTick never moves backwards', () {
      q
        ..drain(5)
        ..drain(2);
      expect(q.lastDrainedTick, 5);
    });

    test('clear empties the queue and resets the tick', () {
      q
        ..enqueue(const ReleaseCommand(3))
        ..drain(2)
        ..enqueue(const ReleaseCommand(1))
        ..clear();
      expect(q.isEmpty, isTrue);
      expect(q.lastDrainedTick, -1);
      expect(q.droppedCount, 0);
      expect(q.enqueue(const ReleaseCommand(0)), isTrue);
    });
  });
}
