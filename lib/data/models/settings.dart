import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings.freezed.dart';
part 'settings.g.dart';

/// Graphics quality tier (docs/14-art-pipeline.md §5); `auto` detects it.
enum GraphicsQuality { auto, low, standard, high }

/// Player settings (docs/06-controls-and-ux.md §3).
@freezed
abstract class Settings with _$Settings {
  /// Creates settings with the defaults for a fresh install.
  const factory Settings({
    @Default(1) double sfxVolume,
    @Default(0.8) double musicVolume,
    @Default(true) bool haptics,
    @Default(false) bool reduceMotion,
    @Default(false) bool leftHanded,
    @Default(GraphicsQuality.auto) GraphicsQuality graphicsQuality,
    String? languageCode,
    @Default(1) int schemaVersion,
  }) = _Settings;

  /// Reads settings from JSON.
  factory Settings.fromJson(Map<String, dynamic> json) =>
      _$SettingsFromJson(json);
}
