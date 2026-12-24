import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/data/models/level_result.dart';

part 'player_progress.freezed.dart';
part 'player_progress.g.dart';

/// The cosmetics equipped in each slot; ids from the shop catalogue.
@freezed
abstract class CosmeticLoadout with _$CosmeticLoadout {
  /// Creates a loadout; every slot defaults to the free `default` item.
  const factory CosmeticLoadout({
    @Default('default') String hook,
    @Default('default') String rope,
    @Default('default') String launcher,
    @Default('default') String outfit,
    @Default('default') String deliveryEffect,
  }) = _CosmeticLoadout;

  /// Reads a loadout from JSON.
  factory CosmeticLoadout.fromJson(Map<String, dynamic> json) =>
      _$CosmeticLoadoutFromJson(json);
}

/// Everything saved about the player's progress (ADR-0010), stored as one
/// JSON blob under `progress.v1`.
@freezed
abstract class PlayerProgress with _$PlayerProgress {
  /// Creates player progress.
  const factory PlayerProgress({
    @Default(<String, LevelResult>{}) Map<String, LevelResult> results,
    @Default(0) int coins,
    @Default(<String>{}) Set<String> ownedCosmetics,
    @Default(CosmeticLoadout()) CosmeticLoadout loadout,
    @Default(<String>{}) Set<String> seenMechanics,
    @Default(1) int schemaVersion,
  }) = _PlayerProgress;

  /// Reads player progress from JSON.
  factory PlayerProgress.fromJson(Map<String, dynamic> json) =>
      _$PlayerProgressFromJson(json);
}
