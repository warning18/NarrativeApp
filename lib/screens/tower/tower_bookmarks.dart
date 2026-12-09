// The Tower's bookmarks (v2.10.31, the user's pick: version A of each): three
// tabs hang from the top right of the floor screen, in the clan bookmarks'
// kit (ink cloth, a gold hem, a glyph and a small-caps label); the open one is
// red and longer, and its view drops over the floor. Read-only: Stats (the
// hero's abilities on the big radar, the Level Up nudges against their caps,
// HP and level), Gear (the hero with a tile for each slot) and Dice (the
// climb's dice like the Journey's, a ring of faces round the die).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart'
    show faceSkillId, limitedFaceAssignments, skillDisplayName;
import '../../data/sim_combat.dart';
import '../../data/tower/tower_session.dart' show towerSessionOf;
import '../../models/ally_state.dart'
    show equipmentBonusFor, equipmentScalingBonusFor;
import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_levelup_loot.dart'
    show towerNudgeClimbCapOf, towerNudgeStatCapOf;
import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';
import '../../theme/icon_sizes.dart';
import '../../theme/stitched_ink.dart' show InkFonts;
import '../../utils/pixel_icons/game_pixel_icons.dart';
import '../../widgets/ability_radar.dart'
    show abilityAbbrevKey, abilityRadarOrder;
import '../../widgets/die_tile.dart';
import '../../widgets/fight_sprites.dart' show heroWalkName;
import '../../widgets/item_stats.dart';
import '../../widgets/level_up_art.dart'
    show LevelUpStatsArea, LevelUpSymbol, levelUpHeroAsset;
import 'ink/ink_palette.dart';
import 'tower_basic_marks.dart';
import 'tower_ink_tabs.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_face_disc.dart';
import '../../widgets/rolling_die.dart';
import '../../widgets/die_skins.dart';
import 'tower_offer_view.dart' show towerDieName;
import 'tower_providers.dart' show towerChangesProvider, towerProvider;
import 'tower_discovery.dart';
import 'tower_motion.dart';
import 'tower_card_art.dart' show towerCardVignette, towerSpellFamily;
import '../../data/tower/tower_change.dart' show TowerChange;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_tables.dart' show TowerRewardKind;
import 'dart:math' as math;

enum TowerBookmark { stats, gear, dice }

TextStyle _prose(double s, Color c, {FontWeight? w}) => TextStyle(
    fontFamily: InkFonts.prose,
    fontSize: s,
    height: 1.2,
    color: c,
    fontWeight: w);
TextStyle _display(double s, Color c) =>
    TextStyle(fontFamily: InkFonts.display, fontSize: s, height: 1.1, color: c);

/// The tab a card gained goes to: a die and its faces to Dice, a piece of
/// gear (or a bundle of supplies) to Gear, everything that changes the hero
/// itself (a stat, a rank, a rule) to Stats.
TowerBookmark towerTabOf(TowerRewardKind kind) => switch (kind) {
      TowerRewardKind.die ||
      TowerRewardKind.skill ||
      TowerRewardKind.spell ||
      TowerRewardKind.fuse =>
        TowerBookmark.dice,
      TowerRewardKind.gear || TowerRewardKind.bundle => TowerBookmark.gear,
      _ => TowerBookmark.stats,
    };

/// The three tabs. [open] is the one whose view is showing, or null. A card
/// gained (TowerChange.gained) flies to the tab it changed, which pulses once
/// (v2.10.120; a quick pulse on Short, nothing when Off).
class TowerBookmarkTabs extends ConsumerStatefulWidget {
  const TowerBookmarkTabs({super.key, required this.open, required this.onTap});

  final TowerBookmark? open;
  final void Function(TowerBookmark) onTap;

  @override
  ConsumerState<TowerBookmarkTabs> createState() => _TowerBookmarkTabsState();
}

class _TowerBookmarkTabsState extends ConsumerState<TowerBookmarkTabs>
    with SingleTickerProviderStateMixin {
  final _keys = {for (final b in TowerBookmark.values) b: GlobalKey()};
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: TowerMotion.fly);
  final _hot = <TowerBookmark>{};

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _gained(TowerChange change) {
    final motion = TowerMotion.read(context, ref);
    if (motion.off || change.gained.isEmpty) return;
    final tabs = {for (final r in change.gained) towerTabOf(r.kind)};
    for (final t in tabs) {
      ref.read(towerDiscoveryProvider.notifier).reach(t.name);
    }
    _hot
      ..clear()
      ..addAll(tabs);
    _pulse.duration = motion.of(TowerMotion.fly);
    _pulse.forward(from: 0);
    if (!motion.full) return;
    // The card, small, from the middle of the floor to each tab.
    final overlay = Overlay.maybeOf(context);
    final size = MediaQuery.sizeOf(context);
    if (overlay == null) return;
    for (final reward in change.gained) {
      final tab = towerTabOf(reward.kind);
      final box = _keys[tab]!.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final to = box.localToGlobal(box.size.center(Offset.zero));
      final art = _vignetteOf(reward);
      late OverlayEntry entry;
      entry = OverlayEntry(
          builder: (_) => _FlyingCard(
              asset: art,
              from: Offset(size.width * 0.5, size.height * 0.45),
              to: to,
              onDone: () => entry.remove()));
      overlay.insert(entry);
    }
  }

  /// The picture on the card taken, as the card showed it (its element or its
  /// family where it has one).
  String _vignetteOf(TowerReward r) {
    Map<String, dynamic> row(dynamic schema) =>
        ((ref.read(localizedDbProvider(schema)).value ?? const {})[r.id]
                as Map?)
            ?.cast<String, dynamic>() ??
        const {};
    return switch (r.kind) {
      TowerRewardKind.skill || TowerRewardKind.rankUp => towerCardVignette(
          'skill',
          variant: '${row(skillsSchema)['element'] ?? ''}'),
      TowerRewardKind.spell => towerCardVignette('spell',
          variant: towerSpellFamily('${row(spellsSchema)['effect'] ?? ''}')),
      TowerRewardKind.clanOath => towerCardVignette('oath'),
      _ => towerCardVignette(r.kind.name),
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(towerChangesProvider, (_, next) => next.whenData(_gained));
    final open = widget.open;
    Widget tab(TowerBookmark b, String glyph, String key) {
      final isOpen = open == b;
      return GestureDetector(
        key: Key('tower_bookmark_${b.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(b),
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final p = _hot.contains(b) ? math.sin(math.pi * _pulse.value) : 0.0;
            return Transform.scale(
              scale: 1 + 0.18 * p,
              alignment: Alignment.topCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: [
                  if (p > 0)
                    BoxShadow(
                        color: inkGold.withValues(alpha: 0.9 * p),
                        blurRadius: 12 * p,
                        spreadRadius: 2 * p),
                ]),
                child: child,
              ),
            );
          },
          child: InkSeasonBehind(
              minWidth: 0,
              child: Padding(
                key: _keys[b],
                padding: const EdgeInsets.only(left: 2),
                child: InkTabTag(
                  open: isOpen,
                  child: Column(children: [
                    Image.asset(glyph,
                        width: IconSize.s32,
                        height: IconSize.s32,
                        filterQuality: FilterQuality.none),
                    const SizedBox(height: 2),
                    Text(tr(ref, key).toUpperCase(),
                        maxLines: 1,
                        style: _prose(8, inkPaper, w: FontWeight.w700)
                            .copyWith(letterSpacing: 0.4)),
                  ]),
                ),
              )),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (towerShows(ref, 'stats'))
          tab(TowerBookmark.stats, 'assets/visuals/ink/bm_stats.png',
              'tower_bm_stats'),
        if (towerShows(ref, 'gear'))
          tab(TowerBookmark.gear, 'assets/visuals/ink/bm_gear.png',
              'tower_bm_gear'),
        if (towerShows(ref, 'dice'))
          tab(TowerBookmark.dice, 'assets/visuals/ink/bm_dice.png',
              'tower_bm_dice'),
      ]),
    );
  }
}

/// A small card on its way to a tab: it shrinks and fades into it (380 ms).
class _FlyingCard extends StatefulWidget {
  const _FlyingCard(
      {required this.asset,
      required this.from,
      required this.to,
      required this.onDone});

  /// The picture of the card taken.
  final String asset;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<_FlyingCard> createState() => _FlyingCardState();
}

class _FlyingCardState extends State<_FlyingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: TowerMotion.fly)
        ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = Curves.easeInOutCubic.transform(_c.value);
            final at = Offset.lerp(widget.from, widget.to, t)!;
            final scale = 1 - 0.7 * t;
            return Stack(children: [
              Positioned(
                left: at.dx - 24 * scale,
                top: at.dy - 32 * scale,
                child: Opacity(
                  opacity: (1 - 0.6 * t).clamp(0.0, 1.0),
                  child: Container(
                    key: const Key('tower_flying_card'),
                    width: 48 * scale,
                    height: 64 * scale,
                    padding: EdgeInsets.all(3 * scale),
                    decoration: BoxDecoration(
                      color: inkPaper,
                      border: Border.all(color: inkGold, width: 2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Image.asset(widget.asset,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  ),
                ),
              ),
            ]);
          },
        ),
      );
}

/// The panel of an open bookmark, over the floor.
class TowerBookmarkPanel extends ConsumerWidget {
  const TowerBookmarkPanel({
    super.key,
    required this.run,
    required this.data,
    required this.which,
    required this.onClose,
  });

  final TowerRun run;
  final TowerData data;
  final TowerBookmark which;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = towerHeroOf(run, data);
    final title = switch (which) {
      TowerBookmark.stats => 'tower_bm_title_stats',
      TowerBookmark.gear => 'tower_bm_title_gear',
      TowerBookmark.dice => 'tower_bm_title_dice',
    };
    return Material(
      type: MaterialType.transparency,
      child: Column(
        key: Key('tower_bookmark_panel_${which.name}'),
        children: [
          const InkPanelEdge(),
          Expanded(
            child: ColoredBox(
              color: inkBlack,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
                child: _panelBody(ref, hero, title),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _panelBody(WidgetRef ref, SimCharacter hero, String title) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(tr(ref, title), style: _display(20, inkPaper)),
        const Spacer(),
        IconButton(
          key: const Key('tower_bookmark_close'),
          icon: const Icon(Icons.close, size: IconSize.s16, color: inkGrey),
          onPressed: onClose,
        ),
      ]),
      Expanded(
        child: switch (which) {
          TowerBookmark.stats => _StatsView(run: run, data: data, hero: hero),
          TowerBookmark.gear => _GearView(run: run, data: data, hero: hero),
          TowerBookmark.dice => _DiceView(data: data, hero: hero),
        },
      ),
    ]);
  }
}

Widget _chip(String t, {Color color = inkPaper, Widget? lead, Key? key}) =>
    Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.2),
          borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (lead != null) ...[lead, const SizedBox(width: 4)],
        Text(t, style: _prose(11, color, w: FontWeight.w700)),
      ]),
    );

Widget _pips(int n, int cap) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < cap; i++)
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
              color: i < n ? inkGold : Colors.transparent,
              border: Border.all(color: i < n ? inkGold : inkGrey),
              borderRadius: BorderRadius.circular(2)),
        ),
    ]);

Map<String, int> towerAbilitiesOf(SimCharacter h) => {
      'strength': h.strength,
      'dexterity': h.dexterity,
      'constitution': h.constitution,
      'intelligence': h.intelligence,
      'wisdom': h.wisdom,
      'perception': h.perception,
      'luck': h.luck,
      'charisma': h.charisma,
    };

// ------------------------------------------------------------------ stats
/// What the hero strikes and blocks with, as the fight works it out: the base
/// plus the worn gear's, plus what the gear's scaling gives for the stats.
({int armour, int damage}) _fightStats(TowerRun run, TowerData data) {
  final s = towerSessionOf(run, data);
  final scaling = equipmentScalingBonusFor(s.equippedItemIds, data.items,
      strength: s.strength,
      dexterity: s.dexterity,
      constitution: s.constitution,
      intelligence: s.intelligence);
  return (
    armour: s.baseArmor +
        equipmentBonusFor(s.equippedItemIds, data.items, 'armor') +
        scaling.armorBonus,
    damage: s.baseDamage +
        equipmentBonusFor(s.equippedItemIds, data.items, 'attackDamage') +
        scaling.damageBonus,
  );
}

class _StatsView extends ConsumerWidget {
  const _StatsView({required this.run, required this.data, required this.hero});

  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The nudges only count on rules 2 (rules 1 keeps its stat picks there).
    final nudge = run.rules >= 2 ? hero.pickedPoints : const <String, int>{};
    final total = nudge.values.fold<int>(0, (a, b) => a + b);
    final stats = _fightStats(run, data);
    return ListView(
      padding: const EdgeInsets.only(right: 8),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            InkSeal(
                key: const Key('tower_bm_hp'),
                value: '${hero.currentHealth}/${hero.maxHealth}',
                label: tr(ref, 'tower_bm_seal_hp'),
                red: true),
            InkSeal(
                value: '${hero.level}', label: tr(ref, 'tower_bm_seal_level')),
            InkSeal(
                key: const Key('tower_bm_armour'),
                value: '${stats.armour}',
                label: tr(ref, 'tower_bm_seal_armour')),
            InkSeal(
                key: const Key('tower_bm_damage'),
                value: '${stats.damage}',
                label: tr(ref, 'tower_bm_seal_damage')),
          ]),
        ),
        const SizedBox(height: 4),
        // The radar on Art's parchment wash, its grid and shape in dark ink.
        LayoutBuilder(builder: (context, box) {
          final side = math.min(box.maxWidth, 330.0);
          return Stack(alignment: Alignment.topCenter, children: [
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: InkRadarPaper(side: side)),
            LevelUpStatsArea(
                before: towerAbilitiesOf(hero),
                after: null,
                label: (k) => tr(ref, abilityAbbrevKey(k))),
          ]);
        }),
        if (run.rules >= 2) ...[
          Text(
              tr(ref, 'tower_bm_nudges')
                  .replaceAll('{n}', '$total')
                  .replaceAll('{cap}', '${towerNudgeClimbCapOf(run.rules)}'),
              key: const Key('tower_bm_nudges'),
              style: _prose(12, inkPaper, w: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(spacing: 10, runSpacing: 6, children: [
            for (final k in abilityRadarOrder)
              if ((nudge[k] ?? 0) > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  LevelUpSymbol(k, size: 16),
                  const SizedBox(width: 4),
                  _pips(nudge[k]!, towerNudgeStatCapOf(run.rules)),
                ]),
          ]),
        ],
      ],
    );
  }
}

// ------------------------------------------------------------------- gear
const _slots = ['Head', 'Weapon', 'Banner', 'Top', 'Bottom', 'Foot'];

class _GearView extends ConsumerStatefulWidget {
  const _GearView({required this.run, required this.data, required this.hero});

  final TowerRun run;
  final TowerData data;
  final SimCharacter hero;

  @override
  ConsumerState<_GearView> createState() => _GearViewState();
}

class _GearViewState extends ConsumerState<_GearView> {
  String? _slot;

  @override
  Widget build(BuildContext context) {
    final hero = widget.hero;
    final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
    Map<String, dynamic>? row(String? id) =>
        id == null ? null : (items[id] as Map?)?.cast<String, dynamic>();
    final selected = _slot ??
        _slots.firstWhere((s) => hero.equippedBySlot[s] != null,
            orElse: () => 'Weapon');
    Widget tile(String slot) {
      final id = hero.equippedBySlot[slot];
      final item = row(id);
      final isSel = slot == selected;
      return GestureDetector(
        key: Key('tower_gear_$slot'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _slot = slot),
        child: SizedBox(
          width: 92,
          child: Column(children: [
            InkSlotToken(
              silhouette: switch (slot) {
                'Head' => 'head',
                'Weapon' => 'weapon',
                'Banner' => 'banner',
                'Top' => 'body',
                'Bottom' => 'legs',
                _ => 'feet',
              },
              active: isSel,
              child: id == null
                  ? null
                  : ItemPixelIcon(id, item?['itemType']?.toString(),
                      size: IconSize.s48),
            ),
            const SizedBox(height: 3),
            Text(tr(ref, 'forge_slot_$slot').toUpperCase(),
                style: _prose(9, inkGrey, w: FontWeight.w700)
                    .copyWith(letterSpacing: 0.6)),
            Text(item?['itemName']?.toString() ?? '',
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: _prose(10.5, inkPaper)),
          ]),
        ),
      );
    }

    final walk = heroWalkName(hero.raceId, hero.professionId);
    final chosen = row(hero.equippedBySlot[selected]);
    return ListView(
      padding: const EdgeInsets.only(right: 8),
      children: [
        // The bag: the potions and antidotes the spoils gave (a bundle taken
        // flies to this tab, where they are shown).
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
              tr(ref, 'tower_bm_bag')
                  .replaceAll('{p}', '${widget.run.potions}')
                  .replaceAll('{a}', '${widget.run.antidotes}'),
              key: const Key('tower_bag_line'),
              style: _prose(12, inkPaper, w: FontWeight.w700)),
        ),
        SizedBox(
          height: 500,
          child: Stack(alignment: Alignment.center, children: [
            const Positioned(top: 258, child: InkPlinth(width: 120)),
            Image.asset(levelUpHeroAsset(walk),
                height: 300,
                filterQuality: FilterQuality.none,
                isAntiAlias: false),
            Positioned(top: 0, child: tile('Head')),
            Positioned(left: 0, top: 110, child: tile('Weapon')),
            Positioned(right: 0, top: 110, child: tile('Banner')),
            Positioned(left: 0, top: 235, child: tile('Top')),
            Positioned(right: 0, top: 235, child: tile('Bottom')),
            Positioned(bottom: 0, child: tile('Foot')),
          ]),
        ),
        if (chosen != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${chosen['itemName']}', style: _display(15, inkPaper)),
              const SizedBox(height: 4),
              ItemStatChips(
                  item: chosen,
                  language: ref.watch(appLanguageProvider),
                  compact: true,
                  deltaVsEmpty: false),
            ]),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------- dice
class _DiceView extends ConsumerStatefulWidget {
  const _DiceView({required this.data, required this.hero});

  final TowerData data;
  final SimCharacter hero;

  @override
  ConsumerState<_DiceView> createState() => _DiceViewState();
}

class _DiceViewState extends ConsumerState<_DiceView> {
  String? _die;
  int? _face;

  @override
  Widget build(BuildContext context) {
    final hero = widget.hero;
    final ids = hero.ownedDice.keys.toList();
    final inPlay = hero.diceId;
    final id = ids.contains(_die)
        ? _die!
        : (ids.contains(inPlay) ? inPlay : ids.first);
    final faces = hero.ownedDice[id] ?? const <Map<String, dynamic>>[];
    final lang = ref.watch(appLanguageProvider);
    // The skills of the faces of the die in play show on its discs, as the
    // fight rolls them (the picks that hold, a skill face's own skill).
    final kept = id == inPlay
        ? limitedFaceAssignments(faces, hero.diceSkillAssignments,
            widget.data.skills.cast<String, dynamic>())
        : const <String, String>{};
    String? placed(int i) =>
        id == inPlay ? faceSkillId(faces[i], kept['$i']) : null;
    final face = _face != null && _face! < faces.length ? faces[_face!] : null;
    final assigned = _face == null ? null : hero.diceSkillAssignments['$_face'];
    const abbr = {
      'Attack': 'ATK',
      'Defend': 'DEF',
      'Skill': 'SKL',
      'Heal': 'HEAL',
      'Mana': 'MANA',
    };
    // The die and its name stay; the rows of its faces scroll under them (a
    // column in a scroll, so every row is built, a die of twenty faces too).
    return Padding(
        padding: const EdgeInsets.only(right: 8),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // The dice the hero owns: a tag each, the one open underlined in red.
          if (ids.length > 1)
            SizedBox(
              height: 66,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final d in ids)
                  GestureDetector(
                    key: Key('tower_die_$d'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() {
                      _die = d;
                      _face = null;
                    }),
                    child: Container(
                      width: 64,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: d == id ? inkRed : Colors.transparent,
                                  width: 3))),
                      alignment: Alignment.center,
                      child: DieTile(
                          dieId: d,
                          faces: hero.ownedDice[d]!.length,
                          size: 52,
                          cutPaper: true,
                          glowing: d == inPlay),
                    ),
                  ),
              ]),
            ),
          // The die floats and turns in its alcove, above the pedestal.
          // (it scales down on a short screen)
          Flexible(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: InkAlcove(
                  die: RollingDie(
                      faceCount: faces.length,
                      face: _face ?? 0,
                      size: 72,
                      skin: dieSkinOf(id),
                      dieId: id,
                      glyphOf: (i) =>
                          towerDieGlyph(faces[i], skillId: placed(i))),
                ),
              ),
            ),
          ),
          Center(
              child:
                  Text(towerDieName(ref, id), style: _display(17, inkPaper))),
          Row(children: [
            Expanded(
              child: Text(
                  [
                    if (face != null) '${face['faceName'] ?? face['type']}',
                    if (face != null && face['type'] != 'Skill')
                      '${face['value']}',
                    if (assigned != null)
                      skillDisplayName(assigned, language: lang),
                  ].join(' · '),
                  style: _prose(12, inkGrey)),
            ),
            if (id == inPlay)
              _chip(tr(ref, 'tower_bm_in_play'), color: inkRed)
            else
              FilledButton(
                key: const Key('tower_die_play'),
                style: FilledButton.styleFrom(
                    backgroundColor: inkRed,
                    foregroundColor: inkPaper,
                    visualDensity: VisualDensity.compact),
                onPressed: () => ref
                    .read(towerProvider.notifier)
                    .chooseDie(id, data: widget.data),
                child: Text(tr(ref, 'tower_bm_play')),
              ),
          ]),
          const SizedBox(height: 8),
          // Every face: its number and its skill.
          Expanded(
            child: SingleChildScrollView(
              child: Column(children: [
                for (var i = 0; i < faces.length; i++)
                  KeyedSubtree(
                    key: Key('tower_die_face_$i'),
                    child: InkFaceRow(
                        index: i,
                        face: faces[i],
                        skillId: placed(i),
                        kindAbbr: abbr['${faces[i]['type']}'] ?? '',
                        selected: _face == i,
                        onTap: () => setState(() => _face = i)),
                  ),
                // The basic skills' ranks, one row each (v2.10.280).
                if (ref.watch(towerBasicMarksProvider) case final marks
                    when marks.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(tr(ref, 'tower_basic_section'),
                      key: const Key('tower_basic_section'),
                      style: _prose(12, inkGrey)),
                  const SizedBox(height: 4),
                  for (final e in marks.entries)
                    InkBasicSkillRow(faceType: e.key, mark: e.value),
                ],
              ]),
            ),
          ),
        ]));
  }
}
