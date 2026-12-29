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
import '../../widgets/ability_radar.dart'
    show abilityAbbrevKey, abilityRadarOrder;
import '../../widgets/die_tile.dart';
import '../../widgets/level_up_art.dart' show LevelUpStatsArea;
import 'ink/ink_palette.dart';
import 'tower_ink_tabs.dart';
import 'tower_skill_picture.dart';
import 'tower_spells_view.dart';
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
import 'tower_book_kit.dart';
import 'tower_book_dice.dart';
import '../../data/tower/tower_card_rarity.dart';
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

/// The hero's portrait, or the hero himself by the fire (2.10.555: no tab
/// banners): a card gained (TowerChange.gained) flies to it, which pulses
/// once (a quick pulse on Short, nothing when Off), and the tabs it changed
/// are reached (the Tower's discovery).
class TowerGainWatch extends ConsumerStatefulWidget {
  const TowerGainWatch({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TowerGainWatch> createState() => _TowerGainWatchState();
}

class _TowerGainWatchState extends ConsumerState<TowerGainWatch>
    with SingleTickerProviderStateMixin {
  final _key = GlobalKey();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: TowerMotion.fly,
  );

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
    _pulse.duration = motion.of(TowerMotion.fly);
    _pulse.forward(from: 0);
    if (!motion.full) return;
    // The card, small, from the middle of the floor to the hero.
    final overlay = Overlay.maybeOf(context);
    final size = overlaySizeOf(context);
    if (overlay == null) return;
    for (final reward in change.gained) {
      final box = _key.currentContext?.findRenderObject();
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
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final p = _pulse.isAnimating ? math.sin(math.pi * _pulse.value) : 0.0;
        // The glow only while it pulses: a decorated box takes taps, and the
        // hero's seat lets them through (QA's fire page).
        if (p <= 0) return child!;
        return Transform.scale(
          scale: 1 + 0.18 * p,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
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
      child: KeyedSubtree(key: _key, child: widget.child),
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
    // The hero's book (2.10.556): index tabs over a vellum page.
    Widget tab(TowerBookmark b, String sign, String key) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 2),
            child: TowerBookTab(
              key: Key('tower_ribbon_${b.name}'),
              sign: sign,
              label: tr(ref, key),
              open: b == which,
              onTap: () => onSwitch?.call(b),
            ),
          ),
        );
    return Material(
      type: MaterialType.transparency,
      child: Column(
        key: Key('tower_bookmark_panel_${which.name}'),
        children: [
          SizedBox(
            height: 50,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Only the tabs the climb has opened (the Tower's discovery:
                // Spells with Dice).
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: TowerBookClose(
                    key: const Key('tower_bookmark_close'),
                    label: tr(ref, 'close_button'),
                    onTap: onClose,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TowerBookPage(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                // A swipe turns the page (not on Dice: a drag there turns the
                // die).
                onHorizontalDragEnd: onSwitch == null ||
                        which == TowerBookmark.dice
                    ? null
                    : (d) {
                        const order = TowerBookmark.values;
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
                  TowerBookmark.dice => _DiceView(
                      run: run,
                      data: data,
                      hero: hero,
                    ),
                  TowerBookmark.spells => TowerSpellsView(
                      hero: hero,
                      run: run,
                      data: data,
                    ),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _pips(int n, int cap) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cap; i++)
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: i < n ? inkGold : Colors.transparent,
              border: Border.all(
                color: i < n ? inkGold : towerBookInk.withValues(alpha: 0.4),
              ),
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
    final nudge = run.rules >= 2 ? hero.pickedPoints : const <String, int>{};
    final total = nudge.values.fold<int>(0, (a, b) => a + b);
    final cap = run.rules >= 2 ? towerNudgeStatCapOf(run.rules) : 0;
    final stats = _fightStats(run, data);
    final abilities = towerAbilitiesOf(hero);
    Widget big(String value, String word, {Key? key, bool red = false}) =>
        Expanded(
          child: KeyedSubtree(
            key: key,
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: towerBookType(
                      30,
                      red ? inkRed : towerBookInk,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    word,
                    maxLines: 1,
                    style: towerBookType(
                      13,
                      towerBookInk.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    return ListView(
      children: [
        Row(
          children: [
            big(
              '${hero.currentHealth}/${hero.maxHealth}',
              tr(ref, 'tower_bm_seal_hp'),
              key: const Key('tower_bm_hp'),
              red: true,
            ),
            big('${hero.level}', tr(ref, 'tower_bm_seal_level')),
            big(
              '${stats.armour}',
              tr(ref, 'tower_bm_seal_armour'),
              key: const Key('tower_bm_armour'),
            ),
            big(
              '${stats.damage}',
              tr(ref, 'tower_bm_seal_damage'),
              key: const Key('tower_bm_damage'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // The star in ink straight on the page; each ability's Level Up
        // nudges as boxes under its corner (filled: taken), "+n" by its name.
        LayoutBuilder(
          builder: (context, box) {
            // The star fits the page under the four numbers with the climb's
            // line (whole at 360 x 640 x 1.3, the manager's check): the room
            // the screen leaves under the bar and the tabs.
            final scaler = MediaQuery.textScalerOf(context);
            final screen = MediaQuery.sizeOf(context).height -
                MediaQuery.paddingOf(context).vertical;
            final room = screen -
                56 -
                50 -
                40 -
                scaler.scale(52) -
                (run.rules >= 2 ? scaler.scale(36) : 0) -
                64;
            final side = math.max(
              200.0,
              math.min(box.maxWidth, math.min(330.0, room)),
            );
            final r = side / 2 - 50;
            final centre = Offset(side / 2, side / 2 + 4);
            return Center(
              child: SizedBox(
                width: side,
                height: side + 64,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    LevelUpStatsArea(
                      before: abilities,
                      after: null,
                      label: (k) {
                        final n = nudge[k] ?? 0;
                        final name = tr(ref, abilityAbbrevKey(k));
                        return n > 0 ? '$name +$n' : name;
                      },
                    ),
                    if (cap > 0)
                      for (final (i, k) in abilityRadarOrder.indexed)
                        Builder(
                          builder: (context) {
                            final a = -math.pi / 2 + i * 2 * math.pi / 8;
                            final p = centre +
                                Offset(math.cos(a), math.sin(a)) * (r + 30);
                            return Positioned(
                              left: p.dx - cap * 4.5,
                              top: p.dy +
                                  1 +
                                  scaler.scale(13) * 1.25 +
                                  scaler.scale(10) +
                                  9,
                              child: _pips(nudge[k] ?? 0, cap),
                            );
                          },
                        ),
                  ],
                ),
              ),
            );
          },
        ),
        if (run.rules >= 2)
          Text(
            tr(ref, 'tower_bm_nudges')
                .replaceAll('{n}', '$total')
                .replaceAll('{cap}', '${towerNudgeClimbCapOf(run.rules)}'),
            key: const Key('tower_bm_nudges'),
            textAlign: TextAlign.center,
            style: towerBookType(14, towerBookInk.withValues(alpha: 0.75)),
          ),
      ],
    );
  }
}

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

  /// The page's list: a die picked in the bag opens at its first faces.
  final ScrollController _list = ScrollController();

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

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
    final rarity = towerCardRarityOf(
      TowerReward(TowerRewardKind.die, id: id),
      widget.data,
    );
    List<int> facesOf(String skillId) => [
          for (var i = 0; i < faces.length; i++)
            if (placed(i) == skillId) i + 1,
        ];
    void skillPage(String skillId) => showTowerBookSkill(
          context,
          ref,
          run: widget.run,
          data: widget.data,
          hero: hero,
          skillId: skillId,
          faces: facesOf(skillId),
        );
    const ink = towerBookInk;
    // The book's Dice page (2.10.556): the hero's die standing in its alcove,
    // lit on the face tapped; its faces as rows; the other dice in the bag.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: Row(
            children: [
              SizedBox(
                width: 150 * 192 / 256,
                child: FittedBox(
                  child: InkAlcove(
                    die: RollingDie(
                      faceCount: faces.length,
                      face: _face ?? 0,
                      size: 72,
                      skin: dieSkinOf(id),
                      dieId: id,
                      glyphOf: (i) => towerDieGlyph(
                        faces[i],
                        skillId: placed(i),
                        lang: lang,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // The die on view keeps its tag's key (its row in the bag
                    // is gone while it stands here).
                    KeyedSubtree(
                      key: Key('tower_die_$id'),
                      child: Text(
                        towerDieName(ref, id),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: towerBookType(21, ink, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        TowerBookDots(rarity),
                        const SizedBox(width: 4),
                        if (id == inPlay)
                          Flexible(
                            child: Text(
                              tr(ref, 'tower_bm_in_play'),
                              key: const Key('tower_die_in_play'),
                              style: towerBookType(14, inkRed),
                            ),
                          ),
                      ],
                    ),
                    if (id != inPlay) ...[
                      const SizedBox(height: 6),
                      // A die chosen plays from the next fight.
                      GestureDetector(
                        key: const Key('tower_die_play'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => ref
                            .read(towerProvider.notifier)
                            .chooseDie(id, data: widget.data),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 40),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: inkRed,
                            border: Border.all(color: inkBlack, width: 2),
                          ),
                          child: Text(
                            tr(ref, 'tower_bm_use'),
                            style: towerBookType(
                              15,
                              inkPaper,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr(ref, 'tower_bm_use_note'),
                        maxLines: 2,
                        style: towerBookType(12, ink.withValues(alpha: 0.65)),
                      ),
                    ],
                    if (face != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          [
                            towerFaceLine(face, lang, ownName: true),
                            if (assigned != null)
                              skillDisplayName(assigned, language: lang),
                          ].join(' \u00b7 '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: towerBookType(13, ink.withValues(alpha: 0.7)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: SingleChildScrollView(
            controller: _list,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < faces.length; i++)
                  KeyedSubtree(
                    key: Key('tower_die_face_$i'),
                    child: TowerBookFaceRow(
                      index: i,
                      face: faces[i],
                      skillId: placed(i),
                      selected: _face == i,
                      onTap: () => setState(() => _face = i),
                      run: widget.run,
                      data: widget.data,
                      hero: hero,
                      onSkillPage: skillPage,
                    ),
                  ),
                if (ids.length > 1) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 6),
                    child: Text(
                      tr(ref, 'tower_bm_bag_title').toUpperCase(),
                      style: towerBookType(
                        12,
                        ink.withValues(alpha: 0.6),
                        spacing: 2,
                      ),
                    ),
                  ),
                  for (final d in ids)
                    if (d != id) _bagDie(d, inPlay, lang),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// A die in the bag: its tile, its name, its faces small; a tap shows it.
  Widget _bagDie(String d, String inPlay, AppLanguage lang) {
    final hero = widget.hero;
    final assignments = d == inPlay
        ? hero.diceSkillAssignments
        : towerDieAssignmentsOf(widget.run, widget.data, d);
    final faces = towerFacesAsRolled(
      hero.ownedDice[d] ?? const <Map<String, dynamic>>[],
      assignments,
      towerBastionKitOf(widget.run, hero),
    );
    final kept = limitedFaceAssignments(
      faces,
      assignments,
      widget.data.skills.cast<String, dynamic>(),
    );
    const ink = towerBookInk;
    return GestureDetector(
      key: Key('tower_die_$d'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _die = d;
          _face = null;
        });
        if (_list.hasClients) _list.jumpTo(0);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: towerBookRule, width: 2)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                DieTile(
                  dieId: d,
                  faces: faces.length,
                  size: 30,
                  cutPaper: true,
                  glowing: d == inPlay,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    towerDieName(ref, d),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: towerBookType(17, ink, weight: FontWeight.w700),
                  ),
                ),
                if (d == inPlay)
                  Text(
                    tr(ref, 'tower_bm_in_play'),
                    style: towerBookType(13, inkRed),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < faces.length && i < 8; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Builder(
                          builder: (context) {
                            final sid = faceSkillId(faces[i], kept['$i']);
                            return sid != null && sid.isNotEmpty
                                ? TowerBookSkillEmblem(
                                    skillId: sid,
                                    rarity: towerCardRarityOf(
                                      TowerReward(
                                        TowerRewardKind.skill,
                                        id: sid,
                                      ),
                                      widget.data,
                                    ),
                                    small: true,
                                  )
                                : Center(
                                    child: Text(
                                      '${faces[i]['value'] ?? ''}',
                                      style: towerBookType(
                                        16,
                                        towerBookInk,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
