import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/data/repositories/settings_repository.dart';

part 'settings_cubit.freezed.dart';

/// Whether settings were loaded.
enum SettingsStatus { initial, ready }

/// The player's settings (ADR-0014).
@freezed
abstract class SettingsState with _$SettingsState {
  /// Creates the state.
  const factory SettingsState({
    @Default(SettingsStatus.initial) SettingsStatus status,
    @Default(Settings()) Settings settings,
  }) = _SettingsState;
}

/// Audio, haptics, reduce motion, left-hand mode and language. Every change
/// is saved at once.
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates the cubit over `repository`.
  SettingsCubit(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;

  /// Loads the saved settings.
  Future<void> load() async {
    final settings = await _repository.load();
    emit(SettingsState(status: SettingsStatus.ready, settings: settings));
  }

  /// Applies [change] to the settings and saves the result.
  Future<void> update(Settings Function(Settings) change) async {
    final settings = change(state.settings);
    emit(state.copyWith(settings: settings));
    await _repository.save(settings);
  }

  /// Sets the sound-effects volume, clamped to 0–1.
  Future<void> setSfxVolume(double volume) =>
      update((s) => s.copyWith(sfxVolume: volume.clamp(0, 1)));

  /// Sets the music volume, clamped to 0–1.
  Future<void> setMusicVolume(double volume) =>
      update((s) => s.copyWith(musicVolume: volume.clamp(0, 1)));

  /// Turns haptics on or off.
  Future<void> setHaptics({required bool enabled}) =>
      update((s) => s.copyWith(haptics: enabled));

  /// Turns reduce motion on or off.
  Future<void> setReduceMotion({required bool enabled}) =>
      update((s) => s.copyWith(reduceMotion: enabled));

  /// Turns left-hand mode on or off.
  Future<void> setLeftHanded({required bool enabled}) =>
      update((s) => s.copyWith(leftHanded: enabled));

  /// Sets the graphics quality tier.
  Future<void> setGraphicsQuality(GraphicsQuality quality) =>
      update((s) => s.copyWith(graphicsQuality: quality));

  /// Sets the language; `null` follows the device.
  Future<void> setLanguage(String? languageCode) =>
      update((s) => s.copyWith(languageCode: languageCode));
}
