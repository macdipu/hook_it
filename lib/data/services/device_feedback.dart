import 'dart:async';

import 'package:flame_audio/flame_audio.dart'
    show
        AssetSource,
        AudioContext,
        AudioContextConfig,
        AudioContextConfigFocus,
        AudioPlayer,
        PlayerMode,
        ReleaseMode;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';

/// Plays sounds, music and vibrations on the device (ADR-0023).
///
/// One low-latency player per sound file, loaded once by [load]; a sound
/// asked for before it has loaded is skipped. Nothing here may disturb the
/// game: every platform error is swallowed (and reported in debug builds).
class DeviceFeedback implements FeedbackDevice {
  /// Creates the device; call [load] once at startup.
  DeviceFeedback();

  static const _musicWhileWinning = 0.25;
  static const _winSeconds = 2;
  static const _successGap = Duration(milliseconds: 130);

  /// A game does not stop the player's own music, and its sounds must not
  /// stop its own.
  static final AudioContext _shared = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
  ).build();

  final Map<String, AudioPlayer> _voices = {};
  final Map<Sfx, int> _take = {};
  final Set<Sfx> _looping = {};
  // Made by its first command, which then also handles a failure to make it.
  late final AudioPlayer _music = AudioPlayer(playerId: 'music');

  double _sfxVolume = 1;
  double _musicVolume = 1;
  bool _haptics = true;
  bool _active = true;
  double _duck = 1;
  Timer? _duckTimer;
  String? _track;
  Future<void> _musicQueue = Future.value();

  /// Loads every sound, one after the other so the first screens stay smooth.
  Future<void> load() async {
    await _guard(() => AudioPlayer.global.setAudioContext(_shared));
    for (final sfx in Sfx.values) {
      for (final file in sfx.files) {
        await _guard(() async {
          final player = AudioPlayer(playerId: 'sfx_$file');
          await player.setPlayerMode(PlayerMode.lowLatency);
          await player.setReleaseMode(
            sfx == Sfx.reel ? ReleaseMode.loop : ReleaseMode.stop,
          );
          await player.setSource(AssetSource('audio/sfx/$file.wav'));
          _voices[file] = player;
        });
      }
    }
  }

  @override
  void configure({
    required double sfxVolume,
    required double musicVolume,
    required bool haptics,
  }) {
    _sfxVolume = sfxVolume;
    _haptics = haptics;
    if (musicVolume == _musicVolume) return;
    _musicVolume = musicVolume;
    _syncMusic();
  }

  @override
  void play(Sfx sfx, {double volume = 1}) {
    if (!_active || _sfxVolume <= 0) return;
    final take = _take[sfx] = ((_take[sfx] ?? -1) + 1) % sfx.variants;
    final voice = _voices[sfx.files[take]];
    if (voice == null) return;
    if (sfx == Sfx.win) _duckMusic();
    unawaited(
      _guard(() async {
        // A finished low-latency player only starts again after a stop.
        await voice.stop();
        await voice.setVolume(volume * _sfxVolume);
        await voice.resume();
      }),
    );
  }

  @override
  void loop(Sfx sfx, {required bool on}) {
    final voice = _voices[sfx.files.first];
    if (on) {
      if (voice == null || !_active || _sfxVolume <= 0) return;
      if (!_looping.add(sfx)) return;
    } else if (!_looping.remove(sfx)) {
      return;
    }
    unawaited(
      _guard(() async {
        if (on) await voice!.setVolume(_sfxVolume);
        // The wish may have changed while the device was busy.
        await (_looping.contains(sfx) ? voice!.resume() : voice!.stop());
      }),
    );
  }

  @override
  void pulse(HapticPulse pulse) {
    if (!_haptics || !_active) return;
    unawaited(
      _guard(() async {
        switch (pulse) {
          case HapticPulse.light:
            await HapticFeedback.lightImpact();
          case HapticPulse.medium:
            await HapticFeedback.mediumImpact();
          case HapticPulse.heavy:
            await HapticFeedback.heavyImpact();
          case HapticPulse.success:
            await HapticFeedback.mediumImpact();
            await Future<void>.delayed(_successGap);
            await HapticFeedback.heavyImpact();
        }
      }),
    );
  }

  @override
  void playMusic(String track) {
    if (track == _track) return;
    _track = track;
    _queueMusic(() async {
      if (_track != track) return;
      await _music.stop();
      // Its own, in case it was made before the global one was set.
      await _music.setAudioContext(_shared);
      await _music.setReleaseMode(ReleaseMode.loop);
      try {
        await _music.setSource(AssetSource('audio/music/$track.m4a'));
      } on Object {
        await _music.setSource(AssetSource('audio/music/$kMenuMusic.m4a'));
      }
      await _applyMusic();
    });
  }

  @override
  void setActive({required bool active}) {
    if (active == _active) return;
    _active = active;
    if (!active) {
      for (final sfx in _looping.toList()) {
        loop(sfx, on: false);
      }
    }
    _syncMusic();
  }

  void _duckMusic() {
    _duckTimer?.cancel();
    _duck = _musicWhileWinning;
    _syncMusic();
    _duckTimer = Timer(const Duration(seconds: _winSeconds), () {
      _duck = 1;
      _syncMusic();
    });
  }

  void _syncMusic() => _queueMusic(_applyMusic);

  Future<void> _applyMusic() async {
    if (_track == null) return;
    final volume = _musicVolume * _duck;
    if (!_active || volume <= 0) {
      await _music.pause();
      return;
    }
    await _music.setVolume(volume);
    await _music.resume();
  }

  /// Runs music commands one after the other, so quick changes of screen
  /// cannot overlap.
  void _queueMusic(Future<void> Function() command) =>
      _musicQueue = _musicQueue.then((_) => _guard(command));

  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Feedback failed: $error');
    }
  }
}
