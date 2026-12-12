import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/app_state/coin_reward.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';

part 'wallet_cubit.freezed.dart';

/// Whether the balance was loaded.
enum WalletStatus { initial, ready }

/// The coin balance (ADR-0014).
@freezed
abstract class WalletState with _$WalletState {
  /// Creates the state.
  const factory WalletState({
    @Default(WalletStatus.initial) WalletStatus status,
    @Default(0) int coins,
  }) = _WalletState;
}

/// Earns and spends coins through the [ProgressRepository].
class WalletCubit extends Cubit<WalletState> {
  /// Creates the cubit over `repository`.
  WalletCubit(this._repository) : super(const WalletState());

  final ProgressRepository _repository;

  /// Loads the balance.
  Future<void> load() async {
    final progress = await _repository.load();
    emit(WalletState(status: WalletStatus.ready, coins: progress.coins));
  }

  /// Adds [amount] coins from [source]; non-positive amounts are ignored.
  Future<void> earn(int amount, CoinSource source) async {
    if (amount <= 0) return;
    final progress = await _repository.addCoins(amount, source);
    emit(state.copyWith(coins: progress.coins));
  }

  /// Adds every part of [reward], each with its own [CoinSource].
  Future<void> earnReward(CoinReward reward) async {
    await earn(reward.completion, CoinSource.levelComplete);
    await earn(reward.newStars, CoinSource.newStar);
    await earn(reward.perfectBonus, CoinSource.perfectBonus);
    await earn(reward.replay, CoinSource.replay);
  }

  /// Spends [amount] coins on [reason] (for example `hint`) in one write.
  ///
  /// Returns `false` without spending when the balance is too low.
  Future<bool> spendCoins(int amount, String reason) async {
    final progress = await _repository.spendCoins(amount, reason);
    if (progress == null) return false;
    emit(state.copyWith(coins: progress.coins));
    return true;
  }

  /// Spends [price] coins on cosmetic [itemId] and grants it in one write.
  ///
  /// Returns `false` without spending when the balance is too low or the
  /// item is already owned.
  Future<bool> spend(String itemId, int price) async {
    final progress = await _repository.purchase(itemId, price);
    if (progress == null) return false;
    emit(state.copyWith(coins: progress.coins));
    return true;
  }
}
