// The Tower's bookmarks (v2.10.31, the user's pick: version A of each): three
// tabs hang from the top right of the floor screen, in the clan bookmarks'
// kit (ink cloth, a gold hem, a glyph and a small-caps label); the open one is
// red and longer, and its view drops over the floor. Read-only: Stats (the
// hero's abilities on the big radar, the Level Up nudges against their caps,
// HP and level), Gear (the hero with a tile for each slot) and Dice (the
// climb's dice like the Journey's, a ring of faces round the die).
import '../../widgets/overlay_place.dart';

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
import '../../theme/stitched_ink.dart' show inkDisplay, inkProse;
import '../../widgets/ability_radar.dart'
    show abilityAbbrevKey, abilityRadarOrder;
import '../../widgets/die_tile.dart';
import '../../widgets/level_up_art.dart' show LevelUpStatsArea, LevelUpSymbol;
import 'ink/ink_palette.dart';
import 'tower_ink_tabs.dart';
import 'tower_skill_picture.dart';
import 'tower_spells_view.dart';
import 'tower_vica.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_face_disc.dart';
import '../../widgets/rolling_die.dart';
import '../../widgets/die_skins.dart';
import 'tower_offer_view.dart' show towerDieName;
import 'tower_providers.dart' show towerChangesProvider, towerProvider;
import 'tower_discovery.dart';
import 'tower_inventory.dart';
import 'tower_motion.dart';
import 'tower_card_art.dart' show towerCardVignette, towerSpellFamily;
import '../../data/tower/tower_change.dart' show TowerChange;
import '../../data/tower/tower_rewards.dart' show TowerReward;
import '../../data/tower/tower_skill_face.dart' show towerDieAssignmentsOf;
import 'tower_bastion_view.dart';
import '../../data/tower/tower_tables.dart' show TowerRewardKind;

import 'dart:math' as math;

enum TowerBookmark { stats, gear, dice, spells }

/// The tab a card gained goes to: a die and its faces to Dice, a piece of
/// gear (or a bundle of supplies) to Gear, everything that changes the hero
/// itself (a stat, a rank, a rule) to Stats.
TowerBookmark towerTabOf(TowerRewardKind kind) => switch (kind) {
      TowerRewardKind.die ||
      TowerRewardKind.skill ||
      TowerRewardKind.fuse =>
        TowerBookmark.dice,
      TowerRewardKind.spell => TowerBookmark.spells,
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
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: TowerMotion.fly,
  );
  final _hot = <TowerBookmark>{};

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _gained(TowerChange change) {
    final motion = TowerMotion.read(context, ref);
    if (change.gained.isEmpty) return;
    final tabs = {for (final r in change.gained) towerTabOf(r.kind)};
    // The tab arrives with motion Off too; only its flight is motion's.
    for (final t in tabs) {
      ref.read(towerDiscoveryProvider.notifier).reach(t.name);
    }
    if (motion.off) return;
    _hot
      ..clear()
      ..addAll(tabs);
    _pulse.duration = motion.of(TowerMotion.fly);
    _pulse.forward(from: 0);
    if (!motion.full) return;
    // The card, small, from the middle of the floor to each tab.
    final overlay = Overlay.maybeOf(context);
    final size = overlaySizeOf(context);
    if (overlay == null) return;
    for (final reward in change.gained) {
      final tab = towerTabOf(reward.kind);
      final box = _keys[tab]!.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final to = toOverlay(
        context,
        box.localToGlobal(box.size.center(Offset.zero)),
      );
      final art = _vignetteOf(reward);
      final picture = _pictureOf(reward);
      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => _FlyingCard(
          asset: art,
          picture: picture,
          from: Offset(size.width * 0.5, size.height * 0.36),
          to: to,
          onDone: () => entry.remove(),
        ),
      );
      overlay.insert(entry);
    }
  }

  /// A skill's own picture, as its card showed it.
  Widget? _pictureOf(TowerReward r) => towerSkillPictureOf(
        r,
        ((ref.read(localizedDbProvider(skillsSchema)).value ?? const {})[r.id]
                as Map?)?['element']
            ?.toString(),
      );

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
          variant: '${row(skillsSchema)['element'] ?? ''}',
        ),
      TowerRewardKind.spell => towerCardVignette(
          'spell',
          variant: towerSpellFamily('${row(spellsSchema)['effect'] ?? ''}'),
        ),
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
      return TowerVicaTarget(
        id: 'tab_${b.name}',
        child: GestureDetector(
          key: Key('tower_bookmark_${b.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onTap(b),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) {
              final p =
                  _hot.contains(b) ? math.sin(math.pi * _pulse.value) : 0.0;
              return Transform.scale(
                scale: 1 + 0.18 * p,
                alignment: Alignment.topCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      if (p > 0)
                        BoxShadow(
                          color: inkGold.withValues(alpha: 0.9 * p),
                          blurRadius: 12 * p,
                          spreadRadius: 2 * p,
                        ),
                    ],
                  ),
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
                  child: Column(
                    children: [
                      Image.asset(
                        glyph,
                        width: IconSize.s32,
                        height: IconSize.s32,
                        filterQuality: FilterQuality.none,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr(ref, key).toUpperCase(),
                        maxLines: 1,
                        style: inkProse(
                          8,
                          inkPaper,
                          weight: FontWeight.w700,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (towerShows(ref, 'stats'))
            tab(
              TowerBookmark.stats,
              'assets/visuals/ink/bm_stats.png',
              'tower_bm_stats',
            ),
          if (towerShows(ref, 'gear'))
            tab(
              TowerBookmark.gear,
              'assets/visuals/ink/bm_gear.png',
              'tower_bm_gear',
            ),
          if (towerShows(ref, 'dice'))
            tab(
              TowerBookmark.dice,
              'assets/visuals/ink/bm_dice.png',
              'tower_bm_dice',
            ),
          if (towerShows(ref, 'dice'))
            tab(
              TowerBookmark.spells,
              'assets/visuals/ink/bm_spells.png',
              'tower_bm_spells',
            ),
        ],
      ),
    );
  }
}

/// A small card on its way to a tab: it shrinks and fades into it (380 ms).
class _FlyingCard extends StatefulWidget {
  const _FlyingCard({
    required this.asset,
    this.picture,
    required this.from,
    required this.to,
    required this.onDone,
  });

  /// The picture of the card taken.
  final String asset;

  /// Instead of [asset]: a skill's own picture.
  final Widget? picture;
  final Offset from;
  final Offset to;
  final VoidCallback onDone;

  @override
  State<_FlyingCard> createState() => _FlyingCardState();
}

class _FlyingCardState extends State<_FlyingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: TowerMotion.fly,
  )..forward().whenComplete(_end);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// A tap anywhere reads the flight to its end (the touch goes on to what
  /// lies under it).
  void _end() {
    if (_ended) return;
    _ended = true;
    widget.onDone();
  }

  bool _ended = false;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_c.value);
          final at = Offset.lerp(widget.from, widget.to, t)!;
          // The card as it lay on the table, then small into its tab.
          final scale = 1 - 0.78 * t;
          const w = 72.0, h = 96.0;
          return Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (_) => _end(),
                ),
              ),
              Positioned(
                left: at.dx - w / 2 * scale,
                top: at.dy - h / 2 * scale,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: (1 - 0.5 * t).clamp(0.0, 1.0),
                    child: Container(
                      key: const Key('tower_flying_card'),
                      width: w * scale,
                      height: h * scale,
                      padding: EdgeInsets.all(4 * scale),
                      decoration: BoxDecoration(
                        color: inkPaper,
                        border: Border.all(color: inkGold, width: 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: switch (widget.picture) {
                        final picture? => FittedBox(
                            child:
                                SizedBox(width: 96, height: 64, child: picture),
                          ),
                        null => Image.asset(
                            widget.asset,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.none,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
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
    this.onSwitch,
    this.ribbons = true,
  });

  /// The ribbon's tabs (Gear | Stats | Dice | Spells) switch the panel in place.
  final void Function(TowerBookmark)? onSwitch;

  /// The row of four buttons at the panel's top; off by the fire (fire B,
  /// 2.10.521: the hanging flags above already switch, and say the same),
  /// where the open tab's title stands instead.
  final bool ribbons;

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
      TowerBookmark.spells => 'tower_bm_title_spells',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: onSwitch == null || !ribbons
                  ? Text(tr(ref, title), style: inkDisplay(20, inkPaper))
                  : Row(
                      children: [
                        for (final b in const [
                          TowerBookmark.gear,
                          TowerBookmark.stats,
                          TowerBookmark.dice,
                          TowerBookmark.spells,
                        ])
                          Flexible(
                            child: GestureDetector(
                              key: Key('tower_ribbon_${b.name}'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onSwitch!(b),
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      b == which ? inkRed : Colors.transparent,
                                  border: Border.all(
                                    color: b == which ? inkGold : inkGrey,
                                    width: 1.2,
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  // Stats in its short word (« Carac. », as on
                                  // the banner): the long one shrank far below
                                  // its neighbours in French.
                                  child: Text(
                                    tr(
                                      ref,
                                      b == TowerBookmark.stats
                                          ? 'tower_bm_stats'
                                          : 'tower_bm_title_${b.name}',
                                    ),
                                    style: inkProse(
                                      12,
                                      b == which ? inkPaper : inkGrey,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            IconButton(
              key: const Key('tower_bookmark_close'),
              icon: const Icon(Icons.close, size: IconSize.s16, color: inkGrey),
              onPressed: onClose,
            ),
          ],
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            // Not on Dice: a drag there turns the die.
            onHorizontalDragEnd: onSwitch == null || which == TowerBookmark.dice
                ? null
                : (d) {
                    const order = [
                      TowerBookmark.gear,
                      TowerBookmark.stats,
                      TowerBookmark.dice,
                      TowerBookmark.spells,
                    ];
                    final v = d.primaryVelocity ?? 0;
                    final i = order.indexOf(which) +
                        (v < -200
                            ? 1
                            : v > 200
                                ? -1
                                : 0);
                    if (i >= 0 && i < order.length && order[i] != which) {
                      onSwitch!(order[i]);
                    }
                  },
            child: switch (which) {
              TowerBookmark.stats => _StatsView(
                  run: run,
                  data: data,
                  hero: hero,
                ),
              TowerBookmark.gear => TowerInventoryView(
                  run: run,
                  data: data,
                  hero: hero,
                ),
              TowerBookmark.dice => _DiceView(run: run, data: data, hero: hero),
              TowerBookmark.spells => TowerSpellsView(hero: hero),
            },
          ),
        ),
      ],
    );
  }
}

Widget _chip(String t, {Color color = inkPaper, Widget? lead, Key? key}) =>
    Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lead != null) ...[lead, const SizedBox(width: 4)],
          Text(t, style: inkProse(11, color, weight: FontWeight.w700)),
        ],
      ),
    );

Widget _pips(int n, int cap) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cap; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: i < n ? inkGold : Colors.transparent,
              border: Border.all(color: i < n ? inkGold : inkGrey),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );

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
  final scaling = equipmentScalingBonusFor(
    s.equippedItemIds,
    data.items,
    strength: s.strength,
    dexterity: s.dexterity,
    constitution: s.constitution,
    intelligence: s.intelligence,
  );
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              InkSeal(
                key: const Key('tower_bm_hp'),
                value: '${hero.currentHealth}/${hero.maxHealth}',
                label: tr(ref, 'tower_bm_seal_hp'),
                red: true,
              ),
              InkSeal(
                value: '${hero.level}',
                label: tr(ref, 'tower_bm_seal_level'),
              ),
              InkSeal(
                key: const Key('tower_bm_armour'),
                value: '${stats.armour}',
                label: tr(ref, 'tower_bm_seal_armour'),
              ),
              InkSeal(
                key: const Key('tower_bm_damage'),
                value: '${stats.damage}',
                label: tr(ref, 'tower_bm_seal_damage'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // The radar on Art's parchment wash, its grid and shape in dark ink.
        LayoutBuilder(
          builder: (context, box) {
            final side = math.min(box.maxWidth, 330.0);
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: InkRadarPaper(side: side),
                ),
                LevelUpStatsArea(
                  before: towerAbilitiesOf(hero),
                  after: null,
                  label: (k) => tr(ref, abilityAbbrevKey(k)),
                ),
              ],
            );
          },
        ),
        if (run.rules >= 2) ...[
          Text(
            tr(ref, 'tower_bm_nudges')
                .replaceAll('{n}', '$total')
                .replaceAll('{cap}', '${towerNudgeClimbCapOf(run.rules)}'),
            key: const Key('tower_bm_nudges'),
            style: inkProse(12, inkPaper, weight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              for (final k in abilityRadarOrder)
                if ((nudge[k] ?? 0) > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LevelUpSymbol(k, size: 16),
                      const SizedBox(width: 4),
                      _pips(nudge[k]!, towerNudgeStatCapOf(run.rules)),
                    ],
                  ),
            ],
          ),
        ],
      ],
    );
  }
}

// ------------------------------------------------------------------- dice
class _DiceView extends ConsumerStatefulWidget {
  const _DiceView({required this.run, required this.data, required this.hero});

  final TowerRun run;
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
    final lang = ref.watch(appLanguageProvider);
    // The skills of the die's faces show on its discs, as the fight rolls
    // them (the picks that hold, a skill face's own skill): the die in play,
    // or another with the skills it would play (#1832).
    final assignments = id == inPlay
        ? hero.diceSkillAssignments
        : towerDieAssignmentsOf(widget.run, widget.data, id);
    // As the fight rolls it: a Bastion Carver's Carved Guard and Bastion
    // Slam on their faces (#1902).
    final faces = towerFacesAsRolled(
      hero.ownedDice[id] ?? const <Map<String, dynamic>>[],
      assignments,
      towerBastionKitOf(widget.run, hero),
    );
    final kept = limitedFaceAssignments(
      faces,
      assignments,
      widget.data.skills.cast<String, dynamic>(),
    );
    String? placed(int i) => faceSkillId(faces[i], kept['$i']);
    final face = _face != null && _face! < faces.length ? faces[_face!] : null;
    // The skill set on the tapped face, of the die shown (a face of another
    // die named the skill on the same-numbered face of the die in play, the
    // December review).
    final assigned = _face == null ? null : assignments['$_face'];
    // The die and its name stay; the rows of its faces scroll under them (a
    // column in a scroll, so every row is built, a die of twenty faces too).
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The dice the hero owns: a tag each, the one open underlined in red.
          if (ids.length > 1)
            SizedBox(
              height: 66,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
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
                              width: 3,
                            ),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: DieTile(
                          dieId: d,
                          faces: hero.ownedDice[d]!.length,
                          size: 52,
                          cutPaper: true,
                          glowing: d == inPlay,
                        ),
                      ),
                    ),
                ],
              ),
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
                        towerDieGlyph(faces[i], skillId: placed(i), lang: lang),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Text(towerDieName(ref, id), style: inkDisplay(17, inkPaper)),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    if (face != null) towerFaceLine(face, lang, ownName: true),
                    if (assigned != null)
                      skillDisplayName(assigned, language: lang),
                  ].join(' · '),
                  style: inkProse(12, inkGrey),
                ),
              ),
              if (id == inPlay)
                _chip(tr(ref, 'tower_bm_in_play'), color: inkRed)
              else
                FilledButton(
                  key: const Key('tower_die_play'),
                  style: FilledButton.styleFrom(
                    backgroundColor: inkRed,
                    foregroundColor: inkPaper,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => ref
                      .read(towerProvider.notifier)
                      .chooseDie(id, data: widget.data),
                  child: Text(tr(ref, 'tower_bm_play')),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Every face: its number and its skill.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < faces.length; i++)
                    KeyedSubtree(
                      key: Key('tower_die_face_$i'),
                      child: InkFaceRow(
                        index: i,
                        face: faces[i],
                        skillId: placed(i),
                        kindAbbr: towerFaceKindAbbr(
                          '${faces[i]['type']}',
                          lang,
                        ),
                        selected: _face == i,
                        onTap: () => setState(() => _face = i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
