// WP Y Rive spike (docs/14 §4, ADR-0019). Throwaway benchmark, not app code.
//
// Draws N Hookie stand-ins as either rendered sprite clips (the hookie_spike
// atlas, the way lib/game/render draws atlas frames) or Rive artboards
// (flame_rive RiveComponent, Flutter-canvas renderer), and logs Flutter
// FrameTiming build/raster times per scenario.
//
// Run: flutter run --profile -d windows   (or --release / --debug; see README)
// Optional: --dart-define=SCENARIOS=sprite:1,rive:1,...  --dart-define=SECONDS=6
import 'dart:async';
import 'dart:convert';
import 'dart:io' as io show File;
import 'dart:io' show ProcessInfo, exit, Platform;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_rive/flame_rive.dart' as rv;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _scenarioSpec = String.fromEnvironment(
  'SCENARIOS',
  defaultValue: 'sprite:1,sprite:10,sprite:50,rive:1,rive:10,rive:50,parts:1,parts:10,parts:50',
);
const _seconds = int.fromEnvironment('SECONDS', defaultValue: 6);
const _warmupSeconds = 1.5;

/// On-screen box per instance, logical px. Hookie is about 1 m tall and the
/// game draws 64–128 px/m, so 96 px is representative.
const _box = 96.0;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ok = await rv.RiveNative.init();
  debugPrint(
    'SPIKE riveNativeInit=$ok platform=${Platform.operatingSystem} '
    'mode=${kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug'}',
  );
  runApp(GameWidget(game: SpikeGame()));
}

class _Scenario {
  _Scenario(this.kind, this.count);
  final String kind;
  final int count;
  @override
  String toString() => '$kind:$count';
}

List<_Scenario> _parse(String spec) => [
  for (final s in spec.split(','))
    _Scenario(s.split(':')[0].trim(), int.parse(s.split(':')[1])),
];

class SpikeGame extends FlameGame {
  late final ui.Image _atlasImage;
  late final List<Rect> _src;
  late final List<Offset> _offset;
  double _sourceSize = 1;

  /// 'rive' = vector rig (character.riv), 'parts' = image-parts rig (parts.riv).
  final _riveFiles = <String, rv.File>{};

  final _timings = <FrameTiming>[];
  final _updateUs = <int>[];
  final _renderUs = <int>[];
  final _results = <Map<String, Object>>[];
  final _sw = Stopwatch();
  late final List<_Scenario> _scenarios = _parse(_scenarioSpec);
  int _index = -1;
  double _elapsed = 0;
  bool _measuring = false;
  final _instances = <Component>[];

  @override
  ui.Color backgroundColor() => const ui.Color(0xFF2B3A4A);

  @override
  Future<void> onLoad() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/hookie/hookie_spike.atlas.json'),
    ) as Map<String, dynamic>;
    final frames = json['frames'] as Map<String, dynamic>;
    final clip =
        (((json['meta'] as Map)['clips'] as Map)['common_hookie_idle_blink']
                as Map)['frames']
            as List;
    _src = [];
    _offset = [];
    for (final name in clip) {
      final f = frames[name] as Map<String, dynamic>;
      double d(String k) => (f[k] as num).toDouble();
      _src.add(Rect.fromLTWH(d('x'), d('y'), d('w'), d('h')));
      _offset.add(Offset(d('offsetX'), d('offsetY')));
      _sourceSize = d('sourceW');
    }
    images.prefix = 'assets/';
    _atlasImage = await images.load('hookie/hookie_spike.atlas.png');

    for (final kind in const ['rive', 'parts']) {
      final name = kind == 'rive' ? 'character' : 'parts';
      final file = (await rv.File.asset(
        'assets/rive/$name.riv',
        riveFactory: rv.Factory.flutter,
      ))!;
      _riveFiles[kind] = file;
      final probe = file.defaultArtboard()!;
      debugPrint(
        'SPIKE riv $name artboard="${probe.name}" '
        'bounds=${probe.bounds.width}x${probe.bounds.height} '
        'animations=${probe.animationCount()} '
        'stateMachines=${probe.stateMachineCount()}',
      );
      probe.dispose();
    }

    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _next();
  }

  void _onTimings(List<FrameTiming> t) {
    if (_measuring) _timings.addAll(t);
  }

  void _next() {
    if (_index >= 0) _report();
    removeAll(_instances);
    _instances.clear();
    _index++;
    if (_index >= _scenarios.length) {
      debugPrint('SPIKE done ${jsonEncode(_results)}');
      if (!kIsWeb && Platform.isWindows) {
        io.File('spike_results.json').writeAsStringSync(jsonEncode(_results));
      }
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
        Future<void>.delayed(const Duration(seconds: 1), () => exit(0));
      }
      return;
    }
    final s = _scenarios[_index];
    final cols = math.max(1, (size.x / _box).floor());
    for (var i = 0; i < s.count; i++) {
      final pos = Vector2((i % cols) * _box, (i ~/ cols) * _box);
      final c = s.kind != 'sprite'
          ? _riveInstance(_riveFiles[s.kind]!, pos)
          : SpriteClip(
              _atlasImage,
              _src,
              _offset,
              _sourceSize,
              24,
              phase: i * 0.37,
              position: pos,
            );
      _instances.add(c);
    }
    addAll(_instances);
    _elapsed = 0;
    _measuring = false;
    _timings.clear();
    _updateUs.clear();
    _renderUs.clear();
  }

  Component _riveInstance(rv.File file, Vector2 pos) {
    // One artboard (and animation/state machine) instance per character.
    final artboard = file.defaultArtboard()!;
    final sm = artboard.defaultStateMachine();
    return HookieRive(
      artboard: artboard,
      stateMachine: sm,
      animation: sm == null && artboard.animationCount() > 0
          ? artboard.animationAt(0)
          : null,
      position: pos,
      size: Vector2.all(_box),
    );
  }

  @override
  void update(double dt) {
    _sw
      ..reset()
      ..start();
    super.update(dt);
    _sw.stop();
    if (_measuring) _updateUs.add(_sw.elapsedMicroseconds);
    if (_index < 0 || _index >= _scenarios.length) return;
    _elapsed += dt;
    if (!_measuring && _elapsed >= _warmupSeconds) {
      _measuring = true;
      _timings.clear();
    }
    if (_elapsed >= _warmupSeconds + _seconds) _next();
  }

  @override
  void render(ui.Canvas canvas) {
    _sw
      ..reset()
      ..start();
    super.render(canvas);
    _sw.stop();
    if (_measuring) _renderUs.add(_sw.elapsedMicroseconds);
  }

  void _report() {
    final s = _scenarios[_index];
    double pct(List<int> us, double p) {
      if (us.isEmpty) return double.nan;
      final l = [...us]..sort();
      return l[((l.length - 1) * p).round()] / 1000.0;
    }

    final build = [for (final t in _timings) t.buildDuration.inMicroseconds];
    final raster = [for (final t in _timings) t.rasterDuration.inMicroseconds];
    String f(double v) => v.toStringAsFixed(2);
    final r = <String, Object>{
      'scenario': '$s',
      'frames': _timings.length,
      'build_p50': f(pct(build, .5)),
      'build_p90': f(pct(build, .9)),
      'raster_p50': f(pct(raster, .5)),
      'raster_p90': f(pct(raster, .9)),
      'flame_update_p50': f(pct(_updateUs, .5)),
      'flame_render_p50': f(pct(_renderUs, .5)),
      'flame_render_p90': f(pct(_renderUs, .9)),
      'rss_mb': (ProcessInfo.currentRss / (1024 * 1024)).round(),
    };
    _results.add(r);
    debugPrint('SPIKE result ${jsonEncode(r)}');
  }
}

/// A rendered sprite clip: one atlas frame per tick of [fps], drawn at its
/// trim offset inside the untrimmed source box, scaled to [_box].
class SpriteClip extends PositionComponent {
  SpriteClip(
    this.image,
    this.src,
    this.offset,
    this.sourceSize,
    this.fps, {
    double phase = 0,
    super.position,
  }) : _t = phase,
       super(size: Vector2.all(_box));

  final ui.Image image;
  final List<Rect> src;
  final List<Offset> offset;
  final double sourceSize;
  final double fps;
  double _t;
  final _paint = ui.Paint()..filterQuality = ui.FilterQuality.low;

  @override
  void update(double dt) => _t += dt;

  @override
  void render(ui.Canvas canvas) {
    final i = (_t * fps).floor() % src.length;
    final k = _box / sourceSize;
    final s = src[i];
    final o = offset[i];
    canvas.drawImageRect(
      image,
      s,
      Rect.fromLTWH(o.dx * k, o.dy * k, s.width * k, s.height * k),
      _paint,
    );
  }
}

/// RiveComponent that also plays a linear animation when the file has no
/// state machine (RiveComponent alone only advances the artboard).
class HookieRive extends rv.RiveComponent {
  HookieRive({
    required super.artboard,
    super.stateMachine,
    this.animation,
    super.position,
    super.size,
  });

  final rv.Animation? animation;

  @override
  void update(double dt) {
    if (stateMachine == null && animation != null) {
      animation!.advanceAndApply(dt);
    } else {
      super.update(dt);
    }
  }

  @override
  void onRemove() {
    stateMachine?.dispose();
    animation?.dispose();
    artboard.dispose();
    super.onRemove();
  }
}
