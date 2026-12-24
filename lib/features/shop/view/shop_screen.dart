import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/feedback_host.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/cosmetics_cubit.dart';
import 'package:hook_it/app_state/wallet_cubit.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/features/common/widgets/coin_chip.dart';
import 'package:hook_it/features/common/widgets/game_button.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/menu_bar.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/shop/widgets/cosmetic_preview.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Buys and equips looks with coins
/// (docs/09-economy-and-monetization.md §3).
///
/// One shelf per [CosmeticSlot], filled from [kCosmeticCatalogue]. Tapping an
/// owned item equips it; tapping another asks before it spends coins.
class ShopScreen extends StatefulWidget {
  /// Creates the screen.
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  CosmeticSlot _slot = CosmeticSlot.outfit;

  /// The shelves, the most visible things first.
  static const List<CosmeticSlot> _shelves = [
    CosmeticSlot.outfit,
    CosmeticSlot.hook,
    CosmeticSlot.rope,
    CosmeticSlot.launcher,
    CosmeticSlot.deliveryEffect,
  ];

  /// The widest an item card grows.
  static const _cardWidth = 168.0;

  static const _cardHeight = 176.0;

  Future<void> _choose(CosmeticItem item) async {
    final cosmetics = context.read<CosmeticsCubit>();
    final feedback = context.feedback;
    if (cosmetics.state.isOwned(item.id)) {
      feedback.play(Sfx.attach);
      await cosmetics.equip(item.slot, item.id);
      return;
    }
    final coins = context.read<WalletCubit>().state.coins;
    final enough = coins >= item.price;
    feedback.play(enough ? Sfx.card : Sfx.denied);
    final buy = await showDialog<bool>(
      context: context,
      builder: (_) => _BuyDialog(item: item, missing: item.price - coins),
    );
    if (buy != true) return;
    if (!await cosmetics.purchase(item.id, item.price)) {
      feedback.play(Sfx.denied);
      return;
    }
    feedback
      ..play(Sfx.purchase)
      ..pulse(HapticPulse.success);
    await cosmetics.equip(item.slot, item.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<CosmeticsCubit>().state;
    final equipped = equippedIn(state.loadout, _slot);
    final items = [
      for (final item in kCosmeticCatalogue)
        if (item.slot == _slot) item,
    ];
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.home,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: HookItSizes.maxContentWidth,
              ),
              child: Column(
                children: [
                  GameMenuBar(
                    title: l10n.homeShop,
                    trailing: const CoinChip(textKey: Key('shop_coins')),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      spacing: 6,
                      children: [
                        for (final slot in _shelves)
                          Expanded(
                            child: _ShelfTab(
                              key: Key('shop_tab_${slot.name}'),
                              slot: slot,
                              selected: slot == _slot,
                              onTap: () {
                                context.feedback.play(Sfx.tap);
                                setState(() => _slot = slot);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      l10n.shopShelf(_slot.name),
                      style: outlinedText(22, color: HookItColors.panel),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      key: ValueKey(_slot),
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: _cardWidth,
                            mainAxisExtent: _cardHeight,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        return _ItemCard(
                          key: Key('shop_${item.slot.name}_${item.id}'),
                          item: item,
                          owned: state.isOwned(item.id),
                          equipped: item.id == equipped,
                          onTap: () => _choose(item),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The item of [slot] in [loadout].
String equippedIn(CosmeticLoadout loadout, CosmeticSlot slot) => switch (slot) {
  CosmeticSlot.hook => loadout.hook,
  CosmeticSlot.rope => loadout.rope,
  CosmeticSlot.launcher => loadout.launcher,
  CosmeticSlot.outfit => loadout.outfit,
  CosmeticSlot.deliveryEffect => loadout.deliveryEffect,
};

/// The name of [item]; free items are the "Classic" of their shelf.
String cosmeticTitle(AppLocalizations l10n, CosmeticItem item) =>
    l10n.cosmeticName(item.isFree ? 'classic' : item.id);

class _ShelfTab extends StatelessWidget {
  const _ShelfTab({
    required this.slot,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final CosmeticSlot slot;
  final bool selected;
  final VoidCallback onTap;

  static const _height = 60.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: AppLocalizations.of(context).shopShelf(slot.name),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: _height,
        padding: const EdgeInsets.all(5),
        decoration: selected
            ? paintedFace(HookItColors.orange, BorderRadius.circular(18))
            : BoxDecoration(
                color: const Color(0xB3201208),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0x40FFFFFF), width: 2),
              ),
        child: CosmeticPreview(
          // A free item stands for its shelf, except where it is plain.
          switch (slot) {
            CosmeticSlot.outfit => cosmeticItem(slot, 'hat_party'),
            CosmeticSlot.deliveryEffect => cosmeticItem(
              slot,
              'effect_confetti',
            ),
            _ => cosmeticItem(slot, kDefaultCosmeticId),
          },
        ),
      ),
    ),
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.onTap,
    super.key,
  });

  final CosmeticItem item;
  final bool owned;
  final bool equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const label = TextStyle(
      fontFamily: HookItFonts.display,
      fontSize: 16,
      color: HookItColors.ink,
    );
    return Semantics(
      button: true,
      selected: equipped,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: equipped ? null : onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: HookItColors.panel,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: equipped ? HookItColors.green : HookItColors.panelEdge,
              width: equipped ? 5 : 3,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              spacing: 4,
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF5A3B25),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox.expand(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: CosmeticPreview(item),
                      ),
                    ),
                  ),
                ),
                FittedBox(child: Text(cosmeticTitle(l10n, item), style: label)),
                FittedBox(
                  child: equipped
                      ? Text(
                          l10n.shopEquipped,
                          style: label.copyWith(color: const Color(0xFF2F7D26)),
                        )
                      : owned
                      ? Text(
                          l10n.shopEquip,
                          style: label.copyWith(color: const Color(0xFF14706B)),
                        )
                      : _Price(item.price),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price(this.price);

  final int price;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).coinsLabel(price),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        const Icon(Icons.monetization_on, color: Color(0xFFE09A00), size: 20),
        Text(
          '$price',
          style: const TextStyle(
            fontFamily: HookItFonts.display,
            fontSize: 18,
            color: HookItColors.ink,
          ),
        ),
      ],
    ),
  );
}

/// Asks before spending; without enough coins it says how many are missing.
class _BuyDialog extends StatelessWidget {
  const _BuyDialog({required this.item, required this.missing});

  final CosmeticItem item;
  final int missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enough = missing <= 0;
    return Dialog(
      key: const Key('shop_buy'),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: GamePanel(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(
                  cosmeticTitle(l10n, item),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: HookItFonts.display,
                    fontSize: 24,
                  ),
                ),
                Container(
                  height: 130,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A3B25),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CosmeticPreview(item),
                ),
                Center(child: _Price(item.price)),
                if (enough)
                  GameButton(
                    key: const Key('shop_buy_confirm'),
                    label: l10n.shopBuy,
                    color: HookItColors.green,
                    onPressed: () => Navigator.of(context).pop(true),
                  )
                else
                  Text(
                    l10n.shopMissing(missing),
                    key: const Key('shop_missing'),
                    textAlign: TextAlign.center,
                  ),
                GameButton(
                  key: const Key('shop_buy_cancel'),
                  label: enough ? l10n.hintCancel : l10n.back,
                  color: HookItColors.slate,
                  fontSize: 18,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
