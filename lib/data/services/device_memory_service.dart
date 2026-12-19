/// Reads the device's physical RAM, to pick the atlas tier
/// (docs/14-art-pipeline.md §5).
library;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Reads how much physical RAM the device has.
abstract interface class DeviceMemoryService {
  /// The device's total physical RAM in megabytes, or `null` when it is
  /// unknown (unsupported platform, or the query failed).
  Future<int?> totalRamMb();
}

/// A [DeviceMemoryService] backed by `device_info_plus`.
///
/// Android reports `ActivityManager.MemoryInfo.totalMem` and iOS
/// `NSProcessInfo.physicalMemory`, both in megabytes
/// (`AndroidDeviceInfo.physicalRamSize`, `IosDeviceInfo.physicalRamSize`).
/// Every other platform, and any error, gives `null`.
class DeviceInfoMemoryService implements DeviceMemoryService {
  /// Creates the service. Tests pass a fake [plugin] and the [platform] to
  /// act as.
  DeviceInfoMemoryService({DeviceInfoPlugin? plugin, this.platform})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  /// The platform to read for, or `null` for [defaultTargetPlatform].
  final TargetPlatform? platform;

  @override
  Future<int?> totalRamMb() async {
    if (kIsWeb) return null;
    try {
      final mb = switch (platform ?? defaultTargetPlatform) {
        TargetPlatform.android => (await _plugin.androidInfo).physicalRamSize,
        TargetPlatform.iOS => (await _plugin.iosInfo).physicalRamSize,
        _ => null,
      };
      return mb != null && mb > 0 ? mb : null;
    } on Object {
      return null;
    }
  }
}

/// A [DeviceMemoryService] that never knows the RAM (tests, and platforms
/// where the density rule alone is enough).
class UnknownDeviceMemoryService implements DeviceMemoryService {
  /// Creates the service.
  const UnknownDeviceMemoryService();

  @override
  Future<int?> totalRamMb() async => null;
}
