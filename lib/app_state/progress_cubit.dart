import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/core/constants/flags.dart';
import 'package:hook_it/data/models/level_result.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';
import 'package:hook_it/levels/level_repository.dart';
import 'package:hook_it/levels/model/level_manifest.dart';

part 'progress_cubit.freezed.dart';

/// Loading state of [ProgressCubit].
enum ProgressStatus { initial, loading, ready, failure }

/// Level results and the world/level unlock rules (ADR-0014).
@freezed
abstract class ProgressState with _$ProgressState {
  /// Creates the state.
  const factory ProgressState({
    @Default(ProgressStatus.initial) ProgressStatus status,
    @Default(<String, LevelResult>{}) Map<String, LevelResult> results,
    @Default(<String>{}) Set<String> seenMechanics,
    LevelManifest? manifest,
  }) = _ProgressState;

  const ProgressState._();

  /// Stars earned across all levels.
  int get totalStars => results.values.fold(0, (sum, r) => sum + r.stars);

  /// The best result for [levelId], or `null` if never completed.
  LevelResult? resultFor(String levelId) => results[levelId];

  /// The world [worldId] from the manifest, or `null`.
  WorldEntry? world(String worldId) {
    for (final world in manifest?.worlds ?? const <WorldEntry>[]) {
      if (world.id == worldId) return world;
    }
    return null;
  }

  /// The world containing [levelId], or `null`.
  WorldEntry? worldOfLevel(String levelId) {
    for (final world in manifest?.worlds ?? const <WorldEntry>[]) {
      if (world.levels.contains(levelId)) return world;
    }
    return null;
  }

  /// Whether [world] is unlocked: [totalStars] reaches its `unlockStars`
  /// (always, in an `UNLOCK_ALL` debug build).
  bool isWorldUnlocked(WorldEntry world) =>
      kUnlockAll || totalStars >= world.unlockStars;

  /// Whether [levelId] in [world] is playable: the world is unlocked and it
  /// is the first level or the one before it was completed.
  bool isLevelUnlocked(WorldEntry world, String levelId) {
    if (!isWorldUnlocked(world)) return false;
    if (kUnlockAll) return world.levels.contains(levelId);
    final index = world.levels.indexOf(levelId);
    if (index < 0) return false;
    return index == 0 || results.containsKey(world.levels[index - 1]);
  }

  /// The level after [levelId] in manifest order (crossing into the next
  /// world), or `null` for the last level.
  String? nextLevelId(String levelId) {
    final all = [
      for (final w in manifest?.worlds ?? <WorldEntry>[]) ...w.levels,
    ];
    final index = all.indexOf(levelId);
    if (index < 0 || index + 1 >= all.length) return null;
    return all[index + 1];
  }
}

/// Exposes saved level results and the manifest to the UI.
class ProgressCubit extends Cubit<ProgressState> {
  /// Creates the cubit.
  ProgressCubit({required this._progress, required this._levels})
    : super(const ProgressState());

  final ProgressRepository _progress;
  final LevelRepository _levels;

  /// Loads the results and the manifest.
  Future<void> load() async {
    emit(state.copyWith(status: ProgressStatus.loading));
    try {
      final progress = await _progress.load();
      final manifest = await _levels.manifest();
      emit(
        ProgressState(
          status: ProgressStatus.ready,
          results: progress.results,
          seenMechanics: progress.seenMechanics,
          manifest: manifest,
        ),
      );
    } on Object catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failure));
      addError(error, stackTrace);
    }
  }

  /// Saves [result]; the repository keeps the best per level.
  Future<void> recordResult(LevelResult result) async {
    final progress = await _progress.saveResult(result);
    emit(state.copyWith(results: progress.results));
  }

  /// Remembers that the player was told about [mechanics].
  Future<void> markMechanicsSeen(Set<String> mechanics) async {
    final progress = await _progress.markMechanicsSeen(mechanics);
    emit(state.copyWith(seenMechanics: progress.seenMechanics));
  }
}
