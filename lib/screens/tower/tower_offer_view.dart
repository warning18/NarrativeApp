// The cards of a won floor (v1.848, the-tower-designs.md screen 4, the loot
// dialog's design A in "choose one" mode): three cards of different kinds,
// the one in hand ringed and the others dimmed, Take for the card in hand,
// or leave them all for a mark.
import '../../widgets/weather_holes.dart' show NoWeather;
import 'tower_goblin_card_number.dart';
import 'dart:async';
import 'dart:math' as math;

import 'descent_words.dart';
import 'package:flutter/gestures.dart'
    show GestureBinding, PointerDownEvent, PointerEvent;
import 'package:flutter/material.dart';
import '../../widgets/tap_notice.dart' show noticesWaitForTap;

import '../../data/factions.dart' show Faction;
import '../../combat/combat_engine.dart'
    show SkillPowerKind, applySkillTier, maxSkillTier, skillPowerAt;
import '../../combat/enemy_intent.dart' show elementLabel;
import '../../combat/skill_extras.dart' show SkillExtras;
import '../../data/tower/tower_card_rarity.dart';
import 'tower_pinned_actions.dart';
import 'tower_halo.dart';
import 'tower_gear_effects.dart';
import 'ink/ink_reward_leaves.dart';

import '../../widgets/fit_words_text.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/dice_faces.dart' show dieDisplayName, skillDisplayName;
import '../../l10n/dice_names_fr.dart' show diceNamesFr;
import '../../data/tower/tower_coins.dart';
import '../../data/tower/tower_gear_choice.dart' show towerGearCompareOf;
import '../../utils/pixel_icons/game_pixel_icons.dart' show ItemPixelIcon;
import '../../widgets/item_stats.dart' show gearStatLines;
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_rare_cards.dart' show towerIsRareCard;
import '../../data/tower/tower_levelup_loot.dart'
    show towerBundleOf, towerLevelUpsTaken, towerNudgeOn;
import '../../data/tower/tower_rewards.dart';
import '../../data/tower/tower_rules4.dart'
    show
        towerGambleHintOf,
        towerGambleIsGood,
        towerGambleOutcomeShown,
        towerLootCardsOf;
import '../../data/tower/tower_pouch.dart'
    show
        towerClanStatChoices,
        towerGearPouchFewerOf,
        towerPouchesOf,
        towerPurseCatchId,
        towerPurseCatchShare;
import '../../data/tower/tower_run.dart';
import 'tower_die_sheet.dart' show showTowerDieSheet;
import '../../data/tower/tower_oath_terms.dart'
    show towerOathLevelAt, towerOathOf;
import 'tower_oath_card.dart';
import 'tower_oath_line.dart';
import 'tower_rank_die.dart';
import '../../data/tower/tower_tables.dart';
import '../../gamedata/db_schema.dart';
import '../../data/tower/tower_mastery.dart' show towerMasteryDice;
import '../../l10n/app_locale.dart';
import '../../widgets/inventory_parts.dart' show inventorySlotName;
import '../../theme/motion.dart';
import '../../l10n/app_strings.dart';
import 'tower_no_ink.dart';
import '../../providers/clans_provider.dart';
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import '../../widgets/clan_offer_gifts.dart';
import '../../widgets/level_up_art.dart' show LevelUpRibbon;
import '../../widgets/item_lore.dart' show itemRarityLabelFor;
import '../../widgets/pixel_banner.dart' show clanBannerId;
import '../../widgets/race_profession_cards.dart' show ClanDisc;
import '../../providers/game_db_providers.dart';
import '../../providers/tutorial_provider.dart' show towerLessonsProvider;
import '../../theme/icon_sizes.dart';
import '../../utils/pixel_icons/item_icons.dart' show ItemIcons;
import '../../utils/pixel_icons/pixel_icon.dart';
import '../../data/tower/tower_clans.dart'
    show towerClanRipple, towerGiftHealthOf;
import '../../data/tower/tower_events.dart';
import '../../theme/palette.dart' show Palette;
import 'ink/ink_palette.dart'
    show inkBlack, inkBoneLight, inkGold, inkGrey, inkOnPaper, inkRed;
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_card_art.dart';
import 'tower_print_card.dart'
    show
        TowerPrintCard,
        TowerPrintShape,
        towerPrintHalo,
        towerPrintInk,
        towerPrintRarityColor;
import '../../utils/pixel_icons/skill_icons.dart' show SkillIcons;
import 'tower_packet.dart' show towerPacketIsBetter;
import 'tower_pantheon.dart';
import 'tower_clan_cards.dart';
import 'tower_coin_view.dart';
import 'tower_pouch_step.dart';
import 'tower_discovery.dart' show towerDiscoveryOn, towerDiscoveryProvider;
import 'tower_providers.dart';
import 'tower_event_card.dart';
import 'tower_face_disc.dart';
import 'tower_skill_picture.dart';
import 'tower_swipe_card.dart';
import 'tower_tarot_card.dart';
import 'tower_styled_card.dart';
import '../../widgets/new_stamp.dart';
import 'tower_motion.dart';
import 'tower_tabs_clear.dart';
import 'tower_vica.dart';
import 'tower_warden_word.dart';

/// What a card reads: its kind, its name and what it does.
class TowerCardText {
  const TowerCardText(this.kind, this.name, this.text);

  final String kind;
  final String name;
  final String text;
}

/// A die's name in the reader's language: its English name is its id
/// ("lantern_die"), worded as a title.
String towerDieName(WidgetRef ref, String id) {
  // A calling's mastery die is in no table: its own name (#1763), never
  // "Rogue Mastery Die".
  for (final die in towerMasteryDice.values) {
    if (die.id == id) return tr(ref, die.nameKey);
  }
  // In French the dice have their own names (dice_names_fr.dart): the table's
  // row is English only, so the oath said "Court Die" under "Leur dé".
  final lang = ref.watch(appLanguageProvider);
  if (lang == AppLanguage.fr) {
    final french = dieDisplayName(id, language: lang);
    if (diceNamesFr.containsKey(id)) return french;
  }
  final row = ((ref.watch(localizedDbProvider(diceSchema)).value ??
          const {})[id] as Map?)
      ?.cast<String, dynamic>();
  final name = '${row?['diceName'] ?? id}';
  if (!name.contains('_')) return name;
  return name
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// The words of [reward] in the reader's language. [tier]: a rank-up's
/// skill's tier now (0 for the base skill, shown as rank 1); the card shows
/// the step, "rank 1 to 2".
TowerCardText towerCardText(WidgetRef ref, TowerReward reward, {int tier = 0}) {
  final lang = ref.watch(appLanguageProvider);
  Map<String, dynamic> row(DbSchema schema, String id) =>
      ((ref.watch(localizedDbProvider(schema)).value ?? const {})[id] as Map?)
          ?.cast<String, dynamic>() ??
      const {};
  String dieName(String id) => towerDieName(ref, id);
  switch (reward.kind) {
    case TowerRewardKind.die:
      return TowerCardText(tr(ref, 'tower_card_type_die'), dieName(reward.id),
          '${row(diceSchema, reward.id)['numberOfFaces'] ?? ''}');
    case TowerRewardKind.skill:
      // The card says what it is (the user's note: "Skill", not "Gift ·
      // Dominion"); the clan stays on its banner and its standing.
      return TowerCardText(
          tr(ref, 'tower_card_type_skill'),
          skillDisplayName(reward.id, language: lang),
          '${row(skillsSchema, reward.id)['description'] ?? ''}');
    case TowerRewardKind.spell:
      final r = row(spellsSchema, reward.id);
      return TowerCardText(tr(ref, 'tower_kind_spell'),
          '${r['spellName'] ?? reward.id}', '${r['description'] ?? ''}');
    case TowerRewardKind.rankUp:
      return TowerCardText(
          tr(ref, 'tower_card_type_upgrade'),
          // The name is the skill; the step ("rank 1 to 2") leads the text, so
          // a long French name does not wrap tight in the plate (Core's note
          // on #1134).
          skillDisplayName(reward.id, language: lang),
          '${tr(ref, 'tower_rank_up_step').replaceAll('{from}', '${tier + 1}').replaceAll('{to}', '${tier + 2}')}\n'
          // A basic skill (Strike, Guard...) raises every face of its kind on
          // every die the hero holds (v2.10.280).
          '${row(skillsSchema, reward.id)['basicFace'] is String ? tr(ref, 'tower_basic_rank_text_${'${row(skillsSchema, reward.id)['basicFace']}'.toLowerCase()}') : tr(ref, 'tower_rank_up_text')}');
    case TowerRewardKind.clanOath:
      // A clan offers its oath (Core's rule, v1.855; the card is the styled one).
      return TowerCardText(
          tr(ref, 'tower_kind_oath'),
          ref.watch(factionsProvider)[reward.id]?.shortFor(lang) ?? reward.id,
          tr(ref, 'tower_oath_card_cost'));
    // Rules 2's loot cards (the words are Core's; the styled card draws them).
    case TowerRewardKind.gear:
      final item = row(itemsSchema, reward.id);
      return TowerCardText(tr(ref, 'tower_kind_gear'),
          '${item['itemName'] ?? reward.id}', '${item['description'] ?? ''}');
    case TowerRewardKind.bundle:
      final bundle = towerBundleOf(reward.id);
      return TowerCardText(
          tr(ref, 'tower_kind_bundle'),
          tr(ref, 'tower_bundle_name'),
          towerBundleLine(
              (key) => tr(ref, key), bundle.potions, bundle.antidotes));
    case TowerRewardKind.purse:
      return TowerCardText(
          tr(ref, 'tower_kind_purse'),
          tr(
                  ref,
                  reward.amount == 1
                      ? 'tower_purse_name_one'
                      : 'tower_purse_name')
              .replaceAll('{n}', '${reward.amount}'),
          '');
    // Rules 4's cards (the words are Core's; the styled card draws them): the gamble
    // face down (never its outcome), the stat pick (its stat once chosen).
    case TowerRewardKind.gamble:
      return TowerCardText(
          tr(ref, 'tower_kind_gamble'), tr(ref, 'tower_gamble_name'), '');
    case TowerRewardKind.statPick:
      return TowerCardText(
          tr(ref, 'tower_kind_stat_pick'), tr(ref, 'tower_stat_pick_name'), '');
    // Rules 10's cards (Core's words, drafts for Narrative; off in the app):
    // a rare rule card, and the fuse card naming its two skills.
    case TowerRewardKind.rare:
      return TowerCardText(
          tr(ref, 'tower_kind_rare'),
          tr(ref, 'tower_rare_${reward.id}_name'),
          tr(ref, 'tower_rare_${reward.id}_text'));
    // The goblins' clan cards (rules 40), for their machine.
    case TowerRewardKind.goblin:
      return TowerCardText(
          tr(ref, 'tower_kind_goblin'),
          tr(ref, 'tower_goblin_${reward.id}_name'),
          '${tr(ref, 'tower_goblin_${reward.id}_text')} '
          '${tr(ref, 'tower_goblin_on_top')}');
    case TowerRewardKind.fuse:
      final inputs = [
        for (final id
            in (row(skillMergesSchema, reward.id)['inputSkillIDs'] as List?) ??
                const [])
          skillDisplayName('$id', language: lang),
      ];
      // The merges' rules (v2.10.449): the merged skill takes every face its
      // halves held.
      final both = ref.read(towerProvider).value?.run?.mergeRules ?? false;
      return TowerCardText(
          tr(ref, 'tower_kind_fuse'),
          skillDisplayName(reward.id, language: lang),
          tr(ref, both ? 'tower_fuse_text_both' : 'tower_fuse_text')
              .replaceAll('{a}', inputs.isEmpty ? '' : inputs.first)
              .replaceAll('{b}', inputs.length < 2 ? '' : inputs[1]));
  }
}

/// A clan's short name in the reader's language (factions.json).
String towerClanName(WidgetRef ref, String clanId) =>
    ref
        .watch(factionsProvider)[clanId]
        ?.shortFor(ref.watch(appLanguageProvider)) ??
    clanId;

/// Whether a card is a clan's gift that moves standings: a workshop card
/// (the goblin's machines) carries a clan's name but moves none (QA, 2 January
/// 2027: the page may not promise it).
bool _gives(TowerReward reward) =>
    reward.clan.isNotEmpty && reward.kind != TowerRewardKind.goblin;

/// What a gift of [clanId] moves, clan by clan: "Crows +2 · Dominion +1 ·
/// Vigil -1" (towerClanRipple).
String _towerRippleLine(
    WidgetRef ref, String clanId, TowerRun run, TowerData data,
    {bool others = false}) {
  // What the card really moves, as the clan line beside it counts
  // (tower_oath_line.dart): the oath's way before an oath is sworn (a gift
  // counts double there since 2.10.450), the skill rank after it. The
  // standing after the card, less the standing now (#1803).
  Map<String, int> count(TowerRun r) => towerOathSworn(run)
      ? towerStandingOf(r, data)
      : towerOathStandingOf(r, data);
  final before = count(run);
  final after = count(run.copyWith(taken: {
    ...run.taken,
    // After every floor taken, so the card counts last.
    1 << 20: TowerReward(TowerRewardKind.skill, clan: clanId),
  }));
  return [
    for (final key in towerClanRipple(clanId, data.clans, heat: run.heat).keys)
      if (!others || key != clanId)
        if ((after[key] ?? 0) - (before[key] ?? 0) case final n when n != 0)
          '${towerClanName(ref, key)} ${n > 0 ? '+' : ''}$n',
  ].join(' · ');
}

/// Where the standing toast's top stands under the status bar: below the
/// header and the four tabs that hang from it.
const double towerToastTop = 150;

/// The standing toast (a clan's gift taken): the Tower's iron notice, under
/// the header and below the four tabs, until the player's next tap (2.10.551,
/// the user: "no timed one please"; four seconds in the tests). That tap goes
/// through it to whatever is under it (a face of the placing step, a floor's
/// main button): it never swallows one, wherever the next step puts its
/// buttons. Toasts that come together show one after the other.
void showTowerStandingToast(BuildContext context, String text,
    {String? short}) {
  // The door page has its own slot above the doors: a notice never covers a
  // choice, so while it is up the short line goes there.
  if (_towerDoorSlots > 0 && short != null) {
    towerDoorNotice.value =
        _towerJoinNotices([towerDoorNotice.value ?? '', short]);
    return;
  }
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  if (noticesWaitForTap && _towerToastShowing != null) {
    // At most two wait behind the one showing (the manager, 551): the player
    // never taps a long string of them away; the oldest waiting goes.
    _towerToastWaiting.add((context, text, short));
    while (_towerToastWaiting.length > towerToastsWaitingMax) {
      _towerToastWaiting.removeAt(0);
    }
    return;
  }
  // Timed (the tests): one at a time, a new one replaces the one showing.
  _towerToastShowing?.remove();
  _towerToastShowing = null;
  _towerToastShort = short;
  final theme = Theme.of(context);
  final bar = theme.snackBarTheme;
  late final OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => _TowerToast(
            text: text,
            color: bar.backgroundColor ?? theme.colorScheme.inverseSurface,
            shape: bar.shape ??
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            style: bar.contentTextStyle ??
                theme.textTheme.bodyMedium!
                    .copyWith(color: theme.colorScheme.onInverseSurface),
            page: context,
            onDone: () {
              if (entry.mounted) entry.remove();
              if (identical(_towerToastShowing, entry)) {
                _towerToastShowing = null;
                _towerToastShort = null;
                // The next one in line, if its page is still there.
                while (_towerToastWaiting.isNotEmpty) {
                  final (page, next, nextShort) =
                      _towerToastWaiting.removeAt(0);
                  if (page.mounted) {
                    showTowerStandingToast(page, next, short: nextShort);
                    break;
                  }
                }
              }
            },
          ));
  _towerToastShowing = entry;
  overlay.insert(entry);
}

/// The standing toast on screen, if any, and those waiting their turn.
OverlayEntry? _towerToastShowing;
final List<(BuildContext, String, String?)> _towerToastWaiting = [];

/// The short form of the toast showing (for the door's slot), if it has one.
String? _towerToastShort;

/// The door page's notice: one short line in its own slot above the doors, a
/// tap closes it. Null when there is none.
final ValueNotifier<String?> towerDoorNotice = ValueNotifier<String?>(null);
int _towerDoorSlots = 0;

/// The notice's lines, one to a line (each clan on its own): a line already
/// there is not said twice.
String _towerJoinNotices(Iterable<String> lines) {
  final out = <String>[];
  for (final l in lines) {
    if (l.isNotEmpty && !out.contains(l)) out.add(l);
  }
  return out.join('\n');
}

/// Sets the door notice once the frame is built: a door page opens or closes
/// while another (fading out, or in) is still mounted, and its listener may
/// not be told in the middle of a build.
void _towerSetDoorNotice(String? Function() value) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    towerDoorNotice.value = value();
  });
  WidgetsBinding.instance.scheduleFrame();
}

/// A door page opened its slot: the toast showing or waiting (which it would
/// have stood over) becomes the slot's line; those waiting too, all of them,
/// joined (a player who moved two clans loses neither).
void towerDoorSlotOpened() {
  _towerDoorSlots++;
  final shorts = [
    if (_towerToastShort case final now?) now,
    for (final w in _towerToastWaiting)
      if (w.$3 case final next?) next,
  ];
  if (shorts.isEmpty) return;
  _towerToastShowing?.remove();
  _towerToastShowing = null;
  _towerToastShort = null;
  _towerToastWaiting.clear();
  _towerSetDoorNotice(
      () => _towerJoinNotices([towerDoorNotice.value ?? '', ...shorts]));
}

/// The door page closed: its slot and its line go (unless another door page
/// opened meanwhile).
void towerDoorSlotClosed() {
  _towerDoorSlots = math.max(0, _towerDoorSlots - 1);
  if (_towerDoorSlots == 0) {
    _towerSetDoorNotice(
        () => _towerDoorSlots == 0 ? null : towerDoorNotice.value);
  }
}

/// How many standing toasts may wait behind the one showing.
const int towerToastsWaitingMax = 2;

/// How many full-screen steps the standing toast would cover are up (the
/// place step, an event's card, a reward, the rest, the elder): while any
/// is, the toast waits, and shows once the last one closes.
final ValueNotifier<int> towerToastHold = ValueNotifier<int>(0);

/// Holds the standing toast back while [child] (a full-screen step) is up.
class TowerToastHold extends StatefulWidget {
  const TowerToastHold({super.key, required this.child});

  final Widget child;

  @override
  State<TowerToastHold> createState() => _TowerToastHoldState();
}

class _TowerToastHoldState extends State<TowerToastHold> {
  @override
  void initState() {
    super.initState();
    towerToastHold.value++;
  }

  @override
  void dispose() {
    towerToastHold.value--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _TowerToast extends StatefulWidget {
  const _TowerToast(
      {required this.text,
      required this.color,
      required this.shape,
      required this.style,
      required this.page,
      required this.onDone});

  final String text;
  final Color color;
  final ShapeBorder shape;
  final TextStyle style;

  /// The page that showed it: leaving it (or another page over it) takes
  /// the toast away.
  final BuildContext page;
  final VoidCallback onDone;

  @override
  State<_TowerToast> createState() => _TowerToastState();
}

class _TowerToastState extends State<_TowerToast> {
  bool _shown = false;
  bool _present = false;
  bool _ending = false;
  Timer? _gone, _watch;

  /// How long it has been seen, in the watch's steps of 100 ms: its four
  /// seconds run only while it shows.
  int _seenMs = 0;

  /// Whether it may show now: the page it belongs to is on top, and no
  /// full-screen step that it would cover is up (the place step, an event,
  /// a reward...: [TowerToastHold]). Held, it waits; it is not lost.
  bool get _free =>
      towerToastHold.value == 0 &&
      (ModalRoute.of(widget.page)?.isCurrent ?? true);

  @override
  void initState() {
    super.initState();
    // In at once when nothing holds it, faded in on the next frame.
    _present = _free;
    if (_present) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _present && !_ending) setState(() => _shown = true);
      });
    }
    // A SnackBar's own four seconds (the tests), or the next tap while it
    // shows (the game), then its fade; it goes with its page.
    _watch = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    if (noticesWaitForTap) {
      _routed = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    }
  }

  bool _routed = false;

  /// A tap anywhere while it shows ends it; the tap goes on.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent && _present && _shown && !_ending) {
      _end();
    }
  }

  void _end() {
    _ending = true;
    setState(() => _shown = false);
    _gone = Timer(Motion.base, widget.onDone);
  }

  void _tick() {
    if (!mounted || _ending) return;
    if (!widget.page.mounted) {
      widget.onDone();
      return;
    }
    final free = _free;
    if (free && _present) _seenMs += 100;
    if (free && !_present) {
      // In, then faded in on the next frame.
      setState(() => _present = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _present && !_ending) setState(() => _shown = true);
      });
    } else if (!free && _present) {
      // Held or covered: out at once, its time paused.
      setState(() => _present = _shown = false);
    }
    if (!noticesWaitForTap && _seenMs >= 4000) _end();
  }

  @override
  void dispose() {
    if (_routed) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    }
    _gone?.cancel();
    _watch?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_present) return const SizedBox.shrink();
    final top = MediaQuery.paddingOf(context).top + towerToastTop;
    return Positioned(
      left: 12,
      right: 12,
      top: top,
      // Read out as it comes, as a SnackBar is (a live region).
      child: Semantics(
        container: true,
        liveRegion: true,
        child: IgnorePointer(
          child: AnimatedOpacity(
            opacity: _shown ? 1 : 0,
            duration: Motion.base,
            child: Material(
              key: const Key('tower_standing_toast'),
              color: widget.color,
              shape: widget.shape,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Text(widget.text, style: widget.style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The toast's lines when a clan's gift is taken: each clan whose standing
/// moved, the one that rose with its Narrative line, "from to to".
List<String> _towerStandingToast(
        WidgetRef ref, Map<String, int> before, Map<String, int> after) =>
    [
      for (final MapEntry(:key, :value) in after.entries)
        if (value != (before[key] ?? 0))
          '${value > (before[key] ?? 0) ? tr(ref, 'tower_standing_toast_$key') : towerClanName(ref, key)} '
              '${tr(ref, 'tower_standing_step').replaceAll('{from}', '${before[key] ?? 0}').replaceAll('{to}', '$value')}',
    ];

/// The door page's lines: each clan whose standing moved, short ("Crows:
/// standing 0 → 1"), one to a line.
String _towerStandingShort(
        WidgetRef ref, Map<String, int> before, Map<String, int> after) =>
    [
      for (final MapEntry(:key, :value) in after.entries)
        if (value != (before[key] ?? 0))
          tr(ref, 'tower_standing_notice_$key')
              .replaceAll('{from}', '${before[key] ?? 0}')
              .replaceAll('{to}', '$value'),
    ].join('\n');

/// The standing line of a clan's card: "Standing 4/6" ([max] the oath's
/// step of the run when the line is about the oath: 4 on a climb whose oath
/// moves at its own pace, v2.10.447).
String towerStandingLabel(WidgetRef ref, int n, {int max = towerOathStep}) =>
    tr(ref, 'tower_standing_line')
        .replaceAll('{n}', '$n')
        .replaceAll('{max}', '$max');

/// The pips of a gift card of [clan] (tower_oath_line.dart), null after an oath.
({String word, int now, int gain, int max})? _oathPipsOf(
    WidgetRef ref, TowerRun run, TowerData data, TowerReward reward) {
  final clan = reward.clan;
  final p = towerOathPipsFor(run, data, clan);
  if (p == null) return null;
  // What taking this very card moves (the standing after it, less the
  // standing now, as Core counts it): the face shows it as new pips and
  // "+n" (2.10.520: a flat two said +2 where the card moved by 1).
  final before = towerOathStandingOf(run, data)[clan] ?? 0;
  final after = towerOathStandingOf(
          run.copyWith(taken: {...run.taken, 1 << 20: reward}), data)[clan] ??
      0;
  return (
    word: tr(ref, 'tower_oath_word'),
    now: p.now,
    gain: (after - before).clamp(0, p.max - p.now),
    max: p.max
  );
}

/// Whether [run]'s table is dealt as a hand of styled cards (rules 2's loot
/// and Level Up tables).
bool towerHandPageOf(TowerRun run) =>
    run.rules >= 2 &&
    run.offer.isNotEmpty &&
    (run.table == TowerTableKind.loot || run.table == TowerTableKind.levelUp);

/// The discovery id set once the player has taken a first card: the swipe
/// hint under the fan is told until then, never after.
const String towerCardTakenId = 'card_taken';

/// Whether [reward]'s words [text] are not on its face whole, so they are
/// said under the fan: a gamble's (its face is its back), or words longer
/// than the face holds. A piece of gear shows its numbers and says its
/// effect below (its lore is left to the inventory), a purse its coins, a
/// die its faces.
bool towerWordsCut(TowerReward reward, String text) => switch (reward.kind) {
      TowerRewardKind.gamble => true,
      TowerRewardKind.gear ||
      TowerRewardKind.purse ||
      TowerRewardKind.die =>
        false,
      TowerRewardKind.spell => text.length > 140,
      _ => text.length > 110,
    };

/// A card in hand with its rarity's smoky halo (towerCardRarityOf); none for a
/// common card.
Widget _hand(TowerReward reward, TowerData data, Widget card) =>
    towerPrintCardsOn && !towerPrintHalo && _towerIsPrint(reward)
        ? card
        : TowerHalo(
            index: towerCardRarityOf(reward, data), radius: 9, child: card);

/// [reward] as its styled card (the tables of rules 2 and the spoils sheet
/// draw it). [nudge]: the stat a skill raises, shown as a chip.
Widget towerStyledCardFor(
        WidgetRef ref, TowerRun run, TowerData data, TowerReward reward,
        {Key? key, String? nudge, int? nudgeFrom}) =>
    // The season's leaves and petals go behind every card, never over its words.
    InkSeasonBehind(
        minWidth: 100,
        child: _styledCardFor(ref, run, data, reward,
            key: key, nudge: nudge, nudgeFrom: nudgeFrom));

Widget _styledCardFor(
    WidgetRef ref, TowerRun run, TowerData data, TowerReward reward,
    {Key? key, String? nudge, int? nudgeFrom}) {
  Map<String, dynamic> row(DbSchema schema) =>
      ((ref.watch(localizedDbProvider(schema)).value ?? const {})[reward.id]
              as Map?)
          ?.cast<String, dynamic>() ??
      const {};
  // Rules 4's cards: the gamble face down, the stat pick in its own colour.
  if (reward.kind == TowerRewardKind.gamble) {
    return _gambleBackCard(ref, run, data, key: key);
  }
  if (reward.kind == TowerRewardKind.statPick) {
    final t = towerCardText(ref, reward);
    final choices = towerStatCardChoicesOf(run, data, reward);
    final words = _towerStatCardWords(ref, run, data, reward);
    if (towerPrintCardsOn) {
      // v8: "+1" large and the stat's word, its picture a medallion.
      return _towerPrintExtra(
        reward,
        data,
        (context, cover) => TowerPrintCard(
          key: key,
          slot: t.kind,
          name: '',
          rarity: 0,
          bigNumber: true,
          itemSize: 128,
          coverLeft: cover?.left ?? 0,
          coverRight: cover?.right ?? 0,
          item: ClipOval(
            child: Image.asset(
              'assets/visuals/tower_cards/stat_point.png',
              width: 128,
              height: 128,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),
          ),
          numbers: [
            (
              value: '+1',
              // The stat, or the two stats to choose between; "your choice"
              // for a free pick (three or more).
              word: choices.isNotEmpty && choices.length <= 2
                  ? [
                      for (final c in choices)
                        tr(ref, abilityAbbrevKey(c)).toUpperCase()
                    ].join(' / ')
                  : tr(ref, 'tower_stat_pick_choice').toUpperCase(),
            ),
          ],
        ),
      );
    }
    return TowerStyledCard(
      key: key,
      style: TowerCardStyle.statPick,
      kind: t.kind,
      // What the card gives, said as it plays (the December review: "+1
      // WIS" over "a stat of your choice"): a clan's card names its stat, or
      // the clan's stats it lets you choose between (v2.10.450); any other
      // stat card is a free choice, and its title names none.
      name: words?.name ?? tr(ref, 'tower_stat_pick_card'),
      text: words?.text ?? tr(ref, 'tower_stat_pick_text'),
      vignette: 'assets/visuals/tower_cards/stat_point.png',
      badge: const PixelIcon('assets/visuals/tower_icons/offer_stat.png',
          size: IconSize.s16,
          fallback: Icon(Icons.add, size: IconSize.s16, color: inkOnPaper)),
      nudge: choices.length == 1
          ? '+1 ${tr(ref, abilityAbbrevKey(choices.single))}'
          : '+1 ?',
    );
  }
  // Rules 10's cards: a rare rule card and the fuse card, each with its own
  // frame and picture (the fuse's name is the skill it makes).
  if (towerIsRareCard(reward)) {
    final t = towerCardText(ref, reward);
    final fuse = reward.kind == TowerRewardKind.fuse;
    final goblinCard = reward.kind == TowerRewardKind.goblin;
    final goblinNumber =
        goblinCard ? towerGoblinCardNumber(run, reward.id) : null;
    final rank = towerCardRarityOf(reward, data);
    if (towerPrintCardsOn) {
      final inputs = fuse
          ? [
              for (final id
                  in (row(skillMergesSchema)['inputSkillIDs'] as List?) ??
                      const [])
                '$id',
            ]
          : const <String>[];
      final power = fuse ? towerCardPowerLine(ref, run, data, reward) : null;
      final first = power?.split('\u00b7').first.trim() ?? '';
      final m = RegExp(r'^(\D*?)\s*(\d+)').firstMatch(first);
      final short = t.text.length <= 40 ? t.text : '';
      return _towerPrintExtra(
        reward,
        data,
        (context, cover) => TowerPrintCard(
          key: key,
          // A rule has no shape (the ink circle is the weapon's):
          // the medallion alone, a violet hairline. A goblin's machine card
          // has the ink circle behind its picture.
          shape: fuse
              ? TowerPrintShape.waveArc
              : goblinCard
                  ? TowerPrintShape.inkCircle
                  : null,
          edgeTint: fuse ? null : towerPrintRarityColor(rank),
          slot: t.kind,
          name: t.name,
          rarity: rank,
          coverLeft: cover?.left ?? 0,
          coverRight: cover?.right ?? 0,
          // The three clan cubes cover the ink circle: it is drawn wider.
          shapeScale: goblinCard &&
                  const {'steady_hands', 'spare_parts', 'sticky_mixture'}
                      .contains(reward.id)
              ? 1.15
              : 1,
          numberKey: fuse ? const Key('tower_card_power') : null,
          itemSize: fuse
              ? 90
              : goblinCard
                  ? 192
                  : 128,
          itemWidth: fuse ? 170 : null,
          item: goblinCard
              // Art's 96 px picture at twice its size, its pixels whole.
              ? Image.asset(
                  'assets/visuals/goblin_weapons/offers/${reward.id}.png',
                  width: 192,
                  height: 192,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink())
              : fuse
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < inputs.length && i < 2; i++) ...[
                          if (i > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                '+',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontFamily: 'Spectral',
                                  color: towerPrintInk,
                                ),
                              ),
                            ),
                          Image.asset(
                            SkillIcons.pathFor(inputs[i]),
                            width: 64,
                            height: 64,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.none,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox(width: 64, height: 64),
                          ),
                        ],
                      ],
                    )
                  : ClipOval(
                      child: Image.asset(
                        towerCardVignette('rare', variant: reward.id),
                        width: 128,
                        height: 128,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
          shapeDown: goblinCard &&
                  const {'steady_hands', 'spare_parts', 'sticky_mixture'}
                      .contains(reward.id)
              ? 18
              : 0,
          numbers: fuse && m != null
              ? [(value: m.group(2)!, word: m.group(1)!.trim().toUpperCase())]
              : goblinCard && goblinNumber != null
                  ? [
                      (
                        value: goblinNumber.value,
                        word: tr(ref, goblinNumber.word).toUpperCase(),
                      )
                    ]
                  : const [],
          lines: !fuse && short.isNotEmpty ? short : null,
        ),
      );
    }
    return _hand(
        reward,
        data,
        TowerStyledCard(
          key: key,
          style: fuse ? TowerCardStyle.fuse : TowerCardStyle.rare,
          kind: t.kind,
          name: t.name,
          text: t.text,
          vignette: fuse
              ? towerCardVignette('fuse')
              : towerCardVignette('rare', variant: reward.id),
          badge: PixelIcon(
              fuse
                  ? 'assets/visuals/tower_icons/offer_fuse.png'
                  : 'assets/visuals/tower_icons/offer_skill.png',
              size: IconSize.s16,
              fallback: Icon(fuse ? Icons.merge_type : Icons.auto_awesome,
                  size: IconSize.s16, color: inkOnPaper)),
          small: fuse,
          power: fuse ? towerCardPowerLine(ref, run, data, reward) : null,
        ));
  }
  final factions = ref.watch(factionsProvider);
  final tier = reward.kind == TowerRewardKind.rankUp
      ? towerHeroOf(run, data).skillTiers[reward.id] ?? 0
      : 0;
  final t = towerCardText(ref, reward, tier: tier);
  final gift = _gives(reward);
  final skillLike = reward.kind == TowerRewardKind.skill ||
      reward.kind == TowerRewardKind.rankUp;
  final k = switch (reward.kind) {
    TowerRewardKind.skill || TowerRewardKind.rankUp => 'skill',
    TowerRewardKind.spell => 'spell',
    _ => 'die',
  };
  final data0 = switch (reward.kind) {
    TowerRewardKind.skill || TowerRewardKind.rankUp => row(skillsSchema),
    TowerRewardKind.spell => row(spellsSchema),
    TowerRewardKind.die => row(diceSchema),
    _ => const <String, dynamic>{},
  };
  final style = switch (reward.kind) {
    _ when gift && !(towerPrintCardsOn && !towerPrintHalo) =>
      TowerCardStyle.gift,
    TowerRewardKind.skill => TowerCardStyle.skill,
    TowerRewardKind.rankUp => TowerCardStyle.rankUp,
    TowerRewardKind.spell => TowerCardStyle.spell,
    TowerRewardKind.gear => TowerCardStyle.gear,
    TowerRewardKind.bundle => TowerCardStyle.bundle,
    TowerRewardKind.purse => TowerCardStyle.purse,
    _ => TowerCardStyle.die,
  };
  final loot = reward.kind == TowerRewardKind.gear ||
      reward.kind == TowerRewardKind.bundle ||
      reward.kind == TowerRewardKind.purse;
  final String vignette;
  final Widget badge;
  if (loot) {
    vignette = towerCardVignette(reward.kind.name);
    badge = switch (reward.kind) {
      TowerRewardKind.bundle =>
        PixelIcon(ItemIcons.pathFor('potion_bundle'), size: IconSize.s16),
      TowerRewardKind.gear => const PixelIcon(
          'assets/visuals/tower_icons/offer_gear.png',
          size: IconSize.s16,
          fallback: Icon(Icons.shield, size: IconSize.s16, color: inkOnPaper)),
      _ => const PixelIcon('assets/visuals/tower_icons/offer_gold.png',
          size: IconSize.s16,
          fallback: Icon(Icons.monetization_on,
              size: IconSize.s16, color: inkOnPaper)),
    };
  } else {
    vignette =
        towerCardVignette(reward.kind == TowerRewardKind.rankUp ? 'upgrade' : k,
            variant: skillLike
                ? '${data0['element'] ?? ''}'
                : reward.kind == TowerRewardKind.spell
                    ? towerSpellFamily('${data0['effect'] ?? ''}')
                    : null);
    final icon = towerCardPicture(
        towerCardIcon(k, reward.id,
            faces: reward.kind == TowerRewardKind.die
                ? int.tryParse(t.text)
                : null),
        16,
        fallback: towerDiceFallback(16));
    badge = skillLike && !gift ? TowerOutlinedIcon(child: icon) : icon;
  }
  final faction = factions[reward.clan];
  final text = reward.kind == TowerRewardKind.die && t.text.isNotEmpty
      ? 'd${t.text}'
      : t.text;
  // A piece of gear shows its numbers against the piece worn (v2.10.144).
  final gearNumbers = reward.kind == TowerRewardKind.gear
      ? _towerGearNumbers(ref, run, data, reward.id)
      : null;
  // Art's ink ground behind a keyed emblem (v2.10.409); a card whose picture
  // has no keyed emblem (Ward, Heal, Hex, a clan's gift) keeps its paper.
  final emblem = gift
      ? null
      : towerCardEmblem(
          loot
              ? reward.kind.name
              : reward.kind == TowerRewardKind.rankUp
                  ? 'upgrade'
                  : k,
          variant: skillLike
              ? '${data0['element'] ?? ''}'
              : reward.kind == TowerRewardKind.spell
                  ? towerSpellFamily('${data0['effect'] ?? ''}')
                  : null);
  final ground = emblem == null ? null : towerCardGrounds[style];
  final card = TowerStyledCard(
    key: key,
    style: style,
    rarity: towerCardRarityOf(reward, data),
    printOk: _towerIsPrint(reward),
    printLine: _towerPrintLine(ref, run, reward),
    bigArt: skillLike && towerSkillFramePath(reward.id) != null,
    printType: reward.kind == TowerRewardKind.gear
        ? _towerGearPrintType(row(itemsSchema))
        : '',
    kind: reward.kind == TowerRewardKind.gear
        ? _towerGearKindWord(ref, reward.id, t.kind)
        : _towerKindWithElement(ref, run, data, reward, t.kind, data0),
    name: t.name,
    text: text,
    vignette: ground == null ? vignette : emblem!,
    ground: ground,
    panel: towerCardPanels[style],
    // A spell's words are the longest of the cards: a size down, a line more.
    small: reward.kind == TowerRewardKind.spell,
    contents: towerCardContentsOf(reward),
    art: towerPrintCardsOn
        ? _towerPrintArt(
            reward, vignette, towerSpellFamily('${data0['effect'] ?? ''}'))
        : reward.kind == TowerRewardKind.gear
            ? _towerGearArt(reward.id, onGround: ground != null)
            : towerSkillPictureOf(reward, '${data0['element'] ?? ''}'),
    badge: badge,
    stats: gearNumbers?.stats ??
        (towerPrintCardsOn && reward.kind == TowerRewardKind.spell
            ? [
                TowerCardStat(
                    tr(
                        ref,
                        run.professionId == 'mage'
                            ? 'face_mana_label_mage'
                            : 'mana_label'),
                    '${(data.spells[reward.id] as Map?)?['manaCost'] ?? ''}',
                    null)
              ]
            : const []),
    statsMore: gearNumbers?.more ?? 0,
    faces: reward.kind == TowerRewardKind.die
        ? TowerFaceRow(
            key: const Key('tower_card_faces'),
            faces: data.facesOf(reward.id),
            side: 26,
            alignment: WrapAlignment.center)
        : null,
    darkBadge: !loot &&
        (reward.kind == TowerRewardKind.die ||
            reward.kind == TowerRewardKind.spell ||
            gift),
    round: reward.kind == TowerRewardKind.purse,
    hue: gift && faction != null ? Color(faction.color | 0xFF000000) : null,
    flag: gift
        ? clanCardFlag(clanBannerId(reward.clan),
            plain: SizedBox(
                width: 40,
                height: 80,
                child: ColoredBox(
                    color: faction == null
                        ? inkGrey
                        : Color(faction.color | 0xFF000000))))
        : null,
    // A piece with a unique effect or a set says so on its face, briefly
    // (the words under the hand say what it does).
    note: reward.kind == TowerRewardKind.gear
        ? _towerGearNote(ref, run, data, reward.id)
        : reward.kind == TowerRewardKind.die
            ? towerNoInkLine(ref, run, data, reward.id)
            : reward.kind == TowerRewardKind.clanOath
                ? switch (towerClanDieOf(reward.id, data.dice)) {
                    final die? => towerNoInkLine(ref, run, data, die),
                    null => null,
                  }
                : gift
                    ? [
                        towerClanLine(ref, run, data, reward.clan),
                        // Rules 11: a weak branch's gift adds max health (the share is
                        // Core's, towerGiftHealthOf).
                        if (towerGiftHealthOf(reward, data.clans, run.rules) >
                            0)
                          tr(
                              ref,
                              towerKeyFor('tower_gift_health',
                                  descent: run.isDescent)),
                      ].join('\n')
                    : null,
    notePips: gift ? _oathPipsOf(ref, run, data, reward) : null,
    // A caster's die with no Mana face: the warning's rust (#1861).
    noteColor: reward.kind == TowerRewardKind.die ||
            reward.kind == TowerRewardKind.clanOath
        ? towerNoInkOnPaper
        : null,
    stamp: reward.kind == TowerRewardKind.rankUp ? '+1' : null,
    // The card in hand says the whole change ("INT 6→7", 2.10.520); a
    // resting card the gain alone.
    clanChip: gift && towerPrintCardsOn
        ? _towerClanChip(ref, run, data, reward, faction)
        : null,
    clanBannerId: gift ? reward.clan : null,
    nudge: nudge == null
        ? null
        : nudgeFrom != null
            ? '${tr(ref, abilityAbbrevKey(nudge))} $nudgeFrom→${nudgeFrom + 1}'
            : '+1 ${tr(ref, abilityAbbrevKey(nudge))}',
    power: towerCardPowerLine(ref, run, data, reward, nudge: nudge),
    cost: towerCardCostLine(ref, run, data, reward),
  );
  return _hand(reward, data, card);
}

/// What a power line says beyond the number its print card prints (the first
/// number and its word): the rest of the first part after its comma ("others
/// 6" of "Damage 12, others 6") and every part after a dot ("Lightning").
String? _towerPowerBeyondCard(String power) {
  final parts = power.split('\u00b7');
  final first = parts.first;
  final comma = first.indexOf(',');
  final rest = [
    if (comma >= 0) first.substring(comma + 1).trim(),
    ...parts.skip(1).map((p) => p.trim()),
  ].where((p) => p.isNotEmpty);
  return rest.isEmpty ? null : rest.join(' \u00b7 ');
}

/// A clan's gift on a print card: the clan's short name and what taking the
/// card moves ("Corneilles +2"); its small banner stands before it.
String _towerClanChip(WidgetRef ref, TowerRun run, TowerData data,
    TowerReward reward, Faction? faction) {
  final name = faction?.shortFor(ref.watch(appLanguageProvider)) ?? '';
  final pips = _oathPipsOf(ref, run, data, reward);
  return pips != null && pips.gain > 0 ? '$name +${pips.gain}' : name;
}

/// A skill card's kind line: with its element ("Compétence · Feu") when it
/// has no effect line to say it (2.10.520: the corner badge that showed it
/// is gone).
String _towerKindWithElement(WidgetRef ref, TowerRun run, TowerData data,
    TowerReward reward, String kind, Map<String, dynamic> row) {
  if (reward.kind != TowerRewardKind.skill &&
      reward.kind != TowerRewardKind.rankUp) {
    return kind;
  }
  if (towerCardPowerLine(ref, run, data, reward) != null) return kind;
  final element = '${row['element'] ?? ''}';
  if (element.isEmpty || element == 'None') return kind;
  return '$kind · ${elementLabel(element, ref.watch(appLanguageProvider))}';
}

/// The kind line of a gear card (v2.10.411): the piece's own category, in the
/// reader's language ("Weapon", "Shield", "Body", "Legs", "Head", "Feet",
/// "Banner": the forge's slot words), not the word "Gear". A shield is a
/// Weapon-slot piece that hits for nothing and blocks.
/// Whether [reward] is drawn as a print card (loot, a clanless skill, a spell,
/// a die): the rarity is its dots and its hairline, not a halo.
bool _towerIsPrint(TowerReward reward) => const {
      TowerRewardKind.gear,
      TowerRewardKind.skill,
      TowerRewardKind.rankUp,
      TowerRewardKind.spell,
      TowerRewardKind.die,
      TowerRewardKind.bundle,
      TowerRewardKind.purse,
    }.contains(reward.kind);

/// A print card of the cards of rules 10 (a stat point, a rare rule, a
/// fusion): [build] gets the hand's cover; wrapped like any card in hand.
Widget _towerPrintExtra(
  TowerReward reward,
  TowerData data,
  Widget Function(BuildContext, HandCardCover?) build,
) =>
    Builder(
      builder: (context) =>
          _hand(reward, data, build(context, HandCardCover.maybeOf(context))),
    );

/// The one short line of a skill with no number (Narrative's, 34 characters
/// at most): the four basic skills a rank-up can raise. The foes' skills and
/// the trimmed pool's are never offered, so they have none.
String? _towerPrintLine(WidgetRef ref, TowerRun run, TowerReward reward) {
  if (reward.kind != TowerRewardKind.skill &&
      reward.kind != TowerRewardKind.rankUp) {
    return null;
  }
  const basics = {'basic_strike', 'basic_guard', 'basic_mend', 'basic_focus'};
  if (!basics.contains(reward.id)) return null;
  final mage = reward.id == 'basic_focus' && run.professionId == 'mage';
  return tr(ref, 'skill_line_${reward.id}${mage ? '_mage' : ''}');
}

/// The picture of [reward] on a print card: the piece itself, a skill's own
/// emblem alone, a spell's emblem (or its picture until Art keys the other
/// three), the supplies, purse and die emblems without
/// their baked shadow (assets/visuals/tower_print/item_*.png).
Widget? _towerPrintArt(TowerReward reward, String vignette, String family) {
  Widget image(String path, double w, double h) => Image.asset(path,
      width: w,
      height: h,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, __, ___) => const SizedBox.shrink());
  switch (reward.kind) {
    case TowerRewardKind.gear:
      return KeyedSubtree(
          key: Key('tower_gear_art_${reward.id}'),
          child: ItemPixelIcon(reward.id, null, size: 160));
    case TowerRewardKind.skill:
    case TowerRewardKind.rankUp:
      final frame = towerSkillFramePath(reward.id);
      if (frame != null) return image(frame, 192, 192);
      return SkillIcons.hasOwn(reward.id)
          ? image(SkillIcons.pathFor(reward.id), 128, 128)
          : null;
    case TowerRewardKind.spell:
      final emblem = towerCardEmblem('spell', variant: family);
      // The Damage spells' scroll, cut to its drawing and drawn at the size of
      // the other emblems; the others (heal, ward, hex) are scenes: a round
      // medallion (the user's pick) until Art keys them.
      return emblem != null && emblem.contains('emblem_spell')
          ? image('assets/visuals/tower_print/item_spell_damage.png', 165, 114)
          : ClipOval(
              child: Image.asset(vignette,
                  width: 128,
                  height: 128,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none));
    case TowerRewardKind.bundle:
      return image('assets/visuals/tower_print/item_loot_item.png', 168, 112);
    case TowerRewardKind.purse:
      return image('assets/visuals/tower_print/item_loot_money.png', 192, 128);
    case TowerRewardKind.die:
      return image('assets/visuals/tower_print/item_die.png', 192, 128);
    default:
      return null;
  }
}

/// The print card's type of a piece of gear: weapon, shield, armour (body,
/// head, legs, feet) or charm (anything else worn).
String _towerGearPrintType(Map<String, dynamic> item) {
  final slot = '${item['equipSlot'] ?? ''}';
  if (slot == 'Weapon') {
    final shield = ((item['attackDamage'] as num?) ?? 0) == 0 &&
        ((item['armor'] as num?) ?? 0) > 0;
    return shield ? 'shield' : 'weapon';
  }
  return const {'Top', 'Head', 'Bottom', 'Foot'}.contains(slot)
      ? 'armour'
      : 'charm';
}

String _towerGearKindWord(WidgetRef ref, String itemId, String fallback) {
  final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
  final item = (items[itemId] as Map?)?.cast<String, dynamic>();
  final slot = '${item?['equipSlot'] ?? ''}';
  if (item == null || slot.isEmpty) return fallback;
  final shield = slot == 'Weapon' &&
      ((item['attackDamage'] as num?) ?? 0) == 0 &&
      ((item['armor'] as num?) ?? 0) > 0;
  return shield
      ? tr(ref, 'shield_short_label')
      : inventorySlotName(ref.watch(appLanguageProvider), slot);
}

/// What a gear card shows (v2.10.411): its numbers, each against the piece
/// worn ("ATK 4 +2", green better, red worse; no sign with nothing worn). No
/// slot icon, no worn piece's icon or name: the picture and the name say what
/// it is.
class _GearNumbers {
  const _GearNumbers(this.stats, this.more);
  final List<TowerCardStat> stats;
  final int more;
}

/// The numbers of a piece of gear its card does not print (the face holds the
/// best two: a resistance, an element's damage), said under the lifted card;
/// never compared with the piece worn.
List<String> towerGearFullLines(
    WidgetRef ref, TowerRun run, TowerData data, String itemId) {
  final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
  final item = (items[itemId] as Map?)?.cast<String, dynamic>();
  String fmt(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';
  final all = [
    for (final l in gearStatLines(item, null, ref.watch(appLanguageProvider)))
      if (l.value != 0) l,
  ];
  // As the card picks them: the short labels first (ATQ, ARM), else any.
  final short = [
    for (final l in all)
      if (l.label.length <= 4) l
  ];
  final onCard =
      (short.isEmpty ? all : short).take(2).map((l) => l.label).toSet();
  return [
    for (final l in all)
      if (!onCard.contains(l.label)) '${l.label} ${fmt(l.value)}',
  ];
}

/// Rows a gear card holds before "+n".
const int towerGearCardRows = 3;

_GearNumbers _towerGearNumbers(
    WidgetRef ref, TowerRun run, TowerData data, String itemId) {
  final items = ref.watch(localizedDbProvider(itemsSchema)).value ?? const {};
  Map<String, dynamic>? row(String? id) =>
      id == null ? null : (items[id] as Map?)?.cast<String, dynamic>();
  final compare = towerGearCompareOf(run, data, itemId);
  final item = row(itemId);
  final worn = row(compare.wornId);
  final lines = gearStatLines(item, worn, ref.watch(appLanguageProvider))
      .where((l) => l.value != 0)
      .toList();
  String fmt(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';
  final stats = [
    for (final l in lines)
      TowerCardStat(
          l.label, fmt(l.value), worn == null ? null : l.delta.round()),
  ];
  final shown = stats.take(towerGearCardRows).toList();
  return _GearNumbers(shown, stats.length - shown.length);
}

/// The gamble card dealt face down: a real card back (TowerCardBack). A hero
/// who reads it (Perception 3+) sees a gold band for a lucky card and a red
/// one for a bad one; at 5+ the card's name on a plate at its foot.
Widget _gambleBackCard(WidgetRef ref, TowerRun run, TowerData data,
    {Key? key}) {
  final hero = towerHeroOf(run, data);
  final hint = towerGambleHintOf(run, hero);
  final shown = towerGambleOutcomeShown(run, hero);
  if (towerPrintCardsOn) {
    // The print family's gamble card: a big question mark on a Tonga gesture,
    // the hint (good gold, bad red) as the edge's colour, the shown outcome
    // as its name.
    return TowerPrintCard(
      key: key,
      shape: null,
      slot: tr(ref, 'tower_kind_gamble'),
      name: shown == null ? '' : tr(ref, 'tower_gamble_${shown.name}'),
      rarity: 1,
      edgeTint: switch (hint) {
        TowerGambleHint.none => null,
        _ => towerGambleIsGood(run.gambleOutcome!) ? inkGold : inkRed,
      },
      item: const Text('?',
          style: TextStyle(
              fontFamily: 'Spectral',
              fontSize: 150,
              fontWeight: FontWeight.w700,
              height: 1,
              color: towerPrintInk,
              decoration: TextDecoration.none)),
      lines: shown == null ? tr(ref, 'tower_gamble_name') : null,
    );
  }
  return TowerCardBack(
    key: key,
    band: switch (hint) {
      TowerGambleHint.none => null,
      _ => towerGambleIsGood(run.gambleOutcome!) ? inkGold : inkRed,
    },
    name: shown == null ? null : tr(ref, 'tower_gamble_${shown.name}'),
  );
}

/// The words under the fan for a gamble card held: what a hero reads in it.
String _towerGambleHintLine(WidgetRef ref, TowerRun run, TowerData data) {
  final hero = towerHeroOf(run, data);
  final shown = towerGambleOutcomeShown(run, hero);
  return switch (towerGambleHintOf(run, hero)) {
    TowerGambleHint.none => tr(ref, 'tower_gamble_name'),
    TowerGambleHint.good => tr(ref, 'tower_gamble_hint_good'),
    TowerGambleHint.bad => tr(ref, 'tower_gamble_hint_bad'),
    TowerGambleHint.kind => tr(ref, 'tower_gamble_hint_kind')
        .replaceAll('{name}', tr(ref, 'tower_gamble_${shown?.name}')),
  };
}

/// A clan's gift taken: the standing it moved, as a toast (shown when the
/// choice is confirmed).
void towerShowStandingToast(BuildContext context, WidgetRef ref, TowerRun run,
    TowerData data, TowerReward? card) {
  if (card == null || card.clan.isEmpty) return;
  final before = towerStandingOf(run, data);
  final after = towerStandingOf(
      run.copyWith(taken: {...run.taken, run.floor: card}), data);
  final lines = _towerStandingToast(ref, before, after);
  if (lines.isNotEmpty) {
    // Under the header, and a tap goes through it: the steps that follow
    // put their faces and buttons anywhere (Place it here, Fight).
    showTowerStandingToast(context, lines.join('\n'),
        short: _towerStandingShort(ref, before, after));
  }
}

class TowerOfferView extends ConsumerStatefulWidget {
  const TowerOfferView({
    super.key,
    required this.run,
    required this.data,
    required this.onPick,
    this.event,
    this.cardTag,
    this.cardFooter,
    this.controls,
    this.byTheFire = false,
    this.boon = false,
  });

  /// A boon bought at a stall (#1741): the title says so, and there is no way
  /// to leave without choosing (the player paid for one of the three).
  final bool boon;

  /// Whether the floor rests by the bonfire: with nothing left on the table
  /// the flag goes on (tower_foe_banner.dart), no Continue button (v2.10.391).
  final bool byTheFire;

  /// Clean slots for what Core has not defined yet: a mark on a card (a "new
  /// synergy" tag), a line under its words (a price), and a control under the
  /// pick (reroll, banish). Nothing is given today.
  final Widget? Function(int index)? cardTag;
  final Widget? Function(int index)? cardFooter;
  final Widget? controls;

  /// The floor's event (towerEventOf): with the event modal off, a setback's
  /// test shows above the cards, rolled when the run moves on. With it on
  /// (v2.10.205) it waits for the last choice and opens as the modal, never
  /// over the cards (the user's bug: an event over a pouch's cards).
  final TowerEventView? event;

  final TowerRun run;
  final TowerData data;

  /// The card taken (its index), or null when all were left.
  final ValueChanged<int?> onPick;

  @override
  ConsumerState<TowerOfferView> createState() => _TowerOfferViewState();
}

class _TowerOfferViewState extends ConsumerState<TowerOfferView> {
  /// The card in hand: none until one is tapped or lifted (the middle one is in
  /// front, not chosen).
  int _held = -1;
  bool _done = false;

  bool get _has => _held >= 0 && _held < widget.run.offer.length;

  /// Card [i] chosen at once (a swipe up): the same as Take on it.
  void _choose(int i) {
    if (_done) return;
    setState(() => _held = i);
    _pick(i);
  }

  /// A card wrapped to be swiped up: it comes to the front as it lifts.
  Widget _swipable(int i, Widget card) {
    final reward = widget.run.offer[i];
    // A die's card reads in full on a long-press (its faces, v2.10.274) and,
    // since the card's tap acts, on a small (i) at its corner (527).
    return TowerSwipeToChoose(
      enabled: !_done,
      onLift: () => setState(() => _held = i),
      onChosen: () => _choose(i),
      child: reward.kind == TowerRewardKind.die
          ? GestureDetector(
              key: Key('tower_card_die_press_$i'),
              behavior: HitTestBehavior.translucent,
              onLongPress: () =>
                  showTowerDieSheet(context, widget.data, reward.id),
              child: Stack(clipBehavior: Clip.none, children: [
                card,
                // 44 dp to touch, a quiet 16 dp mark; the card's tap and swipe
                // stay under it.
                Positioned(
                  right: 0,
                  top: 0,
                  width: 44,
                  height: 44,
                  child: GestureDetector(
                    key: Key('tower_card_die_info_$i'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        showTowerDieSheet(context, widget.data, reward.id),
                    child: const Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, 6, 6, 0),
                        child: Icon(Icons.info_outline,
                            size: IconSize.s16, color: inkGrey),
                      ),
                    ),
                  ),
                ),
              ]))
          : card,
    );
  }

  /// Card [i] of the offer, as a tarot card or, narrow, a row.
  Widget _card(BuildContext context, int i, bool tarot, double room) {
    final reward = widget.run.offer[i];
    final held = i == _held;
    final dimmed = _has && !held;
    final key = Key('tower_card_$i');
    final tag = widget.cardTag?.call(i);
    final footer = widget.cardFooter?.call(i);
    late final String kind, name, text, art;
    late final Widget icon;
    int? rarity;
    Key? nameKey;
    final iconSize = tarot ? 22.0 : 44.0;
    if (reward.kind == TowerRewardKind.clanOath) {
      final faction = ref.watch(factionsProvider)[reward.id];
      final lang = ref.watch(appLanguageProvider);
      final clan = faction?.nameFor(lang) ?? reward.id;
      final die = towerClanDieOf(reward.id, widget.data.dice);
      kind = tr(ref, 'tower_kind_oath');
      name = tr(ref, 'tower_oath_title').replaceAll('{clan}', clan);
      nameKey = Key('tower_oath_title_${reward.id}');
      text = [
        ..._oathLines(reward.id),
        if (die != null) _oathDieText(die),
        if (die != null)
          ...[towerNoInkLine(ref, widget.run, widget.data, die)].nonNulls,
      ].join(' ');
      // The oath's vignette is the clan's own backdrop (the banner on its
      // plate); a clan without one keeps the stand-in.
      art = 'assets/visuals/cards/clans/backdrop_${reward.id}.png';
      icon = faction == null
          ? SizedBox(width: iconSize, height: iconSize)
          : ClanDisc(faction, size: iconSize);
    } else {
      final t = towerCardText(ref, reward, tier: _tierOf(reward));
      kind = t.kind;
      name = t.name;
      final isDie = reward.kind == TowerRewardKind.die;
      text =
          _withClan(reward, isDie && t.text.isNotEmpty ? 'd${t.text}' : t.text);
      final skillLike = reward.kind == TowerRewardKind.skill ||
          reward.kind == TowerRewardKind.rankUp;
      final k = switch (reward.kind) {
        TowerRewardKind.skill || TowerRewardKind.rankUp => 'skill',
        TowerRewardKind.spell => 'spell',
        _ => 'die',
      };
      final row = _row(reward);
      rarity = skillLike ? towerRarityIndex('${row['rarity'] ?? ''}') : null;
      // Art's keys: a skill by its element, a spell by its family (effect).
      art = towerCardVignette(k,
          variant: skillLike
              ? '${row['element'] ?? ''}'
              : reward.kind == TowerRewardKind.spell
                  ? towerSpellFamily('${row['effect'] ?? ''}')
                  : null);
      icon = towerCardPicture(
          towerCardIcon(k, reward.id,
              faces: isDie ? int.tryParse(t.text) : null),
          iconSize,
          fallback: towerDiceFallback(iconSize));
    }
    if (tarot) {
      // A lone card (the oath alone) is one of three, centred: not a
      // screen-high black tarot (#1145).
      final slots = widget.run.offer.length < 2 ? 3 : widget.run.offer.length;
      final w = (room - 8 * (slots - 1)) / slots;
      return _swipable(
          i,
          TowerTarotCard(
            key: key,
            halo: false,
            width: w,
            kind: kind,
            name: name,
            nameKey: nameKey,
            text: text,
            vignette: art,
            picture:
                towerSkillPictureOf(reward, '${_row(reward)['element'] ?? ''}'),
            icon: icon,
            rarity: rarity,
            lightBadge: reward.kind == TowerRewardKind.skill ||
                reward.kind == TowerRewardKind.rankUp,
            held: held,
            dim: dimmed,
            tag: tag,
            footer: footer,
            onTap: () => setState(() => _held = i),
          ));
    }
    return _swipable(
        i,
        TowerRowCard(
          key: key,
          kind: kind,
          name: name,
          nameKey: nameKey,
          text: text,
          icon: icon,
          rarity: rarity,
          held: held,
          dim: dimmed,
          tag: tag,
          footer: footer,
          onTap: () => setState(() => _held = i),
        ));
  }

  /// The clans' offer in the story's look (offer_dialog.dart): the gifts as a
  /// fanned hand of tier cards, each with its clan's banner and colour on the
  /// name band, and the oath as a wide row under them. What a card says and
  /// what a tap does are the Tower's own (the ripple and the standing stay
  /// in the card in hand's words under the table).
  Widget _clanTable(BuildContext context) {
    final offer = widget.run.offer;
    final lang = ref.watch(appLanguageProvider);
    final factions = ref.watch(factionsProvider);
    final gifts = <int>[
      for (var i = 0; i < offer.length; i++)
        if (offer[i].kind != TowerRewardKind.clanOath) i,
    ];
    final oaths = <int>[
      for (var i = 0; i < offer.length; i++)
        if (offer[i].kind == TowerRewardKind.clanOath) i,
    ];
    Color colourOf(String clanId) {
      final f = factions[clanId];
      return f == null ? inkGrey : Color(f.color | 0xFF000000);
    }

    Widget flagOf(String clanId, Color colour) => clanCardFlag(
          clanBannerId(clanId),
          plain:
              SizedBox(width: 40, height: 80, child: ColoredBox(color: colour)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final i in oaths) ...[
        Builder(builder: (context) {
          final reward = offer[i];
          final colour = colourOf(reward.id);
          final faction = factions[reward.id];
          final clan = faction?.shortFor(lang) ?? reward.id;
          // The sentence takes the full name ("Le Pacte des Cendres"): the
          // one-word name has no article to agree with.
          final clanFull = faction?.nameFor(lang) ?? reward.id;
          final die = towerClanDieOf(reward.id, widget.data.dice);
          final oath = widget.run.oathTerms ? towerOathOf(reward.id) : null;
          return _swipable(
              i,
              TowerClanOathRow(
                key: Key('tower_card_$i'),
                color: colour,
                flag: flagOf(reward.id, colour),
                icon: faction == null
                    ? const SizedBox(width: 32, height: 32)
                    : ClanDisc(faction, size: 32),
                name:
                    tr(ref, 'tower_oath_title').replaceAll('{clan}', clanFull),
                tags: [towerClanTag(tr(ref, 'tower_kind_oath'))],
                // Oaths v2: the approved card, its gain, cost and steps.
                terms: oath == null
                    ? null
                    : TowerOathTermsView(
                        oath: oath,
                        step: towerOathLevelAt(widget.run.floor,
                            descent: widget.run.isDescent),
                        descent: widget.run.isDescent),
                text: [
                  if (oath == null) tr(ref, 'tower_oath_line_${reward.id}'),
                  if (die != null) _oathDieText(die),
                  if (die != null)
                    ...[towerNoInkLine(ref, widget.run, widget.data, die)]
                        .nonNulls,
                ].join(' '),
                // A late oath (the clan below 6/6, v2.8.0) says why in the envoy's
                // voice; an earned one carries the clan's motto.
                greeting: _late(reward.id)
                    ? tr(ref, 'tower_oath_late_${reward.id}')
                    : faction?.mottoFor(lang) ?? '',
                clanName: clan,
                standing: towerOathLabel(
                    ref, _oathStanding[reward.id] ?? _oathStep, _oathStep),
                selected: _held == i,
                onTap: () => setState(() => _held = i),
              ));
        }),
        const SizedBox(height: 8),
      ],
      if (gifts.isNotEmpty)
        ClanHandFan(
          apart: true,
          cards: [
            for (final i in gifts)
              Builder(builder: (context) {
                final reward = offer[i];
                final colour = colourOf(reward.clan);
                final faction = factions[reward.clan];
                final t = towerCardText(ref, reward, tier: _tierOf(reward));
                final row = _row(reward);
                final rarity = '${row['rarity'] ?? ''}';
                final idx = towerRarityIndex(rarity) ?? 0;
                final isSkill = reward.kind == TowerRewardKind.skill ||
                    reward.kind == TowerRewardKind.rankUp;
                return TowerClanCard(
                  rarity: idx.clamp(0, 4),
                  color: colour,
                  flag: flagOf(reward.clan, colour),
                  icon: towerCardPicture(
                      towerCardIcon(isSkill ? 'skill' : 'die', reward.id),
                      IconSize.s32,
                      fallback: Icon(Icons.auto_awesome,
                          size: IconSize.s32, color: colour)),
                  // Art's cut-paper vignette fills the card's top: a skill's
                  // by its element, a spell's by its family, a die's own.
                  vignette: towerCardVignette(
                      isSkill
                          ? 'skill'
                          : reward.kind == TowerRewardKind.spell
                              ? 'spell'
                              : 'die',
                      variant: isSkill
                          ? '${row['element'] ?? ''}'
                          : reward.kind == TowerRewardKind.spell
                              ? towerSpellFamily('${row['effect'] ?? ''}')
                              : null),
                  picture:
                      towerSkillPictureOf(reward, '${row['element'] ?? ''}'),
                  lightBadge: reward.kind == TowerRewardKind.skill ||
                      reward.kind == TowerRewardKind.rankUp,
                  name: t.name,
                  tags: [
                    towerClanTag(t.kind.split(' · ').first),
                    if (rarity.isNotEmpty)
                      towerClanTag(itemRarityLabelFor(lang, rarity)),
                  ],
                  greeting: faction?.mottoFor(lang) ?? '',
                  clanName: faction?.shortFor(lang) ?? reward.clan,
                  ripple: _towerRippleLine(
                      ref, reward.clan, widget.run, widget.data),
                  standing:
                      towerClanLine(ref, widget.run, widget.data, reward.clan),
                  backdropId: reward.clan,
                  lit: _held == i,
                );
              }),
          ],
          keys: [for (final i in gifts) Key('tower_card_$i')],
          names: [
            for (final i in gifts)
              towerCardText(ref, offer[i], tier: _tierOf(offer[i])).name,
          ],
          lit: _has ? gifts.indexOf(_held) : -1,
          // The middle card is in front, none chosen.
          front: gifts.length ~/ 2,
          onTap: (k) => setState(() => _held = gifts[k]),
          onLift: (k) => setState(() => _held = gifts[k]),
          onSwipeUp: (k) => _choose(gifts[k]),
        ),
    ]);
  }

  /// The line under the cards while none is in hand.
  Widget _hint(BuildContext context) => !_tellsHow
      ? const SizedBox.shrink()
      : Padding(
          key: const Key('tower_card_hint'),
          padding: const EdgeInsets.only(top: 12),
          child: InkSeasonBehind(
            minWidth: 0,
            child: Text(tr(ref, 'tower_swipe_hint'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic)),
          ),
        );

  /// The card in hand, in full under the tarot row: its name and all its words
  /// at a readable size.
  Widget _detail(BuildContext context, int i) {
    final reward = widget.run.offer[i];
    final theme = Theme.of(context);
    late final String name, text;
    if (reward.kind == TowerRewardKind.clanOath) {
      final faction = ref.watch(factionsProvider)[reward.id];
      final clan =
          faction?.nameFor(ref.watch(appLanguageProvider)) ?? reward.id;
      final die = towerClanDieOf(reward.id, widget.data.dice);
      name = tr(ref, 'tower_oath_title').replaceAll('{clan}', clan);
      text = [
        ..._oathLines(reward.id),
        if (die != null) _oathDieText(die),
        if (die != null)
          ...[towerNoInkLine(ref, widget.run, widget.data, die)].nonNulls,
      ].join(' ');
    } else {
      final t = towerCardText(ref, reward, tier: _tierOf(reward));
      name = t.name;
      text = _withClan(
          reward,
          reward.kind == TowerRewardKind.die && t.text.isNotEmpty
              ? 'd${t.text}'
              : t.text);
    }
    return Padding(
      key: const Key('tower_card_detail'),
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: theme.textTheme.titleSmall),
        if (text.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text, style: theme.textTheme.bodySmall)),
        ..._rankDie(reward),
      ]),
    );
  }

  /// A rank-up's die under its words: the faces holding the skill are lit.
  List<Widget> _rankDie(TowerReward reward) =>
      reward.kind != TowerRewardKind.rankUp
          ? const []
          : [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TowerRankDie(
                    run: widget.run,
                    data: widget.data,
                    skillId: reward.id,
                    tier: _tierOf(reward),
                    nudge: _nudgeOf(reward),
                    showNumbers: !towerPrintCardsOn),
              ),
            ];

  /// A rank-up's skill's tier now (0 for any other card): the card names
  /// the step it gives (v2.4.0).
  int _tierOf(TowerReward reward) => reward.kind == TowerRewardKind.rankUp
      ? towerHeroOf(widget.run, widget.data).skillTiers[reward.id] ?? 0
      : 0;

  /// The rarity of a card as a number, for its halo: every kind has one
  /// (towerCardRarityOf: a skill's, a piece of gear's, a die's by its price, a
  /// spell's by its mana, an oath or a rare rule epic, a fuse legendary).
  int _rarityOf(TowerReward reward) => towerCardRarityOf(reward, widget.data);

  /// The halos of a row of tarot cards, each at its card's place and size.
  Widget _haloRow(List<TowerReward> offer, double room) {
    final slots = offer.length < 2 ? 3 : offer.length;
    final w = (room - 8 * (slots - 1)) / slots;
    return Row(
        mainAxisAlignment: offer.length < 2
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < offer.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            SizedBox(
              width: w,
              height: towerTarotCardHeight(w,
                  footer: widget.cardFooter?.call(i) != null),
              child: TowerHalo(
                  index: _rarityOf(offer[i]),
                  radius: 4,
                  child: const SizedBox.expand()),
            ),
          ],
        ]);
  }

  /// The table row of a skill, a spell or a die (its rarity, its profession).
  Map<String, dynamic> _row(TowerReward r) {
    final schema = switch (r.kind) {
      TowerRewardKind.skill || TowerRewardKind.rankUp => skillsSchema,
      TowerRewardKind.spell => spellsSchema,
      _ => diceSchema,
    };
    return ((ref.watch(localizedDbProvider(schema)).value ?? const {})[r.id]
                as Map?)
            ?.cast<String, dynamic>() ??
        const {};
  }

  /// The clans' way to their oath (v2.10.447): the skills' standing on an older climb;
  /// on a newer one gifts count double towards it and it is due at 4.
  Map<String, int> get _oathStanding =>
      towerOathStandingOf(widget.run, widget.data);

  /// "Their die: Lantern Die"; with the oaths' second version (rules 38) it
  /// comes after the first growth: "Their die after floor 15: ...".
  String _oathDieText(String die) => widget.run.oathTerms
      ? towerOathDieLine(ref, towerDieName(ref, die),
          descent: widget.run.isDescent)
      : tr(ref, 'tower_oath_die').replaceAll('{die}', towerDieName(ref, die));

  /// The standing at which the run's oath is dealt.
  int get _oathStep => towerOathStepOf(widget.run);

  /// A clan's oath card's words: at the oath's step its banner and standing,
  /// its own oath line and "One oath a climb" (the clans' offers), else the
  /// plain oath text.
  List<String> _oathLines(String clanId) {
    if (!towerClans.contains(clanId)) return [tr(ref, 'tower_oath_text')];
    final n = _oathStanding[clanId] ?? 0;
    return [
      if (_late(clanId)) tr(ref, 'tower_oath_late_$clanId'),
      if (n >= _oathStep)
        '${tr(ref, 'tower_unlock_banner_$clanId')} ${towerOathLabel(ref, n, _oathStep)}.',
      tr(ref, 'tower_oath_line_$clanId'),
      tr(ref, 'tower_one_oath'),
    ];
  }

  /// Whether [clanId]'s oath is offered early (v2.8.0): the clan is below the
  /// oath's step.
  bool _late(String clanId) =>
      towerClans.contains(clanId) && (_oathStanding[clanId] ?? 0) < _oathStep;

  /// A clan's gift's words: what it moves and the clan's standing now.
  String _withClan(TowerReward reward, String text) => !_gives(reward)
      ? text
      : [
          if (text.isNotEmpty) text,
          _towerRippleLine(ref, reward.clan, widget.run, widget.data),
          towerClanLine(ref, widget.run, widget.data, reward.clan),
        ].join('\n');

  void _pick(int? index) {
    if (_done) return;
    setState(() => _done = true);
    if (index != null) {
      ref
          .read(towerDiscoveryProvider.notifier)
          .reach(towerCardTakenId, tell: false);
      // A card taken: the line on how to take one has no more to say.
      ref.read(towerDiscoveryProvider.notifier).told('cards');
    }
    widget.onPick(index);
  }

  // -------------------------------------------------------------------------
  // The tables of the Level Up and loot rules (rules 2): the fanned hand in
  // the approved card styles, the Level Up's ribbon, the radar beside the
  // held card's words, Take, and "Not now" on the loot only.

  bool get _styled => towerHandPageOf(widget.run);

  /// The stat each card of the table raises for this hero (null: none, or its
  /// cap is reached), worked out once per table: the hero is replayed from
  /// the run, so it is not rebuilt on every frame. A table that changes (a
  /// card banished, a reroll) is worked out again, so no card keeps the stat
  /// of the card that sat in its place.
  List<TowerReward>? _nudgesOffer;
  List<String?> _nudgesCache = const [];
  List<String?> get _nudges {
    final offer = widget.run.offer;
    if (!identical(offer, _nudgesOffer)) {
      _nudgesOffer = offer;
      final hero = towerHeroOf(widget.run, widget.data);
      _nudgesCache = [
        for (final card in offer)
          card.kind == TowerRewardKind.skill ||
                  card.kind == TowerRewardKind.rankUp
              ? towerNudgeOn(hero, card, widget.data, rules: widget.run.rules)
              : null,
      ];
    }
    return _nudgesCache;
  }

  String? _nudgeOf(TowerReward reward) {
    final i = widget.run.offer.indexOf(reward);
    return i < 0 ? null : _nudges[i];
  }

  /// The hero's abilities now, once.
  late final Map<String, int> _base =
      _abilities(towerHeroOf(widget.run, widget.data));

  Map<String, int> _abilities(dynamic hero) => {
        'strength': hero.strength as int,
        'dexterity': hero.dexterity as int,
        'constitution': hero.constitution as int,
        'intelligence': hero.intelligence as int,
        'wisdom': hero.wisdom as int,
        'perception': hero.perception as int,
        'luck': hero.luck as int,
        'charisma': hero.charisma as int,
      };

  /// The "New" stamps of the offer on screen, worked out once per offer (an
  /// offer keeps its stamps while it is shown, even after a stall marks its
  /// goods as shown).
  List<TowerReward>? _stampOffer;
  List<bool> _stampCache = const [];
  List<bool> get _stamps {
    final offer = widget.run.offer;
    if (!identical(offer, _stampOffer)) {
      _stampOffer = offer;
      final progress = ref.read(towerProvider).value?.progress;
      _stampCache = [
        for (final r in offer) progress?.cardIsNew(r) ?? false,
      ];
    }
    return _stampCache;
  }

  bool _newAt(int i) => i < _stamps.length && _stamps[i];

  @override
  void initState() {
    super.initState();
    // A stall's goods are shown: not new in the next loot (Core's rule).
    if (widget.boon) {
      final shown = widget.run.offer;
      _stamps;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Only once the saved progress is loaded: the call saves it.
        if (mounted && ref.read(towerProvider).hasValue) {
          ref.read(towerProvider.notifier).cardsShown(shown);
        }
      });
    }
  }

  Widget _styledCard(int i) {
    final stat = _nudgeOf(widget.run.offer[i]);
    return towerStyledCardFor(ref, widget.run, widget.data, widget.run.offer[i],
        key: Key('tower_styled_$i'),
        nudge: stat,
        // In hand: the stat from what it is now to what it becomes.
        nudgeFrom: _has && _held == i && stat != null ? _base[stat] : null);
  }

  /// A card's name as its words under the fan say it (a clan's stat card
  /// names its stat).
  String _cardName(int i) {
    final reward = widget.run.offer[i];
    return _towerStatCardWords(ref, widget.run, widget.data, reward)?.name ??
        towerCardText(ref, reward, tier: _tierOf(reward)).name;
  }

  /// Whether [reward]'s words are a skill's own, under its effect line: a
  /// plain skill, a rank-up or a fusion with a number to say.
  bool _poetryUnderEffect(TowerReward reward) =>
      reward.clan.isEmpty &&
      (reward.kind == TowerRewardKind.skill ||
          reward.kind == TowerRewardKind.fuse) &&
      towerCardPowerLine(ref, widget.run, widget.data, reward) != null;

  /// Whether the swipe hint is still told: only until the first card taken.
  bool get _hintOn => !ref.watch(towerDiscoveryProvider
      .select((d) => d.unlocked.contains(towerCardTakenId)));

  /// The line that says how to take a card shows: not taken one yet, Vica not
  /// saying it, and the tutorial not skipped.
  bool get _tellsHow =>
      _hintOn && !_vicaSaysCards && ref.watch(towerLessonsProvider);

  /// Vica's line on the cards is up: the same words are not said twice, so
  /// the grey line under the cards waits for her to finish (the user's yes of
  /// 26 December; the line comes with the first offer, before a card is taken).
  bool get _vicaSaysCards => ref
      .watch(towerDiscoveryProvider.select((d) => d.pending.contains('cards')));

  /// What the card in hand cannot say whole, under the fan: the name, the
  /// effect and the words are on the held card itself, so only a long
  /// effect or a rare rule's (its face has none), a gamble's words or words
  /// too long for the face, a piece's effect and set, a rank-up's die and
  /// what a clan's gift moves are said here (less is more, v2.10.519).
  List<Widget> _styledWords(BuildContext context) {
    final theme = Theme.of(context);
    if (!_has) {
      return [
        if (_tellsHow)
          Text(tr(ref, 'tower_swipe_hint'),
              key: const Key('tower_card_hint'),
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic)),
      ];
    }
    final reward = widget.run.offer[_held];
    final words = _towerStatCardWords(ref, widget.run, widget.data, reward);
    final t0 = towerCardText(ref, reward, tier: _tierOf(reward));
    // A clan's stat card says what it gives here too.
    final t =
        words == null ? t0 : TowerCardText(t0.kind, words.name, words.text);
    final text = reward.kind == TowerRewardKind.gamble
        ? _towerGambleHintLine(ref, widget.run, widget.data)
        : reward.kind == TowerRewardKind.die && t.text.isNotEmpty
            ? (towerPrintCardsOn && reward.clan.isEmpty ? '' : 'd${t.text}')
            : t.text;
    final power = towerCardPowerLine(ref, widget.run, widget.data, reward,
        nudge: _nudgeOf(reward));
    // A print card says one number and one word: the full effect line, the
    // words and a die's faces are said here, under the hand.
    final printed = towerPrintCardsOn &&
        const {
          TowerRewardKind.statPick,
          TowerRewardKind.rare,
          TowerRewardKind.goblin,
          TowerRewardKind.fuse,
          TowerRewardKind.skill,
          TowerRewardKind.rankUp,
          TowerRewardKind.spell,
          TowerRewardKind.die,
          TowerRewardKind.bundle,
          TowerRewardKind.purse,
        }.contains(reward.kind);
    // The number the print card prints is not said again: only what comes
    // after it ("Dégâts 14 · Brûlure 2" says the burn).
    final powerShown = power == null
        ? null
        : !printed
            ? power
            : _towerPowerBeyondCard(power);
    final gearExtra = towerPrintCardsOn && reward.kind == TowerRewardKind.gear
        ? towerGearFullLines(ref, widget.run, widget.data, reward.id)
        : const <String>[];
    final warn = towerPrintCardsOn && reward.kind == TowerRewardKind.die
        ? towerNoInkLine(ref, widget.run, widget.data, reward.id)
        : null;
    final lines = [
      if (printed && reward.kind == TowerRewardKind.die)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: TowerFaceRow(
              key: const Key('tower_card_faces'),
              faces: widget.data.facesOf(reward.id),
              side: 30,
              alignment: WrapAlignment.start),
        ),
      if (powerShown != null &&
          (printed ||
              reward.kind == TowerRewardKind.rare ||
              towerPowerCutOnFace(context, power!,
                  paneled: reward.clan.isEmpty &&
                      reward.kind != TowerRewardKind.fuse,
                  small: reward.kind == TowerRewardKind.fuse ||
                      reward.kind == TowerRewardKind.spell)))
        Text(powerShown,
            key: const Key('tower_card_detail_power'),
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      // A piece's every number (resistances, an element's damage), never
      // compared with the piece worn (the user's rule).
      if (towerPrintCardsOn &&
          reward.kind == TowerRewardKind.gear &&
          gearExtra.isNotEmpty)
        Text(gearExtra.join(' \u00b7 '),
            key: const Key('tower_card_gear_numbers'),
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      // A caster's die with no Mana face for its spells.
      if (warn != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
                color: inkBlack.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(4)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(warn,
                  key: const Key('tower_card_no_ink'),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Palette.alert.shade200)),
            ),
          ),
        ),
      // A piece's unique effect and set (the December review).
      if (reward.kind == TowerRewardKind.gear)
        for (final line
            in towerGearEffectLines(ref, widget.run, widget.data, reward.id))
          Text(line,
              key: const Key('tower_card_gear_effect'),
              style: theme.textTheme.bodySmall),
      ..._rankDie(reward),
      // A print gift's pill has no room for the stat its skill raises.
      if (towerPrintCardsOn &&
          _gives(reward) &&
          reward.kind != TowerRewardKind.spell &&
          _nudgeOf(reward) != null)
        Text('+1 ${tr(ref, abilityAbbrevKey(_nudgeOf(reward)!))}',
            key: const Key('tower_card_nudge_line'),
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      // A print gift's pill says the clan and what it moves: the oath's pips
      // (or the rank once sworn) and the health line are said here.
      if (towerPrintCardsOn && _gives(reward)) ...[
        if (_oathPipsOf(ref, widget.run, widget.data, reward) case final pips?)
          Align(
              alignment: Alignment.centerLeft,
              child: TowerOathPips(
                  word: pips.word,
                  now: pips.now,
                  gain: pips.gain,
                  max: pips.max,
                  color: theme.textTheme.bodyMedium?.color ??
                      theme.colorScheme.onSurface))
        else
          Text(towerClanLine(ref, widget.run, widget.data, reward.clan),
              key: const Key('tower_clan_rank'),
              style: theme.textTheme.bodySmall),
        if (towerGiftHealthOf(reward, widget.data.clans, widget.run.rules) > 0)
          Text(
              tr(
                  ref,
                  towerKeyFor('tower_gift_health',
                      descent: widget.run.isDescent)),
              style: theme.textTheme.bodySmall),
      ],
      // A clan's card: its own standing is on its face (the pips, or the
      // rank once sworn); here only the other clans it moves, if any.
      if (_gives(reward))
        if (_towerRippleLine(ref, reward.clan, widget.run, widget.data,
                others: true)
            case final others when others.isNotEmpty)
          Text(tr(ref, 'tower_ripple_also').replaceAll('{list}', others),
              style: theme.textTheme.bodySmall),
      // The flavour sentence comes last: the facts above it are never the
      // ones cut off on a small phone.
      if (text.isNotEmpty &&
          (printed ||
              (!_poetryUnderEffect(reward) && towerWordsCut(reward, text))))
        Text(text, style: theme.textTheme.bodyMedium),
    ];
    // The guards find the held card's words by this key, even when the card
    // says them all.
    return [
      Column(
          key: const Key('tower_card_detail'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: lines),
    ];
  }

  /// The title of a table and the line under it (the Level Up's ribbon, or
  /// the floor cleared), clear of the bookmark tabs.
  List<Widget> _tableHeader(
      ThemeData theme, TowerRun run, bool levelUp, String hintKey) {
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return [
      if (levelUp)
        Padding(
          // Room for the bookmark tabs at the top right.
          padding: const EdgeInsets.only(left: 8, right: towerTabsReach),
          child: InkSeasonBehind(
              minWidth: 0,
              tight: true,
              child: LevelUpRibbon(
                  level: towerLevelUpsTaken(run) + 2,
                  levelLabel: tr(ref, 'level_field_label'))),
        )
      else
        // Beside the tabs, shrunk a little, or below them (2.10.417).
        TowerTabsClear(
          minScale: 0.35,
          // The health band already stands above (24 px of the tabs' 58).
          drop: 34,
          lines: [
            (
              widget.boon
                  ? tr(ref, 'tower_boon_title')
                  : tr(ref,
                          towerKeyFor('tower_cleared', descent: run.isDescent))
                      .replaceAll('{n}', '${run.floor}'),
              theme.textTheme.headlineSmall
            ),
          ],
          builder: (shrink) => InkSeasonBehind(
            minWidth: 0,
            tight: true,
            // A little margin: the glyphs reach past the text's box.
            child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                      widget.boon
                          ? tr(ref, 'tower_boon_title')
                          : tr(
                                  ref,
                                  towerKeyFor('tower_cleared',
                                      descent: run.isDescent))
                              .replaceAll('{n}', '${run.floor}'),
                      key: const Key('tower_cleared'),
                      style: theme.textTheme.headlineSmall),
                )),
          ),
        ),
      // A Level Up says nothing under its ribbon: the card in hand's badge
      // says what it raises (2.10.520).
      if (!levelUp && (hintKey != 'tower_choose_one' || run.offer.isNotEmpty))
        LayoutBuilder(builder: (context, box) {
          // Under the tabs on a narrow phone, unless the title above has
          // already gone below them (2.10.417): it is measured as the title's
          // TowerTabsClear does, in the same width.
          final titleBelow = !levelUp &&
              narrow &&
              towerTabsBelow(
                  context,
                  [
                    (
                      widget.boon
                          ? tr(ref, 'tower_boon_title')
                          : tr(
                                  ref,
                                  towerKeyFor('tower_cleared',
                                      descent: run.isDescent))
                              .replaceAll('{n}', '${run.floor}'),
                      theme.textTheme.headlineSmall
                    ),
                  ],
                  box.maxWidth,
                  minScale: 0.35);
          return Padding(
            // The floor's title sits beside the tabs: its line stays clear of them
            // (the Level Up's ribbon is wide, its line below the tabs). On a
            // narrow phone the line goes under the tabs, the width of the screen,
            // not a column of one word a line beside them.
            padding: EdgeInsets.only(
                top: !levelUp && narrow && !titleBelow ? 36 : 4,
                right: levelUp || narrow ? 0 : towerTabsReach),
            child: InkSeasonBehind(
              minWidth: 0,
              tight: true,
              // Beside the tabs the line is narrow (French at 320 dp, 1.3x text):
              // it shrinks before a word would break.
              child: FitWordsText(
                  tr(
                      ref,
                      widget.boon && hintKey == 'tower_choose_one'
                          ? 'tower_boon_choose'
                          : hintKey),
                  maxLines: 3,
                  key: const Key('tower_choose_line'),
                  // The lighter bone over the painted rooms (QA's read of
                  // 2.10.566).
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: inkBoneLight)),
            ),
          );
        }),
      // A Warden beaten: what it paid, under the header (#1855).
      if (!levelUp && !widget.boon)
        TowerWardenWord(run: run, data: widget.data),
    ];
  }

  /// A pouch opened (rules 7): nothing says so above its cards (the user's
  /// note: "we just did it"). A marker with no size stays, for the tests and
  /// the guards that read the step from it.
  List<Widget> _openedPouch(TowerRun run) => run.pouch == null
      ? const []
      : const [SizedBox.shrink(key: Key('tower_pouch_opened'))];

  /// The pouch step: the table's pouches face down, a tap opens one.
  Widget _pouchStep(BuildContext context, TowerController tower) {
    final theme = Theme.of(context);
    final run = widget.run;
    final pouches = towerPouchesOf(run, widget.data);
    // A Level Up's clans hang as banners in a pantheon (a loot table's pouches
    // stay the three backs).
    if (run.table == TowerTableKind.levelUp && towerPantheonFits(pouches)) {
      return KeyedSubtree(
        key: const Key('tower_pouch_step'),
        child: TowerPantheon(
            standingLine: (clan) => towerClanLine(ref, run, widget.data, clan),
            pouches: pouches,
            professionId: run.professionId,
            preferredStat: towerHeroOf(run, widget.data).preferredStat,
            statPace: run.clanOathPace,
            onOpen: (i) => tower.openPouch(i, data: widget.data)),
      );
    }
    return ListView(
      key: const Key('tower_pouch_step'),
      scrollCacheExtent: const ScrollCacheExtent.pixels(1600),
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
      children: [
        ..._tableHeader(theme, run, run.table == TowerTableKind.levelUp,
            'tower_pouch_pick'),
        const SizedBox(height: 14),
        TowerPouchStep(
            standingLine: (clan) => towerClanLine(ref, run, widget.data, clan),
            pouches: pouches,
            better: {
              for (final p in pouches)
                if (towerPacketIsBetter(run, p)) p
            },
            professionId: run.professionId,
            preferredStat: towerHeroOf(run, widget.data).preferredStat,
            statPace: run.clanOathPace,
            gearPieces:
                towerLootCardsOf(run) - towerGearPouchFewerOf(run.professionId),
            onOpen: (i) => tower.openPouch(i, data: widget.data)),
      ],
    );
  }

  Widget _styledTable(BuildContext context, TowerController tower) {
    final theme = Theme.of(context);
    final run = widget.run;
    final offer = run.offer;
    final levelUp = run.table == TowerTableKind.levelUp;
    // No radar on a Level Up's hand (2.10.520): the card in hand's badge
    // says the change ("INT 6→7"); the radar stays in the Stats tab. Its own
    // commit, so it can come back.
    const Widget? radar = null;
    final words = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _styledWords(context));
    return IgnorePointer(
        ignoring: _done,
        child: AnimatedOpacity(
            opacity: _done ? 0.35 : 1,
            duration: Motion.base,
            child: Stack(children: [
              // The rarest card's leaves, under the page (cards, words and
              // buttons all over them), and only the small back ones: the
              // player reads here (2.10.519).
              Positioned.fill(
                  child: InkRewardLeaves(
                      quiet: true,
                      rarity: [
                        for (final r in offer)
                          towerCardRarityOf(r, widget.data),
                      ].fold(0, math.max))),
              Positioned.fill(
                  child: _offerList(theme, run, levelUp, radar, words)),
            ])));
  }

  Widget _offerList(ThemeData theme, TowerRun run, bool levelUp, Widget? radar,
      Widget words) {
    final offer = run.offer;
    final tower = ref.read(towerProvider.notifier);
    final short = MediaQuery.sizeOf(context).height < 600;
    // Take, Change the hand and Not now stay fixed at the foot, always whole
    // (#1764, #1882). The header at the top; under it the hand and its words, centred in
    // the room left, the words in a place of their own so nothing jumps
    // when a card is taken in hand (2.10.519). A short room scrolls.
    // A Level Up's radar sits beside the words, in their room, so the hand
    // and all under it fit above Take without a scroll (a scrolled page cut
    // the raised card's top, QA 26 Dec).
    const radarSide = 150.0;
    final wordsRoom = radar != null ? radarSide + 16 : 64.0;
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ..._tableHeader(theme, run, levelUp,
                levelUp ? 'tower_levelup_hint' : 'tower_choose_one'),
            ..._openedPouch(run),
          ]),
        ),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final room = box.maxHeight - wordsRoom - (short ? 12 : 16);
            return SingleChildScrollView(
                child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.event?.kind == TowerEventKind.test &&
                              !towerEventModalOn) ...[
                            const SizedBox(height: 8),
                            TowerEventCard(widget.event!,
                                bagFull: run.potions >= towerBagCapOf(run)),
                          ],
                          if (widget.event?.kind == TowerEventKind.shortcut &&
                              (widget.event?.accepted ?? false)) ...[
                            const SizedBox(height: 8),
                            TowerShortcutWonLine(widget.event!),
                          ],
                          SizedBox(height: short ? 4 : 10),
                          TowerCardsRise(
                              child: ClanHandFan(
                            spread: true,
                            maxHeight: math.max(room, 200),
                            up: short ? 0.71 : 0.84,
                            lift: short ? 8 : 16,
                            cards: [
                              for (var i = 0; i < offer.length; i++)
                                _styledCard(i),
                            ],
                            keys: [
                              for (var i = 0; i < offer.length; i++)
                                Key('tower_card_$i')
                            ],
                            // Read out by screen readers ("New" first for a card
                            // never shown).
                            names: [
                              for (var i = 0; i < offer.length; i++)
                                _newAt(i)
                                    ? '${tr(ref, 'tower_new_said')}, ${_cardName(i)}'
                                    : _cardName(i)
                            ],
                            // The "New" stamp on a card the player was never shown
                            // (Core's cardIsNew; never on a rank-up, a purse, a
                            // gamble, a stat pick, a bundle or an oath).
                            stamp: NewStamp(
                                word: tr(ref, 'tower_new_stamp'),
                                label: tr(ref, 'tower_new_said')),
                            stamps: _stamps,
                            lit: _has ? _held : -1,
                            // Rules 10: a rule or fuse card, dealt last, is drawn in
                            // front.
                            front: towerHandFrontOf(offer),
                            onTap: (k) => setState(() => _held = k),
                            onLift: (k) => setState(() => _held = k),
                            onSwipeUp: _choose,
                          )),
                          ConstrainedBox(
                            constraints: BoxConstraints(minHeight: wordsRoom),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 6, 8, 0),
                                    // The words under the hand: the fall goes
                                    // behind them too.
                                    child: InkSeasonBehind(
                                        minWidth: 0, child: words),
                                  ),
                                ),
                                if (radar != null)
                                  SizedBox(width: radarSide, child: radar),
                              ],
                            ),
                          ),
                          if (widget.controls != null) widget.controls!,
                        ],
                      ),
                    )));
          }),
        ),
      ],
    );
    return TowerPinnedActions(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
      body: list,
      actions: _offerActions(run, levelUp, tower),
    );
  }

  /// The offer's fixed foot: Take on its own line; under it Change the hand
  /// and Not now side by side, or one above the other when a word of either
  /// would break in half a row (320 wide, French, 1.3x).
  Widget _offerActions(TowerRun run, bool levelUp, TowerController tower) {
    final take = NoWeather(
        child: FilledButton(
      key: const Key('tower_take'),
      onPressed: _done || !_has ? null : () => _pick(_held),
      child: Text(tr(ref, 'tower_take')),
    ));
    // No Reroll, Banish or skip on a boon bought (#1741).
    final coins = widget.boon
        ? null
        : TowerTableCoinRow(
            run: run,
            held: _held,
            gap: 0,
            onReroll: () {
              if (mounted) setState(() => _held = -1);
              tower.reroll(data: widget.data);
            },
            onBanish: (i) {
              if (mounted) setState(() => _held = -1);
              tower.banish(i);
            },
            onSkip: levelUp || _done || widget.boon ? null : () => _pick(null),
          );
    // No skip on a Level Up, nor on a boon bought; the loot keeps its mark.
    // What the bracket holds stays on one line ("(+2 pièces)" broke in
    // two, QA 26 Dec).
    final notNow = tr(ref, 'tower_not_now').replaceAllMapped(
        RegExp(r'\([^)]*\)'), (m) => m[0]!.replaceAll(' ', '\u00a0'));
    final refuse = levelUp || widget.boon
        ? null
        : TextButton(
            key: const Key('tower_refuse'),
            onPressed: _done ? null : () => _pick(null),
            style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
            // Its normal size, on two lines when it must, never shrunk.
            child: Text(notNow, maxLines: 2, textAlign: TextAlign.center),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        take,
        if (coins != null || refuse != null)
          LayoutBuilder(builder: (context, box) {
            final half = (box.maxWidth - 8) / 2;
            final style = Theme.of(context).textTheme.labelLarge;
            final scaler = MediaQuery.textScalerOf(context);
            bool whole(String words, double room) => words
                .split(RegExp(r'[ \n]+'))
                .every((w) => _wordWidth(w, style, scaler) <= room);
            final side = coins == null ||
                refuse == null ||
                (whole(notNow, half - 12) &&
                    whole(tr(ref, 'tower_hand_change'), half - 40));
            if (side) {
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  if (coins != null) Expanded(child: coins),
                  if (coins != null && refuse != null) const SizedBox(width: 8),
                  if (refuse != null) Expanded(child: refuse),
                ]),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [coins, const SizedBox(height: 4), refuse]),
            );
          }),
      ],
    );
  }

  /// How wide [word] draws in [style] at the reader's text size.
  static double _wordWidth(String word, TextStyle? style, TextScaler scaler) {
    final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1)
      ..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) => TowerStepSwitcher(
        // The pouch opens into its cards (the pouch step has its own exit).
        stepKey: widget.run.atPouchStep
            ? 'pouches_${widget.run.floor}'
            : 'cards_${widget.run.floor}',
        child: _table(context),
      );

  Widget _table(BuildContext context) {
    final theme = Theme.of(context);
    // Held before the dialogs of Reroll and Banish open: they answer after the
    // table may have changed under them.
    final tower = ref.read(towerProvider.notifier);
    final offer = widget.run.offer;
    final clans = offer
        .any((r) => r.clan.isNotEmpty || r.kind == TowerRewardKind.clanOath);
    if (widget.run.atPouchStep) return _pouchStep(context, tower);
    if (_styled) return _styledTable(context, tower);
    // A card taken (a swipe, or Take): the offer quiets and takes no more touches
    // while the floor moves on.
    return IgnorePointer(
        ignoring: _done,
        child: AnimatedOpacity(
            opacity: _done ? 0.35 : 1,
            duration: Motion.base,
            child: ListView(
              // The clans' table is tall: its Not now stays built below the fold.
              scrollCacheExtent: const ScrollCacheExtent.pixels(1600),
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
              children: [
                // Clear of the bookmark tabs at the top right (the title
                // shrinks to the room beside them, the line under it wraps).
                TowerTabsClear(
                  minScale: 0.35,
                  drop: 34,
                  lines: [
                    (
                      widget.boon
                          ? tr(ref, 'tower_boon_title')
                          : tr(
                                  ref,
                                  towerKeyFor('tower_cleared',
                                      descent: widget.run.isDescent))
                              .replaceAll('{n}', '${widget.run.floor}'),
                      theme.textTheme.headlineSmall
                    ),
                  ],
                  builder: (shrink) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The season's leaves fall behind the title.
                        InkSeasonBehind(
                          minWidth: 0,
                          tight: true,
                          // A little margin: the glyphs reach past the text's box.
                          child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                    widget.boon
                                        ? tr(ref, 'tower_boon_title')
                                        : tr(
                                                ref,
                                                towerKeyFor('tower_cleared',
                                                    descent:
                                                        widget.run.isDescent))
                                            .replaceAll(
                                                '{n}', '${widget.run.floor}'),
                                    key: const Key('tower_cleared'),
                                    style: theme.textTheme.headlineSmall),
                              )),
                        ),
                        // No cards left (taken, or none rolled): nothing to
                        // choose (the user's screenshot of 9 December).
                        if (widget.run.offer.isNotEmpty)
                          Text(
                              tr(
                                  ref,
                                  widget.boon
                                      ? 'tower_boon_choose'
                                      : 'tower_choose_one'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                      ]),
                ),
                // The first offer, before any card is taken: Vica says how to
                // take one (said once, tower_vica.dart).
                if (towerDiscoveryOn && offer.isNotEmpty && _hintOn)
                  Builder(builder: (_) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      final d = ref.read(towerDiscoveryProvider);
                      if (d.loaded) {
                        ref
                            .read(towerDiscoveryProvider.notifier)
                            .reach('cards');
                      }
                    });
                    return const SizedBox.shrink();
                  }),
                Align(
                    alignment: Alignment.centerLeft,
                    child: TowerVicaTarget(
                        id: 'gold',
                        child: TowerCoinChip(coins: widget.run.coins))),
                // A Warden beaten: what it paid, the width of the page (#1855).
                if (!widget.boon)
                  TowerWardenWord(run: widget.run, data: widget.data),
                // The clans' offer: its frame over the cards.
                if (clans) ...[
                  const SizedBox(height: 8),
                  Text(tr(ref, 'tower_offer_frame_title'),
                      key: const Key('tower_offer_frame'),
                      style: theme.textTheme.titleSmall),
                  Text(tr(ref, 'tower_offer_frame_body'),
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
                const SizedBox(height: 12),
                if (widget.event?.kind == TowerEventKind.test &&
                    !towerEventModalOn) ...[
                  TowerEventCard(widget.event!,
                      bagFull: widget.run.potions >= towerBagCapOf(widget.run)),
                  const SizedBox(height: 12),
                ],
                if (widget.event?.kind == TowerEventKind.shortcut &&
                    (widget.event?.accepted ?? false)) ...[
                  TowerShortcutWonLine(widget.event!),
                  const SizedBox(height: 12),
                ],
                if (offer.isNotEmpty && clans)
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TowerVicaTarget(
                            id: 'cards', child: _clanTable(context)),
                        _has ? _detail(context, _held) : _hint(context),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: NoWeather(
                                child: FilledButton(
                              key: const Key('tower_take'),
                              onPressed:
                                  _done || !_has ? null : () => _pick(_held),
                              child: Text(tr(
                                  ref,
                                  _has &&
                                          offer[_held].kind ==
                                              TowerRewardKind.clanOath
                                      ? 'tower_swear'
                                      : 'tower_take')),
                            )),
                          ),
                        ),
                        if (widget.controls != null) widget.controls!,
                      ])
                else if (offer.isNotEmpty)
                  LayoutBuilder(builder: (context, box) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(10) / 10;
                    final tarot = towerTarotFits(box.maxWidth, scale,
                        count: offer.length < 2 ? 3 : offer.length);
                    final cards = [
                      for (var i = 0; i < offer.length; i++)
                        _card(context, i, tarot, box.maxWidth),
                    ];
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (tarot)
                            TowerVicaTarget(
                                id: 'cards',
                                child:
                                    Stack(clipBehavior: Clip.none, children: [
                                  // The rarity halos under the whole row, so no
                                  // card's smoke falls on its neighbour.
                                  Positioned.fill(
                                      child: _haloRow(offer, box.maxWidth)),
                                  Row(
                                      mainAxisAlignment: offer.length < 2
                                          ? MainAxisAlignment.center
                                          : MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        for (var i = 0;
                                            i < cards.length;
                                            i++) ...[
                                          if (i > 0) const SizedBox(width: 8),
                                          cards[i],
                                        ],
                                      ]),
                                ]))
                          else
                            for (final c in cards)
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: c),
                          if (tarot)
                            _has ? _detail(context, _held) : _hint(context),
                          if (offer.isNotEmpty)
                            Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: NoWeather(
                                    child: FilledButton(
                                  key: const Key('tower_take'),
                                  onPressed: _done || !_has
                                      ? null
                                      : () => _pick(_held),
                                  child: Text(tr(
                                      ref,
                                      _has &&
                                              offer[_held].kind ==
                                                  TowerRewardKind.clanOath
                                          ? 'tower_swear'
                                          : 'tower_take')),
                                )),
                              ),
                            ),
                          TowerTableCoinRow(
                            run: widget.run,
                            held: _held,
                            onReroll: () {
                              if (mounted) setState(() => _held = -1);
                              tower.reroll(data: widget.data);
                            },
                            onBanish: (i) {
                              if (mounted) setState(() => _held = -1);
                              tower.banish(i);
                            },
                            onSkip: offer.isEmpty || _done
                                ? null
                                : () => _pick(null),
                          ),
                          if (widget.controls != null) widget.controls!,
                        ]);
                  }),
                const SizedBox(height: 8),
                if (!(offer.isEmpty && widget.byTheFire) && !widget.boon)
                  Center(
                    child:
                        (offer.isEmpty ? FilledButton.tonal : TextButton.new)(
                      key: const Key('tower_refuse'),
                      onPressed: _done ? null : () => _pick(null),
                      child: Text(tr(
                          ref,
                          offer.isEmpty
                              ? 'tower_continue'
                              : clans
                                  ? 'tower_not_now'
                                  : 'tower_refuse')),
                    ),
                  ),
              ],
            )));
  }
}

/// The flasks card's line, "2 potions, 1 antidote": each part counted with
/// its own singular ("1 potion") and plural, a part at zero left out.
/// [text] reads a string key in the reader's language.
String towerBundleLine(
    String Function(String key) text, int potions, int antidotes) {
  String part(String name, int n) =>
      text(n == 1 ? 'tower_bundle_${name}_one' : 'tower_bundle_$name')
          .replaceAll('{n}', '$n');
  final parts = [
    if (potions > 0) part('potions', potions),
    if (antidotes > 0) part('antidotes', antidotes),
  ];
  return switch (parts.length) {
    0 => '',
    1 => parts.single,
    _ => text('tower_bundle_text')
        .replaceAll('{potions}', parts[0])
        .replaceAll('{antidotes}', parts[1]),
  };
}

/// A gear card's picture: the item it gives, its own icon drawn at 2x on the
/// vignettes' cream (the user, 7 December 2026), where the generic plate was.
Widget _towerGearArt(String itemId, {bool onGround = false}) => ColoredBox(
      key: Key('tower_gear_art_$itemId'),
      // On Art's gear ground the piece stands on the ground itself.
      color: onGround ? Colors.transparent : const Color(0xFFE7E1CD),
      child: Center(
        child: ItemPixelIcon(itemId, null, size: towerPrintCardsOn ? 160 : 64),
      ),
    );

/// A skill card's numbers for [run]'s hero, as the fight resolves its face
/// (skillPowerAt, the hero's base damage): a new skill's "Damage 9", a
/// rank-up's "Damage 14 → 18", a merge's skill at its first rank; null for
/// any other card or a skill with no number.
String? towerCardPowerLine(
    WidgetRef ref, TowerRun run, TowerData data, TowerReward reward,
    {String? nudge}) {
  if (reward.kind == TowerRewardKind.clanOath) {
    return tr(ref, 'tower_oath_card_gain');
  }
  if (reward.kind != TowerRewardKind.skill &&
      reward.kind != TowerRewardKind.rankUp &&
      reward.kind != TowerRewardKind.fuse) {
    return null;
  }
  // A merge plays its Tower copy's numbers on a climb with the merges'
  // rules (tower_*, v2.10.454).
  final copyId = 'tower_${reward.id}';
  final id = reward.kind == TowerRewardKind.fuse &&
          run.mergeRules &&
          data.skills.containsKey(copyId)
      ? copyId
      : reward.id;
  final skill = (data.skills[id] as Map?)?.cast<String, dynamic>();
  if (skill == null) return null;
  final hero = towerHeroOf(run, data);
  // The hero once the card is taken: [nudge], the stat its "+1" chip
  // raises (towerNudgeOn), counted, so the card says the number the next
  // page and the fight say (QA on 524: "Damage 11" on the card, 12 after).
  final after = nudge == null ? hero : (hero.copy()..addAbilities({nudge: 1}));
  final tier = reward.kind == TowerRewardKind.rankUp
      ? hero.skillTiers[reward.id] ?? 0
      : 0;
  final now = skillPowerAt(skill, tier,
      baseDamage: reward.kind == TowerRewardKind.rankUp
          ? hero.baseDamage
          : after.baseDamage,
      wardRanks: run.wardRanks,
      rankFloor: run.rankFloor);
  if (now == null) return null;
  final next = reward.kind == TowerRewardKind.rankUp
      ? skillPowerAt(skill, (tier + 1).clamp(0, maxSkillTier),
          baseDamage: after.baseDamage,
          wardRanks: run.wardRanks,
          rankFloor: run.rankFloor)
      : null;
  final n = next == null || next.value == now.value
      ? '${now.value}'
      : '${now.value} \u2192 ${next.value}';
  // A blow that falls on the others too says how much (Rain of Arrows: 80%
  // of it on each other foe; a full share: on each foe).
  final extras = SkillExtras.fromRecord(skill);
  if (now.kind == SkillPowerKind.damage && extras.splashShare > 0) {
    final top = next ?? now;
    final splash = (top.value * extras.splashShare).round();
    return [
      extras.splashShare >= 0.999 && extras.splashTargets == 0
          ? tr(ref, 'tower_card_power_damage_all').replaceAll('{n}', n)
          : tr(ref, 'tower_card_power_damage_splash')
              .replaceAll('{n}', n)
              .replaceAll('{m}', '$splash'),
      ..._towerSkillExtraParts(ref, skill),
    ].join(' \u00b7 ');
  }
  return [
    tr(
            ref,
            'tower_card_power_${now.kind.name}'
            '${now.kind.name == 'mana' && run.professionId == 'mage' ? '_mage' : ''}')
        .replaceAll('{n}', n),
    // A healing ward's rank is its block's (Lantern Ward).
    if (next != null && now.kind != SkillPowerKind.block)
      ..._towerWardRankPart(ref, skill, tier, run.wardRanks),
    ..._towerSkillExtraParts(ref, skill),
  ].join(' \u00b7 ');
}

/// The block a rank of [skill] adds at [tier], "Block 2 \u2192 3"; none for a
/// skill whose rank adds no block.
List<String> _towerWardRankPart(
    WidgetRef ref, Map<String, dynamic> skill, int tier, bool wardRanks) {
  int at(int t) =>
      (applySkillTier(skill, t, wardRanks: wardRanks)['blockAmount'] as num?)
          ?.toInt() ??
      0;
  final a = at(tier), b = at((tier + 1).clamp(0, maxSkillTier));
  return [
    if (a != b)
      tr(ref, 'tower_card_power_block').replaceAll('{n}', '$a \u2192 $b')
  ];
}

/// What a skill adds to its number, from its own fields (Narrative's
/// card-effect-lines note): its element, the status it lays and for how long,
/// its strikes, armour it pierces.
List<String> _towerSkillExtraParts(WidgetRef ref, Map<String, dynamic> skill) {
  final lang = ref.watch(appLanguageProvider);
  final element = '${skill['element'] ?? 'None'}';
  final status = '${skill['inflictsStatus'] ?? ''}'.toLowerCase();
  final turns = (skill['statusDuration'] as num?)?.toInt() ?? 0;
  final strikes = (skill['strikes'] as num?)?.toInt() ?? 1;
  return [
    if (element != 'None' && element.isNotEmpty) elementLabel(element, lang),
    if (const {'weaken', 'stun', 'poison'}.contains(status) && turns > 0)
      tr(ref, turns == 1 ? 'tower_card_power_status_one' : 'face_tip_status')
          .replaceAll('{status}', tr(ref, 'face_kind_$status'))
          .replaceAll('{n}', '$turns'),
    if (strikes > 1)
      tr(ref, 'tower_card_power_strikes').replaceAll('{n}', '$strikes'),
    if (skill['pierces'] == true) tr(ref, 'tower_card_power_pierce'),
  ];
}

/// A gear card's short note: "Unique", its set's pieces ("Harbourwatch
/// 2/3"), or both; null for a plain piece.
String? _towerGearNote(
    WidgetRef ref, TowerRun run, TowerData data, String itemId) {
  final lines = towerGearEffectLines(ref, run, data, itemId);
  if (lines.isEmpty) return null;
  // The label part of each line (before the colon): "Unique", "Set 2/3".
  return lines
      .map((l) => l.split(RegExp(r'\u00a0?:|\.')).first.trim())
      .join(' · ');
}

/// A clan stat card's title and words, as it plays ([towerStatCardChoicesOf]):
/// "+1 DEX" and "Your Dexterity rises by 1.", or "+1 STR / DEX" and "Put +1
/// in one of these: …"; null for the free stat pick.
({String name, String text})? _towerStatCardWords(
    WidgetRef ref, TowerRun run, TowerData data, TowerReward reward) {
  final choices = towerStatCardChoicesOf(run, data, reward);
  if (choices.isEmpty) return null;
  return (
    name: '+1 ${choices.map((c) => tr(ref, abilityAbbrevKey(c))).join(' / ')}',
    text: choices.length == 1
        ? tr(ref, 'tower_stat_card_text')
            .replaceAll('{stat}', tr(ref, '${choices.single}_label'))
        : tr(ref, 'tower_stat_card_choice').replaceAll(
            '{stats}', choices.map((c) => tr(ref, '${c}_label')).join(', ')),
  );
}

/// The stats a stat card lets the player choose between: none for the free
/// choice (any stat), a clan's card its clan's (Core's towerClanStatChoices:
/// the card's own stat alone on a climb begun before v2.10.450).
List<String> towerStatCardChoicesOf(
        TowerRun run, TowerData data, TowerReward reward) =>
    reward.kind != TowerRewardKind.statPick || reward.clan.isEmpty
        ? const []
        : towerClanStatChoices(reward.clan, reward.id, run.professionId,
            towerHeroOf(run, data).preferredStat,
            pace: run.clanOathPace);

/// The health the large purse takes if it is taken now (Core's catch,
/// towerPurseCatchShare of max health, never below 1 health); 0 for any
/// other card.
int towerPurseCatchHealth(TowerRun run, TowerData data, TowerReward reward) {
  if (reward.kind != TowerRewardKind.purse || reward.id != towerPurseCatchId) {
    return 0;
  }
  final hero = towerHeroOf(run, data);
  final loss = (hero.maxHealth * towerPurseCatchShare).round();
  return math.max(0, math.min(loss, hero.currentHealth - 1));
}

/// A card's price in health, as its red line ("\u22128 health"); null when it
/// costs none.
String? towerCardCostLine(
    WidgetRef ref, TowerRun run, TowerData data, TowerReward reward) {
  final n = towerPurseCatchHealth(run, data, reward);
  return n <= 0
      ? null
      : tr(ref, 'tower_purse_catch_cost').replaceAll('{n}', '$n');
}

/// A purse's coins and a supplies card's flasks and antidotes as icons and
/// numbers (v2.10.414). A purse shows one coin each up to four, then a coin
/// and its count; a card with one kind of flask shows that kind alone.
List<({Widget icon, int count, bool always})>? towerCardContentsOf(
    TowerReward reward) {
  switch (reward.kind) {
    case TowerRewardKind.purse:
      final n = reward.amount;
      const coin = TowerCoinDisc(size: IconSize.s32);
      if (n > 4) return [(icon: coin, count: n, always: false)];
      return [
        for (var i = 0; i < n; i++) (icon: coin, count: 1, always: false)
      ];
    case TowerRewardKind.bundle:
      final b = towerBundleOf(reward.id);
      final both = b.potions > 0 && b.antidotes > 0;
      return [
        if (b.potions > 0)
          (
            icon: PixelIcon(ItemIcons.pathFor('potion_minor'),
                size: IconSize.s32),
            count: b.potions,
            always: both
          ),
        if (b.antidotes > 0)
          (
            icon: PixelIcon(ItemIcons.pathFor('antidote'), size: IconSize.s32),
            count: b.antidotes,
            always: both
          ),
      ];
    default:
      return null;
  }
}

/// The card a hand draws in front while none is lifted.
int towerHandFrontOf(List<TowerReward> offer) {
  final rare = [
    for (var i = 0; i < offer.length; i++)
      if (towerIsRareCard(offer[i])) i,
  ];
  if (rare.isEmpty) return offer.length ~/ 2;
  // The last one: a merge, dealt after a rule (#1779, the user's pick).
  return rare.last;
}

/// With two rare cards (a rule and a merge), the last one: the gap before it
/// widens so the card under it reads. -1 otherwise.
int towerHandRoomyOf(List<TowerReward> offer) {
  final rare = [
    for (var i = 0; i < offer.length; i++)
      if (towerIsRareCard(offer[i])) i,
  ];
  return rare.length >= 2 ? rare.last : -1;
}
