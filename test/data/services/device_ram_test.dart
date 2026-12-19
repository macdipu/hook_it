import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/services/device_ram.dart';
import 'package:mocktail/mocktail.dart';

import '../../app/helpers/mocks.dart';

void main() {
  late MockDeviceMemoryService service;

  setUp(() => service = MockDeviceMemoryService());

  group('DeviceRam', () {
    test('caches the reading once the query answers', () async {
      when(service.totalRamMb).thenAnswer((_) async => 3712);
      final ram = DeviceRam(service);

      expect(ram.mb, isNull, reason: 'never blocks: unknown until answered');
      expect(await ram.ready, 3712);
      expect(ram.mb, 3712);
      expect(await ram.ready, 3712);
      verify(service.totalRamMb).called(1);
    });

    test('an unknown reading stays null', () async {
      when(service.totalRamMb).thenAnswer((_) async => null);
      final ram = DeviceRam(service);

      expect(await ram.ready, isNull);
      expect(ram.mb, isNull);
    });

    test('a failed query is null, not an error', () async {
      when(service.totalRamMb).thenAnswer((_) async => throw StateError('x'));
      expect(await DeviceRam(service).ready, isNull);

      when(service.totalRamMb).thenThrow(StateError('sync'));
      expect(await DeviceRam(service).ready, isNull);
    });

    test('a non-positive reading is null', () async {
      when(service.totalRamMb).thenAnswer((_) async => -1);
      expect(await DeviceRam(service).ready, isNull);
    });

    test('a slow query times out to null', () async {
      final never = Completer<int?>();
      when(service.totalRamMb).thenAnswer((_) => never.future);
      final ram = DeviceRam(service, timeout: const Duration(milliseconds: 5));

      expect(await ram.ready, isNull);
      // A late answer is ignored.
      never.complete(1024);
      await Future<void>.delayed(Duration.zero);
      expect(ram.mb, isNull);
    });

    test('known readings are available at once', () async {
      expect(DeviceRam.known(2048).mb, 2048);
      expect(await DeviceRam.known(2048).ready, 2048);
      expect(DeviceRam.known(null).mb, isNull);
    });
  });
}
