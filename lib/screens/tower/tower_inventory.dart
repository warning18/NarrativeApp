// The hero's book (2.10.556): the Gear page on vellum, each worn piece on
// its type's shape in its rarity's colour, its first number under it.
// The Tower's inventory (v2.10.293, the user's pick A): the Gear tab as a bag
// you open by a double tap of the seated hero. The hero stands in his stone
// niche with the six worn slots on either side (a piece's rarity tints its
// border), a 6 x 3 bag below holds the supplies and the pieces set aside, and
// a bar under it compares a tapped piece with the one worn in its slot (green
// for a rise, red for a drop). Look only: nothing is worn from the bag, since
// a piece replaced cannot be worn again (so the bag calls those "Set aside").
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/sim_combat.dart';
import '../../data/tower/tower_coins.dart' show towerBagCapOf;
import '../../data/tower/tower_gear_choice.dart' show towerGearCompareOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_rules4.dart' show towerFlaskOf;
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/fight_sprites.dart' show heroWalkName;
import '../../widgets/item_stats.dart';
import '../../widgets/level_up_art.dart' show levelUpHeroAsset;
import '../../widgets/native_figure.dart';
import 'ink/ink_palette.dart';
import 'tower_book_kit.dart';
import 'tower_print_card.dart' show towerPrintRarityColor, towerPrintShapes;
import '../../data/tower/tower_card_rarity.dart';
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import 'tower_halo.dart' show towerHaloTint;
import 'tower_ink_tabs.dart' show towerInkTabFolder;

/// The slots, in the order the hero's sides take them: left column, then right.
const List<String> towerInventoryLeft = ['Head', 'Weapon', 'Top'];
const List<String> towerInventoryRight = ['Banner', 'Bottom', 'Foot'];

/// A rise on the vellum page: a green that reads on paper.
const Color towerBookRise = Color(0xFF2E6B2A);

/// The print card's type of a worn piece in [slot]: weapon, shield, armour
/// (body, head, legs, feet) or charm (anything else worn).
String towerGearShapeType(String slot, Map<String, dynamic> item) {
  if (slot == 'Weapon') {
    final shield = ((item['attackDamage'] as num?) ?? 0) == 0 &&
        ((item['armor'] as num?) ?? 0) > 0;
    return shield ? 'shield' : 'weapon';
  }
  return const {'Top', 'Head', 'Bottom', 'Foot'}.contains(slot)
      ? 'armour'
      : 'charm';
}

/// Columns and rows of the bag.
const int towerBagCols = 6, towerBagRows = 3;

/// The pieces the hero owns and does not wear: what the bag lists as set aside.
List<String> towerSetAsideOf(SimCharacter hero) => [
      for (final id in hero.ownedItemIds)
        if (!hero.equippedBySlot.values.contains(id)) id,
    ]..sort();

/// What the picker of a bag cell chose: a worn slot or a piece set aside.
class TowerInventoryView extends ConsumerStatefulWidget {
  const TowerInventoryView({
    super.key,
    required this.run,
    required this.data,
    required this.hero,
  });

  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;

  @override
  ConsumerState<TowerInventoryView> createState() => _InventoryState();
}

class _InventoryState extends ConsumerState<TowerInventoryView> {
  /// A worn slot ('Weapon') or a piece set aside (its id) being read.
  /// The potion box is read as a piece, by its key.
  String? _slot, _piece;
  static const _potions = 'tower_bag_potions';

  @override
  Widget build(BuildContext context) {
    final hero = widget.hero;
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    Map<String, dynamic>? row(String? id) =>
        id == null ? null : (items[id] as Map?)?.cast<String, dynamic>();
    final lang = ref.watch(appLanguageProvider);
    final aside = towerSetAsideOf(hero);

    Widget slot(String name) {
      final id = hero.equippedBySlot[name];
      final item = row(id);
      final on = _piece == null && (_slot ?? '') == name;
      final rarity = id == null
          ? 0
          : towerCardRarityOf(
              TowerReward(TowerRewardKind.gear, id: id),
              widget.data,
            );
      // The piece's first number as the game words it ("Light Dmg 3").
      final lines = item == null
          ? const <GearStatLine>[]
          : gearStatLines(item, null, lang).where((l) => l.value != 0).toList();
      String fmt(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';
      return GestureDetector(
        key: Key('tower_gear_$name'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _slot = name;
          _piece = null;
        }),
        child: SizedBox(
          width: 84,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: towerBookPaper,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: on
                        ? inkRed
                        : id == null
                            ? towerBookInk.withValues(alpha: 0.3)
                            : inkBlack,
                    width: on ? 3 : (id == null ? 1.5 : 2.5),
                  ),
                ),
                child: id == null || item == null
                    ? Center(
                        child: Text(
                          '\u2014',
                          style: towerBookType(
                            20,
                            towerBookInk.withValues(alpha: 0.3),
                          ),
                        ),
                      )
                    : Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: TowerBookOnShape(
                                shape: towerPrintShapes[towerGearShapeType(
                                  name,
                                  item,
                                )]!,
                                rarity: rarity,
                                child: ItemPixelIcon(
                                  id,
                                  item['itemType']?.toString(),
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 3,
                            top: 3,
                            right: 3,
                            bottom: 3,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: towerPrintRarityColor(rarity),
                                    width: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 2),
              Text(
                tr(ref, 'forge_slot_$name').toUpperCase(),
                maxLines: 1,
                style: towerBookType(
                  10,
                  towerBookInk.withValues(alpha: 0.6),
                  spacing: 1.2,
                ),
              ),
              if (lines.isNotEmpty)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${lines.first.label} ${fmt(lines.first.value)}',
                    maxLines: 1,
                    style: towerBookType(
                      13,
                      towerBookInk,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget column(List<String> names) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final n in names)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: slot(n),
              ),
          ],
        );

    final walk = heroWalkName(hero.raceId, hero.professionId);

    // What the next fight offers (#1943): the flask's potions, filled for each
    // fight, on top of the bag's. A floor won looks at the floor above.
    final run = widget.run;
    final flask = towerFlaskOf(
      run.status == TowerStatus.choosing
          ? run.copyWith(floor: run.floor + 1)
          : run,
    );

    // The bag's cells: the potions, the antidotes, then the pieces set aside.
    final cells = <Widget>[
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            setState(() => _piece = _piece == _potions ? null : _potions),
        child: _supply(_potions, 'potion', flask + run.potions),
      ),
      _supply('tower_bag_antidotes', 'antidote', run.antidotes),
      for (final id in aside)
        _bagPiece(
          id,
          row(id),
          on: _piece == id,
          onTap: () {
            setState(() => _piece = _piece == id ? null : id);
          },
        ),
    ];

    // What the bar under the bag reads: a piece set aside against the worn
    // one, or a worn piece's own numbers.
    final readSlot = _slot ??
        [
          ...towerInventoryLeft,
          ...towerInventoryRight,
        ].firstWhere((n) => hero.equippedBySlot[n] != null, orElse: () => '');
    final readId = _piece ?? hero.equippedBySlot[readSlot];
    final read = row(readId);

    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            column(towerInventoryLeft),
            const SizedBox(width: 4),
            // The hero in his niche, narrower on a narrow page (the slots
            // keep their size).
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: AspectRatio(
                  aspectRatio: 150 / 236,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          '${towerInkTabFolder}ink_alcove.png',
                          key: const Key('tower_inventory_niche'),
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.none,
                          isAntiAlias: false,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, 0.1),
                        child: FractionallySizedBox(
                          widthFactor: 1,
                          heightFactor: 150 / 236,
                          child: NativeHeroScope.of(context) != null
                              ? LayoutBuilder(
                                  builder: (_, c) => Center(
                                      child: NativeHeroPicture(
                                          figure: NativeHeroScope.of(context)!,
                                          direction: 'south',
                                          side: c.biggest.shortestSide,
                                          roomAbove: false)))
                              : Image.asset(
                                  levelUpHeroAsset(walk),
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.none,
                                  isAntiAlias: false,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            column(towerInventoryRight),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          aside.isEmpty
              ? tr(ref, 'tower_inv_bag')
              : tr(ref, 'tower_inv_bag_aside'),
          style: towerBookType(
            12,
            towerBookInk.withValues(alpha: 0.6),
            spacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        GridView.count(
          key: const Key('tower_inventory_bag'),
          crossAxisCount: towerBagCols,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // As many rows as the bag needs, one empty row at most, so the
            // piece's box stays in sight on a small phone.
            for (var i = 0;
                i <
                    (math.min(towerBagRows, cells.length ~/ towerBagCols + 1) *
                        towerBagCols);
                i++)
              i < cells.length ? cells[i] : _emptyCell(),
          ],
        ),
        if (_piece == _potions) ...[
          const SizedBox(height: 8),
          Text(
            tr(ref, 'tower_bm_potions')
                .replaceAll('{f}', '$flask')
                .replaceAll('{p}', '${run.potions}')
                .replaceAll('{cap}', '${towerBagCapOf(run)}'),
            key: const Key('tower_bag_potions_detail'),
            style: towerBookType(14, towerBookInk),
          ),
        ],
        if (read != null) ...[
          const SizedBox(height: 8),
          _compareBar(read, readId!, lang, aside: _piece != null, row: row),
        ],
      ],
    );
  }

  Widget _emptyCell() => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: towerBookInk.withValues(alpha: 0.18)),
        ),
      );

  Widget _supply(String key, String icon, int n) => DecoratedBox(
        key: Key(key),
        decoration: BoxDecoration(
          color: towerBookPaper,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: _piece == key ? inkRed : inkBlack,
            width: _piece == key ? 3 : 2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon == 'potion'
                  ? Icons.local_drink_outlined
                  : Icons.healing_outlined,
              size: IconSize.s24,
              color:
                  n > 0 ? towerBookInk : towerBookInk.withValues(alpha: 0.35),
            ),
            Positioned(
              right: 3,
              bottom: 1,
              child: Text(
                '\u00d7$n',
                style: towerBookType(11, towerBookInk, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );

  Widget _bagPiece(
    String id,
    Map<String, dynamic>? item, {
    required bool on,
    required VoidCallback onTap,
  }) {
    final rarity = towerCardRarityOf(
      TowerReward(TowerRewardKind.gear, id: id),
      widget.data,
    );
    return GestureDetector(
      key: Key('tower_bag_$id'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: towerBookPaper,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: on ? inkRed : towerPrintRarityColor(rarity),
            width: on ? 3 : 2,
          ),
        ),
        child: Center(
          child: ItemPixelIcon(
            id,
            item?['itemType']?.toString(),
            size: IconSize.s32,
          ),
        ),
      ),
    );
  }

  /// The bar: the piece's name, then a row for each stat, green when the
  /// piece set aside beats the worn one and red when it falls short.
  Widget _compareBar(
    Map<String, dynamic> item,
    String id,
    AppLanguage lang, {
    required bool aside,
    required Map<String, dynamic>? Function(String?) row,
  }) {
    final compare =
        aside ? towerGearCompareOf(widget.run, widget.data, id) : null;
    final worn = compare == null ? null : row(compare.wornId);
    final lines = gearStatLines(
      item,
      worn,
      lang,
    ).where((l) => l.value != 0 || l.delta != 0).toList();
    String fmt(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';
    return Container(
      key: const Key('tower_inventory_compare'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: inkBlack, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item['itemName'] ?? id}',
                  style: towerBookType(
                    18,
                    towerBookInk,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              TowerBookDots(
                towerCardRarityOf(
                  TowerReward(TowerRewardKind.gear, id: id),
                  widget.data,
                ),
              ),
            ],
          ),
          if (aside)
            Text(
              worn == null
                  ? tr(ref, 'slot_empty_compare_note')
                  : tr(
                      ref,
                      'tower_gear_vs',
                    ).replaceAll('{worn}', '${worn['itemName']}'),
              style: towerBookType(13, towerBookInk.withValues(alpha: 0.65)),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 10,
            runSpacing: 2,
            children: [
              for (final l in lines)
                Text(
                  aside && worn != null && l.delta != 0
                      ? '${l.label} ${fmt(l.value)} (${l.delta > 0 ? '+' : ''}${fmt(l.delta)})'
                      : '${l.label} ${fmt(l.value)}',
                  style: towerBookType(
                    15,
                    !aside || worn == null || l.delta == 0
                        ? towerBookInk
                        : (l.delta > 0 ? towerBookRise : inkRed),
                    weight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Set once the inventory has been opened: Vica's double-tap line
/// (tower_vica.dart) is spent.
const String towerInventoryHintKey = 'tower_inventory_hint_seen';

/// The hint is spent: the inventory has been opened once.
Future<void> towerInventoryHintSpent() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setBool(towerInventoryHintKey, true);
  } catch (_) {}
}

/// A piece of gear's border in the Tower's bag: the Tower's own rarity tints
/// (the reward cards' halos), read from the item's rarity as the data writes
/// it ("Uncommon", "Rare", "Relic"; the ship's colours knew only lower-case
/// names and no Relic, so every border was grey). A common piece keeps the
/// ink grey.
Color towerGearRarityColor(String? rarity) =>
    towerHaloTint(switch (rarity?.trim().toLowerCase()) {
      'uncommon' => 1,
      'rare' => 2,
      'epic' => 3,
      'relic' || 'legendary' => 4,
      _ => 0,
    }) ??
    inkGrey;

/// A piece's frame in the bag: its rarity's border at 3 dp, a little
/// brighter than the halo's hue, with a soft glow of the same hue, so the
/// four rarities tell apart at a glance on a phone (Rare and Uncommon read
/// as one dull teal at 2 dp). A common piece: the grey border alone.
BoxDecoration towerGearRarityDecoration(String? rarity, {Color? fill}) {
  final tint = towerGearRarityColor(rarity);
  final common = tint == inkGrey;
  return BoxDecoration(
    color: fill,
    border: Border.all(
      color: common ? tint : Color.lerp(tint, Colors.white, .28)!,
      width: common ? 1.6 : 3,
    ),
    boxShadow: common
        ? null
        : [BoxShadow(color: tint.withValues(alpha: .7), blurRadius: 7)],
  );
}
