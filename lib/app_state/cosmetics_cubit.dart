import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/repositories/progress_repository.dart';

part 'cosmetics_cubit.freezed.dart';

/// A loadout slot.
enum CosmeticSlot { hook, rope, launcher, outfit, deliveryEffect }

/// Whether cosmetics were loaded.
enum CosmeticsStatus { initial, ready }

/// The id of the free item every slot starts with.
const String kDefaultCosmeticId = 'default';

/// Owned cosmetics and the equipped loadout (ADR-0014). Read by visual-only
/// Flame components through `flame_bloc`.
@freezed
abstract class CosmeticsState with _$CosmeticsState {
  /// Creates the state.
  const factory CosmeticsState({
    @Default(CosmeticsStatus.initial) CosmeticsStatus status,
    @Default(<String>{}) Set<String> owned,
    @Default(CosmeticLoadout()) CosmeticLoadout loadout,
  }) = _CosmeticsState;

  const CosmeticsState._();

  /// Whether [itemId] can be equipped (owned, or the free default).
  bool isOwned(String itemId) =>
      itemId == kDefaultCosmeticId || owned.contains(itemId);
}

/// Buys and equips cosmetics.
class CosmeticsCubit extends Cubit<CosmeticsState> {
  /// Creates the cubit; purchases spend through `wallet`.
  CosmeticsCubit({
    required this._repository,
    required this._wallet,
  }) : super(const CosmeticsState());

  final ProgressRepository _repository;
  final WalletCubit _wallet;

  /// Loads owned items and the loadout.
  Future<void> load() async {
    final progress = await _repository.load();
    emit(
      CosmeticsState(
        status: CosmeticsStatus.ready,
        owned: progress.ownedCosmetics,
        loadout: progress.loadout,
      ),
    );
  }

  /// Buys [itemId] for [price] coins; returns whether it was bought.
  Future<bool> purchase(String itemId, int price) async {
    if (!await _wallet.spend(itemId, price)) return false;
    emit(state.copyWith(owned: {...state.owned, itemId}));
    return true;
  }

  /// Equips [itemId] in [slot]; returns `false` if it is not owned.
  Future<bool> equip(CosmeticSlot slot, String itemId) async {
    if (!state.isOwned(itemId)) return false;
    final current = state.loadout;
    final loadout = switch (slot) {
      CosmeticSlot.hook => current.copyWith(hook: itemId),
      CosmeticSlot.rope => current.copyWith(rope: itemId),
      CosmeticSlot.launcher => current.copyWith(launcher: itemId),
      CosmeticSlot.outfit => current.copyWith(outfit: itemId),
      CosmeticSlot.deliveryEffect => current.copyWith(deliveryEffect: itemId),
    };
    emit(state.copyWith(loadout: loadout));
    await _repository.saveLoadout(loadout);
    return true;
  }
}
