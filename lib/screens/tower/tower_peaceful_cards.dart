// The Tower's floors without a fight (docs/proposals/tower-peaceful-floors-and-
// stores.md): the parley with a guardian, the merchant's stall (the
// Stair-Chandler) and the bargain (the Tally-Clerk). Each card is given the
// figures it shows, so Core's view fields (towerEventOf) can feed it as they
// are: the parley's odds are the setback's d20 check, the stock and its
// prices are the store's.
import '../../data/tower/tower_fresh.dart'
    show TowerBargainDeal, towerCroupierStat;

import 'dart:ui' as ui;

import 'descent_words.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../providers/clans_provider.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart' show PixelIcon;
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import 'ink/ink_fight_marks.dart' show InkAbilityMark;
import 'ink/ink_kit.dart' show InkBar;
import 'ink/ink_palette.dart';
import '../../widgets/ink_chip.dart';
import '../../widgets/ink_panel.dart';
import '../../widgets/pixel_glyph.dart';
import '../../widgets/race_profession_cards.dart' show ClanDisc;
import 'tower_event_card.dart'
    show
        TowerChoiceBlock,
        TowerEventOutcome,
        TowerEventPin,
        TowerEventTag,
        TowerPinnedChoice,
        towerEventColumn,
        towerEventPad;
import 'ink/ink_sprites.dart';
import 'tower_look.dart' show TowerFoeFigure;
import 'tower_merchant_keeper.dart' show TowerKeeper, towerKeeperRest;

String _sub(WidgetRef ref, String key, Map<String, Object> values) {
  var text = tr(ref, key);
  values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
  return text;
}

/// The pictures of the Tower's people (the user's PixelLab characters, 64x64,
/// standing, turned a quarter toward the words at their left, in
/// assets/visuals/tower/npc/): the Stair-Chandler, the
/// Tally-Clerk and the guardian of a Dominion or Vigil parley. A missing file
/// draws nothing.
const Set<String> towerNpcNames = {
  'chandler',
  'clerk',
  'guardian',
  // The Bargain characters of the fresher doors (v2.10.156, Art's group 3).
  'broker',
  'ember',
  'croupier',
  'smith',
  'courtier',
};

/// The figure standing beside a Bargain's deal: the Tally-Clerk's, or the
/// deal's own character (its name is the deal's).
String towerBargainNpcOf(TowerBargainDeal? deal) =>
    deal == null || deal == TowerBargainDeal.tally ? 'clerk' : deal.name;

/// The clans whose guardian wears the officer's coat of the picture.
const Set<String> towerOfficerClans = {'dominion', 'vigil'};

/// How many screen pixels one picture pixel of a figure takes, and the size of
/// the parley's foe figure beside them (the same height: 2 and 108).
int towerNpcScale = 2;
double towerParleyFoeSize = 108;

/// A figure trimmed to the part of its 64x64 canvas that holds it (the same
/// box for all three: 29 by 51, the feet on the bottom row).
class TowerNpcFigure extends StatelessWidget {
  const TowerNpcFigure(this.name, {super.key});

  final String name;

  static const _y0 = 6, _h = 51;

  /// The part of the 64 x 64 canvas that holds the figure: the three first
  /// figures are 29 wide; the Bargain characters stand wider (a ladle, a
  /// top hat, a hammer), 40 wide.
  static const _wide = {'broker', 'ember', 'croupier', 'smith', 'courtier'};
  int get _x0 => _wide.contains(name) ? 12 : 18;
  int get _w => _wide.contains(name) ? 40 : 29;

  @override
  Widget build(BuildContext context) {
    final k = towerNpcScale;
    return SizedBox(
      key: Key('tower_npc_$name'),
      width: _w * k.toDouble(),
      height: _h * k.toDouble(),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          minHeight: 0,
          maxWidth: 66.0 * k,
          maxHeight: 66.0 * k,
          // In ink (v1.1010) the sprite is recoloured once and cached (one
          // pixel of ink round it, so the crop shifts by one pixel); until it
          // is ready, or if it fails, nothing stands there.
          child: Transform.translate(
            offset: Offset(
              -(_x0 - 1) * k.toDouble(),
              -(_y0 - 1) * k.toDouble(),
            ),
            child: FutureBuilder<ui.Image>(
              future: InkSprites.of('assets/visuals/tower/npc/$name.png'),
              builder: (context, snap) => snap.data == null
                  ? const SizedBox.shrink()
                  : RawImage(
                      image: snap.data,
                      width: 66.0 * k,
                      height: 66.0 * k,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      isAntiAlias: false,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card's head (its tag, title and words) with the figure standing at its
/// right, when there is one.
/// A keeper standing with his banner (the Hooded Stranger, a rare merchant):
/// the first frame of his idle sheet (64 x 84, towerKeeperRest), at the card
/// figures' height, in his own colours.
class _KeeperFigure extends StatelessWidget {
  const _KeeperFigure(this.keeper);
  final TowerKeeper keeper;

  @override
  Widget build(BuildContext context) {
    final h = 51.0 * towerNpcScale;
    final w = h * 64 / 84;
    return SizedBox(
      key: Key(
        keeper == TowerKeeper.hooded
            ? 'tower_npc_caped'
            : 'tower_npc_${keeper.name}',
      ),
      width: w,
      height: h,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: w * 6,
          child: Image.asset(
            towerKeeperRest(keeper).sheet,
            height: h,
            fit: BoxFit.fitHeight,
            filterQuality: FilterQuality.none,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.children, this.figure});

  final List<Widget> children;
  final Widget? figure;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    if (figure == null) return column;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column),
        const SizedBox(width: 8),
        figure!,
      ],
    );
  }
}

/// The two choices of a card, stacked full width, each a button with what it
/// costs and gives written under it (the first is the way the card pushes,
/// the second the way out).
class _Choice extends StatelessWidget implements TowerPinnedChoice {
  const _Choice({
    required this.firstKey,
    required this.first,
    required this.onFirst,
    required this.secondKey,
    required this.second,
    required this.onSecond,
    this.firstPre = const [],
    this.firstLines = const [],
    this.secondLines = const [],
  });

  final Key firstKey;
  final String first;
  final VoidCallback? onFirst;
  final Key secondKey;
  final String second;
  final VoidCallback? onSecond;
  final List<Widget> firstPre, firstLines, secondLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TowerChoiceBlock(
          button: FilledButton(
            key: firstKey,
            onPressed: onFirst,
            child: Text(first),
          ),
          pre: firstPre,
          lines: firstLines,
        ),
        TowerChoiceBlock(
          button: OutlinedButton(
            key: secondKey,
            onPressed: onSecond,
            child: Text(second),
          ),
          lines: secondLines,
        ),
      ],
    );
  }
}

/// A guardian that can be talked past: the check's odds (or, sworn to its
/// clan, no check), what a pass gives up, and the two buttons.
class TowerParleyCard extends ConsumerWidget {
  const TowerParleyCard({
    super.key,
    required this.ability,
    required this.dc,
    required this.modifier,
    required this.chance,
    required this.landsOn,
    this.clanId,
    this.oathPass = false,
    this.foeId,
    this.lead,
    this.onTalk,
    this.onFight,
  });

  /// The ability checked (charisma, wisdom or dexterity), the check's DC,
  /// the hero's modifier and the chance to pass.
  final String ability;
  final int dc;
  final int modifier;
  final double chance;

  /// The floor a pass lands on.
  final int landsOn;

  /// The guardian's clan, and whether the hero is sworn to it (no roll).
  final String? clanId;
  final bool oathPass;

  /// The floor's own foe, whose figure stands by the card when the guardian's
  /// clan has no picture of its own.
  final String? foeId;

  /// A greeting and a gold strip of the clan's rank, above the card.
  final Widget? lead;
  final VoidCallback? onTalk;
  final VoidCallback? onFight;

  Widget _odds(WidgetRef ref, ThemeData theme, String signed) => _ParleyOdds(
        chance: chance,
        ability: ability,
        line: '${tr(ref, '${ability}_label')} · '
            '${_sub(ref, 'tower_event_chance', {'mod': signed, 'dc': dc})}',
        abbrev: tr(ref, abilityAbbrevKey(ability)),
        tip: tr(
          ref,
          'stat_mark_tip',
        ).replaceAll('{ability}', tr(ref, '${ability}_label')),
      );

  List<Widget> _passFail(WidgetRef ref) => [
        TowerEventOutcome(
          Icons.check_circle_outline,
          inkPaper,
          tr(ref, 'tower_parley_pass'),
          _sub(ref, 'tower_parley_pass_text', {'n': landsOn}),
        ),
        TowerEventOutcome(
          Icons.sports_mma,
          inkRed,
          tr(ref, 'tower_parley_fail'),
          tr(ref, 'tower_parley_fail_text'),
        ),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final faction = clanId == null ? null : ref.watch(factionsProvider)[clanId];
    final signed = modifier >= 0 ? '+$modifier' : '$modifier';
    return InkPanel(
      key: const Key('tower_parley'),
      lit: true,
      padding: towerEventPad(context),
      child: towerEventColumn(context, [
        if (lead != null) lead!,
        _Head(
          figure: towerOfficerClans.contains(clanId)
              ? const TowerNpcFigure('guardian')
              : foeId == null
                  ? null
                  : TowerFoeFigure(foeId!, size: towerParleyFoeSize),
          children: [
            TowerEventTag(
              PixelGlyphs.towerParley,
              tr(ref, 'tower_parley'),
              inkPaper,
            ),
            const SizedBox(height: 6),
            Text(
              tr(ref, 'tower_parley_title'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: InkFonts.display,
              ),
            ),
            Text(
              tr(ref, 'tower_parley_body'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (faction != null) ...[
          const SizedBox(height: 8),
          ClanDisc(faction, size: 28, name: true),
        ],
        const SizedBox(height: 4),
        if (oathPass)
          Row(
            children: [
              const PixelGlyph(PixelGlyphs.towerParley, size: IconSize.s24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(ref, 'tower_parley_sworn'),
                  key: const Key('tower_parley_sworn'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: inkPaper),
                ),
              ),
            ],
          ),
        // Each way shows what it costs and what it gives under its own
        // button: the talk its stat, odds and both branches, the fight what
        // it keeps.
        if (onTalk != null || onFight != null)
          _Choice(
            firstKey: const Key('tower_parley_talk'),
            // Pinned on a short screen, the button says only Talk: the
            // odds under it already name the stat and its bonus.
            first: oathPass || TowerEventPin.of(context)
                ? tr(ref, 'tower_parley_talk')
                : '${tr(ref, 'tower_parley_talk')}  ·  '
                    '${tr(ref, '${ability}_label')} $signed',
            onFirst: onTalk,
            firstPre: oathPass ? const [] : [_odds(ref, theme, signed)],
            firstLines: [
              if (!oathPass) ..._passFail(ref),
              Text(
                tr(ref, 'tower_parley_forgo'),
                key: const Key('tower_parley_forgo'),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            secondKey: const Key('tower_parley_fight'),
            second: tr(ref, 'tower_parley_fight'),
            onSecond: onFight,
            secondLines: [
              TowerEventOutcome(
                Icons.check,
                inkPaper,
                tr(ref, 'tower_parley_fight_keep'),
                '',
              ),
            ],
          )
        else ...[
          if (!oathPass) ...[_odds(ref, theme, signed), ..._passFail(ref)],
          const SizedBox(height: 8),
          Text(
            tr(ref, 'tower_parley_forgo'),
            key: const Key('tower_parley_forgo'),
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ]),
    );
  }
}

/// One thing the merchant sells this run (Core's TowerStockView, as the
/// stall shows it).
class TowerStallItem {
  const TowerStallItem({
    required this.id,
    required this.icon,
    this.iconId,
    this.glyph,
    required this.price,
    required this.amount,
    this.bought = false,
    this.affordable = true,
  });

  /// 'salve' or 'potions' (its strings are the tower_merchant_ keys ending in the id).
  final String id;
  final IconData icon;

  /// The item icon that stands for it (Art's wave 2), when it has one.
  final String? iconId;

  /// Art's picture of the item (the boon's star), when it has one.
  final PixelGlyphs? glyph;

  /// The marks it costs now (half, when sworn).
  final int price;

  /// The health percent healed, or the potions given.
  final int amount;
  final bool bought;
  final bool affordable;
}

/// The Stair-Chandler's stall: the marks to spend, the half price when
/// sworn to its clan, the stock with its prices, and the way out.
class TowerMerchantRoom extends ConsumerWidget {
  const TowerMerchantRoom({
    super.key,
    required this.wallet,
    required this.stock,
    this.clanId,
    this.lead,
    this.discount = false,
    this.onBuy,
    this.onLeave,
    this.menu,
    this.stranger = false,
    this.rare,
    this.keeper,
    this.descent = false,
    this.atFire = false,
  });

  /// In a Green Descent: the stall says the way down (#1760).
  final bool descent;

  /// The stall stands by a bonfire (a Descent stop's store): the card shows
  /// the keeper who sits by the fire, not the Stair-Chandler.
  final bool atFire;

  /// Who keeps the stall (TowerEventView.keeper): the card's figure is his
  /// standing frame, the Stair-Chandler's own figure when null or bearded
  /// (v2.10.407).
  final TowerKeeper? keeper;

  /// A rare merchant keeps the stall (rules 23, tower_rare_merchants.dart:
  /// 'skills', 'dice' or 'relics'): his name and words (`tower_rare_RARE_*`)
  /// and, until his own sheets come, the caped figure.
  final String? rare;

  /// The Hooded Stranger keeps the stall (rules 19): his name, his words and
  /// his figure (the caped keeper with his banner, v2.10.405) in place of the
  /// Stair-Chandler's.
  final bool stranger;

  /// The goods as a menu of one-line goods, each opening its own pop-in
  /// (TowerStoreMenu, the one-choice store); null keeps the buy-button rows.
  final Widget? menu;

  final int wallet;
  final List<TowerStallItem> stock;
  final String? clanId;

  /// A greeting of the clan's people (clan rank), above the stall.
  final Widget? lead;

  /// Sworn to its clan: everything at half price.
  final bool discount;
  final void Function(String id)? onBuy;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final faction = clanId == null ? null : ref.watch(factionsProvider)[clanId];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lead != null) lead!,
        InkPanel(
          key: const Key('tower_merchant'),
          lit: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Head(
                figure: switch (keeper) {
                  null || TowerKeeper.bearded => stranger || rare != null
                      ? const _KeeperFigure(TowerKeeper.hooded)
                      : atFire
                          ? const _KeeperFigure(TowerKeeper.bearded)
                          : const TowerNpcFigure('chandler'),
                  final k => _KeeperFigure(k),
                },
                children: [
                  TowerEventTag(
                    PixelGlyphs.towerMerchant,
                    tr(ref, 'tower_merchant'),
                    inkPaper,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      ref,
                      rare != null
                          ? 'tower_rare_${rare}_name'
                          : stranger
                              ? 'tower_stranger_name'
                              : towerKeyFor(
                                  'tower_merchant_title',
                                  descent: descent,
                                ),
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFamily: InkFonts.display,
                    ),
                  ),
                  Text(
                    tr(
                      ref,
                      rare != null
                          ? 'tower_rare_${rare}_body'
                          : stranger
                              ? 'tower_stranger_body'
                              : towerKeyFor(
                                  'tower_merchant_body',
                                  descent: descent,
                                ),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkChip(
                _sub(ref, 'tower_merchant_wallet', {'n': wallet}),
                color: inkPaper,
              ),
              const SizedBox(height: 6),
              // The half price: a muted line for a climber who is not sworn to
              // the clan, the green chip for one who is.
              if (discount)
                InkChip(tr(ref, 'tower_merchant_sworn'), color: inkPaper)
              else if (faction != null)
                Text(
                  _sub(ref, 'tower_merchant_half_price', {
                    'clan': faction.nameFor(ref.watch(appLanguageProvider)),
                  }),
                  key: const Key('tower_merchant_half_price'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (menu != null) menu!,
        if (menu == null)
          for (final item in stock)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkPanel(
                key: Key('tower_stall_${item.id}'),
                dim: item.bought,
                child: Row(
                  children: [
                    item.glyph != null
                        ? PixelGlyph(item.glyph!, size: IconSize.s32)
                        : item.iconId == null
                            ? Icon(item.icon,
                                size: IconSize.s32, color: inkPaper)
                            : PixelIcon(
                                ItemIcons.pathFor(item.iconId!),
                                size: IconSize.s32,
                              ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(ref, 'tower_merchant_${item.id}'),
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            _sub(ref, 'tower_merchant_${item.id}_text', {
                              'n': item.amount,
                            }),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _sub(
                            ref,
                            item.price == 1
                                ? 'tower_merchant_price_one'
                                : 'tower_merchant_price',
                            {'n': item.price},
                          ),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: item.affordable || item.bought
                                ? inkPaper
                                : inkRed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // A Buy you cannot pay for is switched off and dimmed, like a
                        // bought one.
                        Opacity(
                          opacity: item.affordable || item.bought ? 1 : .4,
                          child: FilledButton(
                            key: Key('tower_stall_buy_${item.id}'),
                            onPressed:
                                item.bought || !item.affordable || onBuy == null
                                    ? null
                                    : () => onBuy!(item.id),
                            child: Text(
                              tr(
                                ref,
                                item.bought
                                    ? 'tower_merchant_bought'
                                    : 'tower_merchant_buy',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            key: const Key('tower_merchant_leave'),
            // A solid ground: on the plate's arch the bare frame read weakly.
            style: OutlinedButton.styleFrom(
              backgroundColor: theme.colorScheme.surface,
            ),
            onPressed: onLeave,
            child: Text(
              tr(ref, towerKeyFor('tower_merchant_leave', descent: descent)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The Tally-Clerk's bargain: a tenth of the maximum health for a point
/// on the damage stat, for the rest of the climb. Taken or refused, once.
class TowerBargainCard extends ConsumerWidget {
  const TowerBargainCard({
    super.key,
    required this.maxHealthCost,
    required this.stat,
    this.deal,
    this.dealCost = 0,
    this.dealGain = 0,
    this.healthFull = false,
    this.lead,
    this.onAccept,
    this.onRefuse,
    this.descent = false,
  });

  /// In a Green Descent: the Bargain's words say the way down (#1760).
  final bool descent;

  /// The maximum health given up, and the stat that gains a point.
  final int maxHealthCost;
  final String stat;

  /// Fresher Bargains (tower_bargains.dart): another character than the
  /// Tally-Clerk, its texts' keys tower_bargain_[deal]_..., and the figures
  /// of its cost and gain texts.
  final TowerBargainDeal? deal;
  final int dealCost;
  final int dealGain;

  /// The hero's health is full: the Ember Sister's heal says it gives nothing
  /// (#1946).
  final bool healthFull;

  /// A greeting and a gold strip of the clan's rank, above the card.
  final Widget? lead;
  final VoidCallback? onAccept;
  final VoidCallback? onRefuse;

  bool get _fresh => deal != null && deal != TowerBargainDeal.tally;

  /// The key of [part] of this Bargain's texts.
  String _key(String part) => towerKeyFor(
        _fresh ? 'tower_bargain_${deal!.name}_$part' : 'tower_bargain_$part',
        descent: descent,
      );

  String _gainText(WidgetRef ref) =>
      healthFull && deal == TowerBargainDeal.ember
          ? tr(ref, 'tower_bargain_ember_gain_full')
          : _sub(ref, _key('gain_text'), {
              'n': dealGain,
              'stat': tr(ref, '${towerCroupierStat}_label'),
            });
  String _costText(WidgetRef ref) =>
      _sub(ref, _key('cost_text'), {'n': dealCost});

  List<Widget> _lines(WidgetRef ref) => _fresh
      ? [
          TowerEventOutcome(
            Icons.north,
            inkPaper,
            tr(ref, 'tower_bargain_gain'),
            _gainText(ref),
          ),
          TowerEventOutcome(
            Icons.favorite_border,
            inkRed,
            tr(ref, 'tower_bargain_cost'),
            _costText(ref),
          ),
        ]
      : [
          TowerEventOutcome(
            Icons.north,
            inkPaper,
            tr(ref, 'tower_bargain_gain'),
            _sub(ref, 'tower_bargain_gain_text', {
              'stat': tr(ref, '${stat}_label').toLowerCase(),
            }),
          ),
          TowerEventOutcome(
            Icons.favorite_border,
            inkRed,
            tr(ref, 'tower_bargain_cost'),
            _sub(ref, 'tower_bargain_cost_text', {'n': maxHealthCost}),
          ),
        ];

  /// A fresher Bargain's story, without its closing "Price: ... In return: ..."
  /// line: the gain and cost block under the buttons says it again (the L3 of
  /// v2.10.152 found the card too long for it, the Courtier's button below
  /// the fold).
  String _freshBody(WidgetRef ref) {
    final cost = _costText(ref), gain = _gainText(ref);
    final lines = _sub(ref, _key('body'), {
      'cost': cost,
      'gain': gain,
    }).split('\n');
    if (lines.length > 1 &&
        lines.last.contains(cost) &&
        lines.last.contains(gain)) {
      lines.removeLast();
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return InkPanel(
      key: const Key('tower_bargain'),
      lit: true,
      padding: towerEventPad(context),
      child: towerEventColumn(context, [
        if (lead != null) lead!,
        _Head(
          figure: TowerNpcFigure(towerBargainNpcOf(deal)),
          children: [
            TowerEventTag(
              PixelGlyphs.towerBargain,
              tr(ref, 'tower_bargain'),
              inkPaper,
            ),
            const SizedBox(height: 6),
            Text(
              tr(ref, _key('title')),
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: InkFonts.display,
              ),
            ),
            Text(
              _fresh
                  ? _freshBody(ref)
                  : tr(
                      ref,
                      towerKeyFor('tower_bargain_body', descent: descent),
                    ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (onAccept != null || onRefuse != null)
          _Choice(
            firstKey: const Key('tower_bargain_accept'),
            first: tr(ref, _key('accept')),
            onFirst: onAccept,
            firstLines: _lines(ref),
            secondKey: const Key('tower_bargain_refuse'),
            second: tr(ref, _key('refuse')),
            onSecond: onRefuse,
            secondLines: [
              TowerEventOutcome(
                Icons.check,
                inkPaper,
                tr(ref, _key('refuse_text')),
                '',
              ),
            ],
          )
        else
          ..._lines(ref),
      ]),
    );
  }
}

/// The odds of the talk: the percentage, the stat it is rolled with as a plate
/// (a tap says what it means, a line under: the sheet this card stands in
/// cannot place a tooltip), the bar, and the check's line.
class _ParleyOdds extends StatefulWidget {
  const _ParleyOdds({
    required this.chance,
    required this.ability,
    required this.line,
    required this.abbrev,
    required this.tip,
  });

  final double chance;
  final String ability, line, abbrev, tip;

  @override
  State<_ParleyOdds> createState() => _ParleyOddsState();
}

class _ParleyOddsState extends State<_ParleyOdds> {
  bool _said = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${(widget.chance * 100).round()}%',
              key: const Key('tower_parley_chance'),
              style: theme.textTheme.headlineSmall?.copyWith(color: inkPaper),
            ),
            const SizedBox(width: 8),
            InkAbilityMark(
              key: const Key('tower_parley_ability_mark'),
              label: widget.abbrev,
              tip: widget.tip,
              onTap: () => setState(() => _said = !_said),
            ),
            const SizedBox(width: 8),
            Expanded(child: InkBar(value: widget.chance, height: 8)),
          ],
        ),
        Text(widget.line, style: theme.textTheme.bodySmall),
        if (_said)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              widget.tip,
              key: const Key('tower_parley_ability_tip'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: inkGold,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}
