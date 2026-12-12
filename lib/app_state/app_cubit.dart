import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';

part 'app_cubit.freezed.dart';

/// Whether the app finished booting.
enum AppStatus { booting, ready }

/// App-wide flags (ADR-0014).
@freezed
abstract class AppState with _$AppState {
  /// Creates the state.
  const factory AppState({
    @Default(AppStatus.booting) AppStatus status,

    /// Whether this looks like a first run (no level ever completed).
    @Default(false) bool firstRun,

    /// When this session started; feeds the interstitial grace period.
    DateTime? sessionStartedAt,
  }) = _AppState;
}

/// Boot and first-run flags. Consent arrives with the ads work (WP G).
class AppCubit extends Cubit<AppState> {
  /// Creates the cubit; [now] is injectable for tests.
  AppCubit(this._progress, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const AppState());

  final ProgressRepository _progress;
  final DateTime Function() _now;

  /// Loads the flags and marks the app ready.
  Future<void> boot() async {
    final startedAt = _now();
    final progress = await _progress.load();
    emit(
      AppState(
        status: AppStatus.ready,
        firstRun: progress.results.isEmpty,
        sessionStartedAt: startedAt,
      ),
    );
  }
}
