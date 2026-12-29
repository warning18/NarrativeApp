// The Tower's coins on its screens (v2.10.1, UX-2): the chip under the floor's
// number and the card table's Reroll and Banish. Prices, rules and words are
// Core's and Narrative's (tower_coins.dart, tower_* strings); this file draws
// them. Coins are the fate coin's picture, marks the ash scrap, so the two
// never read alike; numbers are in the prose face (the pixel face reads a 5 like an S).
import '../../widgets/weather_holes.dart' show NoWeather;
import 'descent_words.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_coins.dart';
import '../../data/tower/tower_levelup_loot.dart' show towerNextLootFloor;
import '../../data/tower/tower_run.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/ink_confirm.dart' show InkChoice, showInkChoice;
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import 'tower_heat_view.dart' show towerSeamRadius;
import '../../widgets/ink_popup.dart';

/// The coin: the fate coin's pixel picture (assets/icons/items/fate_coin.png).
class TowerCoinDisc extends StatelessWidget {
  const TowerCoinDisc({super.key, this.size = IconSize.s16});

  final double size;

  @override
  Widget build(BuildContext context) =>
      PixelIcon(ItemIcons.pathFor('fate_coin'), size: size);
}

/// The marks: the ash paper scrap (assets/icons/items/marks.png).
class TowerMarksIcon extends StatelessWidget {
  const TowerMarksIcon({super.key, this.size = IconSize.s16});

  final double size;

  @override
  Widget build(BuildContext context) =>
      PixelIcon(ItemIcons.pathFor('marks'), size: size);
}

/// The run's coins, from the first floor: the disc and the number.
class TowerCoinChip extends ConsumerWidget {
  const TowerCoinChip({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NoWeather(child: _build(context, ref));

  Widget _build(BuildContext context, WidgetRef ref) => Container(
        key: const Key('tower_coin_chip'),
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(towerSeamRadius),
          color: inkBlack,
          border: Border.all(color: inkGrey, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TowerCoinDisc(),
            const SizedBox(width: 6),
            Text(
              tr(ref, 'tower_coins_chip').replaceAll('{n}', '$coins'),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper),
            ),
          ],
        ),
      );
}

/// "Next loot: floor 4" on the floors between the loot tables (the loot comes
/// every three floors on the newer rules): nothing on a floor that deals it,
/// after the last, in a descent, or on a climb that deals it every floor.
class TowerNextLootChip extends ConsumerWidget {
  const TowerNextLootChip({super.key, required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = towerNextLootFloor(run);
    if (next == null || next <= run.floor) return const SizedBox.shrink();
    return Container(
      key: const Key('tower_next_loot_chip'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(towerSeamRadius),
        color: inkBlack,
        border: Border.all(color: inkGold, width: 1.5),
      ),
      child: Text(
        tr(
          ref,
          towerKeyFor('tower_next_loot', descent: run.isDescent),
        ).replaceAll('{n}', '$next'),
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(fontFamily: InkFonts.prose, color: inkPaper),
      ),
    );
  }
}

/// The table's Reroll button with its price (grey when the coins fall short),
/// and Banish for the card in hand (asks first).
class TowerTableCoinRow extends ConsumerWidget {
  const TowerTableCoinRow({
    super.key,
    required this.run,
    required this.held,
    required this.onReroll,
    required this.onBanish,
    this.onSkip,
    this.gap = 12,
  });

  /// The space above the button (none in the offer's fixed foot).
  final double gap;

  final TowerRun run;

  /// The card in hand.
  final int held;
  final VoidCallback onReroll;
  final ValueChanged<int> onBanish;

  /// The table skipped (the pop-in's "Skip the table"); null leaves it out.
  final VoidCallback? onSkip;

  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: inkPopupFill,
        shape: InkPopupBorder(pixel: inkPopupPixel(ctx)),
        content: Text(
          tr(ref, 'tower_banish_confirm'),
          style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: inkPaper),
        ),
        actions: [
          // Cancel in gold, Banish flat red beside it, right-aligned in the
          // frame like the fight's Retreat (consistency PR 2).
          TextButton(
            key: const Key('tower_banish_no'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr(ref, 'cancel')),
          ),
          FilledButton(
            key: const Key('tower_banish_yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr(ref, 'tower_banish')),
          ),
        ],
      ),
    );
    if (yes ?? false) onBanish(held);
  }

  /// The table's one extra: a button that opens the pop-in of the ways to
  /// change the hand (Reroll, Banish, Skip), so the table itself holds one
  /// choice, which card (the user's one-choice rule, v2.10.139).
  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final canReroll = towerCanReroll(run);
    final price = towerRerollPriceOf(run);
    final canBanish = towerCanBanish(run, held);
    final pick = await showInkChoice<String>(
      context,
      dialogKey: const Key('tower_hand_dialog'),
      title: tr(ref, 'tower_hand_change'),
      body: tr(ref, 'tower_merchant_wallet').replaceAll('{n}', '${run.coins}'),
      back: tr(ref, 'tower_merchant_back'),
      choices: [
        if (canReroll)
          InkChoice(
            value: 'reroll',
            key: const Key('tower_reroll'),
            enabled: price <= run.coins,
            label: price == 0
                ? tr(ref, 'tower_reroll')
                : tr(ref, 'tower_reroll_price').replaceAll('{n}', '$price'),
          ),
        if (towerBanishesPerRun - run.banished.length > 0)
          InkChoice(
            value: 'banish',
            key: const Key('tower_banish'),
            enabled: canBanish,
            label: '${tr(ref, 'tower_banish')} · $towerBanishPrice',
            sub: held < 0 ? tr(ref, 'tower_hand_banish_first') : null,
          ),
        if (onSkip != null)
          InkChoice(
            value: 'skip',
            key: const Key('tower_hand_skip'),
            label: tr(ref, 'tower_hand_skip'),
          ),
      ],
    );
    if (!context.mounted) return;
    switch (pick) {
      case 'reroll':
        onReroll();
      case 'banish':
        await _ask(context, ref);
      case 'skip':
        onSkip?.call();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canReroll = towerCanReroll(run);
    final canBanish = towerCanBanish(run, held);
    final left = towerBanishesPerRun - run.banished.length;
    if (!canReroll && !(canBanish && left > 0)) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: InkButton(
        buttonKey: const Key('tower_hand_change'),
        label: tr(ref, 'tower_hand_change'),
        onPressed: () => _open(context, ref),
      ),
    );
  }
}
