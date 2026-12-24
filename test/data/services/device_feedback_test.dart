import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/services/device_feedback.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final vibrations = <Object?>[];

  setUp(() {
    vibrations.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          vibrations.add(call.arguments);
        }
        return null;
      },
    );
    // The audio plugin's channels answer nothing useful, like a device
    // whose sound is broken.
    for (final name in const [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
    ]) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => throw PlatformException(code: 'broken'),
      );
    }
  });

  test('a device without sound never disturbs the game', () async {
    final feedback = DeviceFeedback()
      ..play(Sfx.fire)
      ..loop(Sfx.reel, on: true)
      ..loop(Sfx.reel, on: false)
      ..playMusic('forest')
      ..setActive(active: false)
      ..setActive(active: true)
      ..configure(sfxVolume: 1, musicVolume: 0.5, haptics: true);
    await pumpEventQueue();
    feedback.play(Sfx.fire);
    await pumpEventQueue();
  });

  test('vibrates only when the player wants it', () async {
    final feedback = DeviceFeedback()..pulse(HapticPulse.heavy);
    await pumpEventQueue();
    expect(vibrations, ['HapticFeedbackType.heavyImpact']);
    feedback
      ..configure(sfxVolume: 1, musicVolume: 1, haptics: false)
      ..pulse(HapticPulse.heavy);
    await pumpEventQueue();
    expect(vibrations, hasLength(1));
  });
}
