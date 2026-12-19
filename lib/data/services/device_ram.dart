import 'dart:async';

import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/data/services/device_memory_service.dart';

/// The device's physical RAM, read once at start-up and cached.
///
/// The query starts when this is created and never blocks: [mb] is `null`
/// until it answers, and stays `null` if it fails or takes longer than
/// [kRamQueryTimeout]. Code that can wait (the gameplay atlas preload)
/// awaits [ready] instead.
class DeviceRam {
  /// Starts reading the RAM from [service].
  DeviceRam(DeviceMemoryService service, {Duration timeout = kRamQueryTimeout})
    : ready = _query(service, timeout) {
    unawaited(ready.then((mb) => _mb = mb));
  }

  /// A reading that is already known ([mb] may be `null`: unknown).
  DeviceRam.known(int? mb) : _mb = mb, ready = Future.syncValue(mb);

  int? _mb;

  /// The total physical RAM in megabytes, or `null` while unknown.
  int? get mb => _mb;

  /// Completes with [mb] once the query has answered, failed or timed
  /// out; never completes with an error.
  final Future<int?> ready;

  static Future<int?> _query(
    DeviceMemoryService service,
    Duration timeout,
  ) async {
    // A fresh Future<int?>: a fake may return a Future<int>, whose
    // timeout could not answer null. Synchronous throws land here too.
    Future<int?> read() async => await service.totalRamMb();
    try {
      final mb = await read().timeout(timeout, onTimeout: () => null);
      return mb != null && mb > 0 ? mb : null;
    } on Object {
      return null;
    }
  }
}
