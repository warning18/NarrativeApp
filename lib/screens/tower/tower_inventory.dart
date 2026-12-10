// The Tower's inventory (v2.10.293, the user's pick A): the Gear tab as a bag
// you open by a double tap of the seated hero. The hero stands in his stone
// niche with the six worn slots on either side (a piece's rarity tints its
// border), a 6 x 3 bag below holds the supplies and the pieces set aside, and
// a bar under it compares a tapped piece with the one worn in its slot (green
// for a rise, red for a drop). Look only: nothing is worn from the bag, since
// a piece replaced cannot be worn again (so the bag calls those "Set aside").
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/sim_combat.dart';
import '../../data/tower/tower_coins.dart' show towerBagCapOf;
import '../../data/tower/tower_gear_choice.dart' show towerGearCompareOf;
import '../../data/tower/tower_hero.dart' show TowerData;
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/fight_sprites.dart' show heroWalkName;
import '../../widgets/item_stats.dart';
import '../../widgets/level_up_art.dart' show levelUpHeroAsset;
import '../../widgets/ship_yard.dart' show rarityColor;
import 'ink/ink_palette.dart';
import 'tower_ink_tabs.dart' show InkSlotToken, towerInkTabFolder;

/// The slots, in the order the hero's sides take them: left column, then right.
const List<String> towerInventoryLeft = ['Head', 'Weapon', 'Top'];
const List<String> towerInventoryRight = ['Banner', 'Bottom', 'Foot'];

/// Columns and rows of the bag.
const int towerBagCols = 6, towerBagRows = 3;

/// The pieces the hero owns and does not wear: what the bag lists as set aside.
List<String> towerSetAsideOf(SimCharacter hero) => [
      for (final id in hero.ownedItemIds)
        if (!hero.equippedBySlot.values.contains(id)) id
    ]..sort();

TextStyle _prose(double s, Color c, {FontWeight? w}) => TextStyle(
    fontFamily: InkFonts.prose,
    fontSize: s,
    height: 1.2,
    color: c,
    fontWeight: w);
TextStyle _display(double s, Color c) =>
    TextStyle(fontFamily: InkFonts.display, fontSize: s, height: 1.1, color: c);

/// What the picker of a bag cell chose: a worn slot or a piece set aside.
class TowerInventoryView extends ConsumerStatefulWidget {
  const TowerInventoryView(
      {super.key, required this.run, required this.data, required this.hero});

  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;

  @override
  ConsumerState<TowerInventoryView> createState() => _InventoryState();
}

class _InventoryState extends ConsumerState<TowerInventoryView> {
  /// A worn slot ('Weapon') or a piece set aside (its id) being read.
  String? _slot, _piece;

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
      final tint = id == null
          ? Colors.transparent
          : rarityColor(item?['rarity']?.toString() ?? 'Common');
      return GestureDetector(
        key: Key('tower_gear_$name'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _slot = name;
          _piece = null;
        }),
        child: DecoratedBox(
          decoration: BoxDecoration(
              border: Border.all(color: tint, width: id == null ? 0 : 2)),
          child: InkSlotToken(
            size: 54,
            silhouette: switch (name) {
              'Head' => 'head',
              'Weapon' => 'weapon',
              'Banner' => 'banner',
              'Top' => 'body',
              'Bottom' => 'legs',
              _ => 'feet',
            },
            active: on,
            child: id == null
                ? null
                : ItemPixelIcon(id, item?['itemType']?.toString(),
                    size: IconSize.s32),
          ),
        ),
      );
    }

    Widget column(List<String> names) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final n in names)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  slot(n),
                  const SizedBox(height: 2),
                  Text(tr(ref, 'forge_slot_$n').toUpperCase(),
                      style: _prose(8.5, inkGrey, w: FontWeight.w700)
                          .copyWith(letterSpacing: 0.5)),
                ]),
              ),
          ],
        );

    final walk = heroWalkName(hero.raceId, hero.professionId);

    // The bag's cells: the potions, the antidotes, then the pieces set aside.
    final cells = <Widget>[
      _supply('tower_bag_potions', 'potion', widget.run.potions,
          towerBagCapOf(widget.run)),
      _supply('tower_bag_antidotes', 'antidote', widget.run.antidotes, null),
      for (final id in aside)
        _bagPiece(id, row(id), on: _piece == id, onTap: () {
          setState(() => _piece = _piece == id ? null : id);
        }),
    ];
    const cap = towerBagCols * towerBagRows;

    // What the bar under the bag reads: a piece set aside against the worn
    // one, or a worn piece's own numbers.
    final readSlot = _slot ??
        [
          ...towerInventoryLeft,
          ...towerInventoryRight
        ].firstWhere((n) => hero.equippedBySlot[n] != null, orElse: () => '');
    final readId = _piece ?? hero.equippedBySlot[readSlot];
    final read = row(readId);

    return ListView(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
              tr(ref, 'tower_bm_bag')
                  .replaceAll('{p}', '${widget.run.potions}')
                  .replaceAll('{a}', '${widget.run.antidotes}'),
              key: const Key('tower_bag_line'),
              style: _prose(12, inkPaper, w: FontWeight.w700)),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            column(towerInventoryLeft),
            const SizedBox(width: 6),
            SizedBox(
              width: 150,
              height: 236,
              child: Stack(alignment: Alignment.center, children: [
                Positioned.fill(
                    child: Image.asset('${towerInkTabFolder}ink_alcove.png',
                        key: const Key('tower_inventory_niche'),
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.none,
                        isAntiAlias: false,
                        errorBuilder: (_, __, ___) => const SizedBox())),
                Positioned(
                    left: -60,
                    top: -40,
                    width: 270,
                    height: 270,
                    child: Image.asset(levelUpHeroAsset(walk),
                        height: 270,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        isAntiAlias: false)),
              ]),
            ),
            const SizedBox(width: 6),
            column(towerInventoryRight),
          ],
        ),
        const SizedBox(height: 8),
        Text(
            aside.isEmpty
                ? tr(ref, 'tower_inv_bag')
                : tr(ref, 'tower_inv_bag_aside'),
            style: _prose(10, inkGrey, w: FontWeight.w700)
                .copyWith(letterSpacing: 0.6)),
        const SizedBox(height: 4),
        GridView.count(
          key: const Key('tower_inventory_bag'),
          crossAxisCount: towerBagCols,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < cap; i++)
              i < cells.length ? cells[i] : _emptyCell(),
          ],
        ),
        if (read != null) ...[
          const SizedBox(height: 8),
          _compareBar(read, readId!, lang, aside: _piece != null, row: row),
        ],
      ],
    );
  }

  Widget _emptyCell() => Container(
        decoration: BoxDecoration(
            color: inkBlack.withValues(alpha: 0.5),
            border: Border.all(color: inkGrey.withValues(alpha: 0.5))),
      );

  Widget _supply(String key, String icon, int n, int? cap) => DecoratedBox(
        key: Key(key),
        decoration: BoxDecoration(
            color: inkBlack, border: Border.all(color: inkGold, width: 1.2)),
        child: Stack(alignment: Alignment.center, children: [
          Icon(
              icon == 'potion'
                  ? Icons.local_drink_outlined
                  : Icons.healing_outlined,
              size: IconSize.s24,
              color: n > 0 ? inkPaper : inkGrey),
          Positioned(
              right: 3,
              bottom: 1,
              child: Text(cap == null ? '×$n' : '$n/$cap',
                  style: _prose(10, inkPaper, w: FontWeight.w700))),
        ]),
      );

  Widget _bagPiece(String id, Map<String, dynamic>? item,
          {required bool on, required VoidCallback onTap}) =>
      GestureDetector(
        key: Key('tower_bag_$id'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: inkBlack,
              border: Border.all(
                  color: on
                      ? inkPaper
                      : rarityColor(item?['rarity']?.toString() ?? 'Common'),
                  width: on ? 2.4 : 1.6)),
          child: Center(
              child: ItemPixelIcon(id, item?['itemType']?.toString(),
                  size: IconSize.s32)),
        ),
      );

  /// The bar: the piece's name, then a row for each stat, green when the
  /// piece set aside beats the worn one and red when it falls short.
  Widget _compareBar(Map<String, dynamic> item, String id, AppLanguage lang,
      {required bool aside,
      required Map<String, dynamic>? Function(String?) row}) {
    final compare =
        aside ? towerGearCompareOf(widget.run, widget.data, id) : null;
    final worn = compare == null ? null : row(compare.wornId);
    final lines = gearStatLines(item, worn, lang)
        .where((l) => l.value != 0 || l.delta != 0)
        .toList();
    String fmt(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';
    return Container(
      key: const Key('tower_inventory_compare'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: inkBlack, border: Border.all(color: inkGold, width: 1.2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${item['itemName'] ?? id}', style: _display(14, inkPaper)),
        if (aside)
          Text(
              worn == null
                  ? tr(ref, 'slot_empty_compare_note')
                  : tr(ref, 'tower_gear_vs')
                      .replaceAll('{worn}', '${worn['itemName']}'),
              style: _prose(10.5, inkGrey)),
        const SizedBox(height: 4),
        Wrap(spacing: 10, runSpacing: 2, children: [
          for (final l in lines)
            Text(
                aside && worn != null && l.delta != 0
                    ? '${l.label} ${fmt(l.value)} (${l.delta > 0 ? '+' : ''}${fmt(l.delta)})'
                    : '${l.label} ${fmt(l.value)}',
                style: _prose(
                    11.5,
                    !aside || worn == null || l.delta == 0
                        ? inkPaper
                        : (l.delta > 0 ? inkGreenRise : inkRed),
                    w: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

/// The green of a rise in the bar.
const Color inkGreenRise = Color(0xFF6FBF73);

const String _hintKey = 'tower_inventory_hint_seen';

/// The one-time first-run line over the bonfire: "Double-tap your hero".
/// Gone for good once the inventory has been opened (or on a tap of it).
class TowerInventoryHint extends StatefulWidget {
  const TowerInventoryHint({super.key, required this.text});

  final String text;

  @override
  State<TowerInventoryHint> createState() => _HintState();
}

class _HintState extends State<TowerInventoryHint> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted && !(p.getBool(_hintKey) ?? false)) {
        setState(() => _show = true);
      }
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) => !_show
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: Container(
            key: const Key('tower_inventory_hint'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: inkBlack.withValues(alpha: 0.85),
                border: Border.all(color: inkGold, width: 1.2)),
            child: Text(widget.text, style: _prose(12, inkPaper)),
          ),
        );
}

/// The hint is spent: the inventory has been opened once.
Future<void> towerInventoryHintSpent() async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_hintKey, true);
  } catch (_) {}
}
