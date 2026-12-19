import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/services/device_memory_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlugin extends Mock implements DeviceInfoPlugin;

class _MockAndroidInfo extends Mock implements AndroidDeviceInfo;

class _MockIosInfo extends Mock implements IosDeviceInfo;

void main() {
  late _MockPlugin plugin;

  setUp(() => plugin = _MockPlugin());

  DeviceInfoMemoryService on(TargetPlatform platform) =>
      DeviceInfoMemoryService(plugin: plugin, platform: platform);

  group('DeviceInfoMemoryService', () {
    test('reads physicalRamSize on Android', () async {
      final info = _MockAndroidInfo();
      when(() => info.physicalRamSize).thenReturn(3712);
      when(() => plugin.androidInfo).thenAnswer((_) async => info);

      expect(await on(TargetPlatform.android).totalRamMb(), 3712);
    });

    test('reads physicalRamSize on iOS', () async {
      final info = _MockIosInfo();
      when(() => info.physicalRamSize).thenReturn(5843);
      when(() => plugin.iosInfo).thenAnswer((_) async => info);

      expect(await on(TargetPlatform.iOS).totalRamMb(), 5843);
    });

    test('other platforms are unknown and never query', () async {
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(await on(platform).totalRamMb(), isNull);
      }
      verifyZeroInteractions(plugin);
    });

    test('a failed query is unknown', () async {
      when(() => plugin.androidInfo).thenThrow(PlatformException(code: 'x'));

      expect(await on(TargetPlatform.android).totalRamMb(), isNull);
    });

    test('a non-positive reading is unknown', () async {
      final info = _MockAndroidInfo();
      when(() => info.physicalRamSize).thenReturn(0);
      when(() => plugin.androidInfo).thenAnswer((_) async => info);

      expect(await on(TargetPlatform.android).totalRamMb(), isNull);
    });
  });

  test('UnknownDeviceMemoryService knows nothing', () async {
    expect(await const UnknownDeviceMemoryService().totalRamMb(), isNull);
  });
}
