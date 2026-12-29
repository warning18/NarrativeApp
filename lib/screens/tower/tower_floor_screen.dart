// The Tower's floor (v1.848, docs/proposals/the-tower-designs.md: A's panels
// with B's vertical ladder): the floor the party stands on, what waits on it
// and the way to fight it; once it is won, its cards (take one, or none).
// A run is moved only through lib/data/tower/ and the controller; the fight
// itself is played by the launcher (tower_providers.dart).
import 'descent_words.dart';
import '../../widgets/fit_title.dart';

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../combat/enemy_affix.dart';
import '../../data/tower/descent_map.dart' show DescentNode, descentDepths;
import '../../data/tower/descent_stops.dart'
    show
        descentChooseStop,
        descentLeaveStore,
        descentStopOf,
        descentStopResultOf,
        descentStoreWaiting;
import '../../data/tower/tower_descent.dart'
    show descentNeedsRoute, descentNodeConditionOf, descentStep;
import 'descent_stop_lines.dart';
import 'tower_descent_stop.dart';
import '../../widgets/descent_map_view.dart'
    show DescentDepthView, DescentMapScreen, DescentMiniMap, DescentProgress;
import '../../data/tower/tower_levelup_loot.dart'
    show towerFloorCoinsOf, towerStatChoicesOf;
import '../../data/tower/tower_dice.dart';
import '../../data/tower/tower_floor_effects.dart'
    show TowerFloorEffectKind, towerFloorEffectsOf;
import '../../data/tower/tower_windup_preview.dart' show towerFoeWindUpOf;
import '../../data/tower/tower_doors.dart'
    show
        towerDoorChose,
        towerDoorKindOf,
        towerDoorOfferOf,
        towerDoorPending,
        towerDoorPendingFork,
        towerDoorSkipped,
        towerForkFloors;
import '../../data/tower/tower_events.dart';
import '../../data/tower/tower_hero.dart';
import '../../data/tower/tower_floors.dart' show TowerFloor;
import '../../data/tower/tower_run.dart';
import '../../data/tower/tower_gear_choice.dart'
    show towerGearChoiceOn, towerGearSlotEmpty;
import '../../data/tower/tower_skill_face.dart' show towerDieAssignmentsOf;
import 'tower_bastion_view.dart';
import '../../data/tower/tower_tables.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_locale.dart' show appLanguageProvider;
import '../../l10n/app_strings.dart';
import '../../providers/clans_provider.dart';
import '../../providers/game_db_providers.dart';
import '../../providers/tower_level_up_session.dart';
import '../level_up_screen.dart';
import '../../widgets/race_profession_cards.dart' show ClanDisc;
import 'ink/ink_bands.dart';
import 'ink/ink_kit.dart';
import 'ink/ink_palette.dart';
import '../../widgets/fight_sprites.dart';
import '../../data/tower/tower_discovery.dart' as core;
import 'tower_bonfire.dart';
import 'tower_foe_banner.dart';
import 'tower_map_scrap.dart' show showTowerMapScrap, towerHasMapScrap;
import 'tower_market_screen.dart';
import 'tower_merchant_hint.dart';
import 'tower_merchant_keeper.dart';
import 'tower_discovery.dart';
import 'tower_tabs_clear.dart';
import 'tower_end_screen.dart';
import 'tower_face_disc.dart';
import 'tower_backdrop.dart';
import 'tower_event_card.dart';
import 'tower_no_ink.dart';
import 'tower_sheet_over_snow.dart';
import 'tower_check_roll.dart';
import 'tower_gear_replace.dart';
import 'tower_place_skill.dart';
import 'tower_coin_view.dart';
import 'tower_stall_gear.dart';
import 'tower_store_menu.dart';
import '../../data/sim_combat.dart' show SimCharacter;
import '../../data/tower/tower_coin_sink.dart' show towerSmithDiceOf;
import '../../data/tower/tower_market.dart' show towerMarketOf;
import '../../data/tower/tower_one_choice.dart'
    show
        TowerLandingStep,
        towerLandingStepOf,
        towerSetbackOnBanner,
        towerStoreGoodsOf;
import '../../widgets/ability_radar.dart' show abilityAbbrevKey;
import 'tower_heat_view.dart';
import 'tower_look.dart';
import 'ink/ink_weather.dart' show InkSeasonBehind;
import 'tower_vica.dart';
import 'tower_weather_tag.dart';
import 'tower_ladder.dart';
import '../../data/tower/tower_rules4.dart' show towerHexedOf, towerPedlarPrice;
import '../../theme/icon_sizes.dart';
import 'tower_oath_moment.dart';
import 'tower_rules4_views.dart';
import 'tower_offer_view.dart';
import 'tower_providers.dart';
import 'tower_bookmarks.dart';
import 'tower_hero_portrait.dart';
import 'tower_fire_bare.dart';
import 'tower_sky_hole.dart';
import 'tower_content_foot.dart';
import 'tower_inventory.dart';
import 'tower_door_step.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'tower_arrival.dart';
import '../../widgets/tap_notice.dart' show noticesWaitForTap;
import 'tower_popins.dart';
import 'tower_dice_read.dart';
import 'tower_motion.dart';
import 'tower_health_band.dart';
import 'tower_floor_header.dart';
import 'tower_fuse_moment.dart';
import 'tower_sky.dart' show towerSkyOfRun;
import 'tower_die_pick.dart' show TowerRuleTag;
import '../fight_screen.dart' show precacheFightFigures;
import '../../data/climate.dart' show WeatherKind;
import 'tower_spoils_view.dart';
import '../../theme/frame_style.dart' show EnvParts;
import '../../widgets/ink_panel.dart';
import '../../widgets/pixel_glyph.dart';
import '../../widgets/ink_confirm.dart';
import '../../widgets/tower_lights.dart';
import '../../widgets/ink_loading.dart';
import '../../feedback/feedback_ui.dart' show FeedbackSlot, feedbackSlotWidth;
import '../../combat/battlefield_condition.dart' show BattlefieldCondition;
import '../../data/tower/tower_condition.dart' show towerConditionOf;
import '../../data/tower/tower_sky_news.dart' show towerSkiesAhead;
import 'tower_sky_view.dart';
import 'tower_pinned_actions.dart';
import '../../data/tower/tower_enemy_name.dart';
import '../../widgets/ink_popup.dart' show inkPopupInside, inkPopupPanel;

const _checkModalKey = Key('tower_check_modal');

/// The title bar: the Tower, or the Green Descent on a descent.
String _towerTitleOf(WidgetRef ref, TowerRun run) =>
    tr(ref, run.isDescent ? 'descent_title' : 'tower_name');

/// "Floor 7 of 30", or a descent's "Depth 7 of 24".
String _floorTitleOf(WidgetRef ref, TowerRun run) => run.isDescent
    ? tr(
        ref,
        'descent_depth_short',
      ).replaceAll('{n}', '${run.floor}').replaceAll('{max}', '$descentDepths')
    : tr(ref, 'tower_floor_of').replaceAll('{n}', '${run.floor}');

/// How far down the bookmarks' tags hang over the floor's body: once the
/// page scrolls, its top fades out across the whole width over this height,
/// so no line passes between the tags (#1881).
const double _towerTabsHang = 84;

/// The Tower's floor, in the Tower's night theme (its body below).
class TowerFloorScreen extends StatefulWidget {
  const TowerFloorScreen({super.key});

  @override
  State<TowerFloorScreen> createState() => _TowerFloorFrameState();
}

class _TowerFloorFrameState extends State<TowerFloorScreen> {
  /// The body keeps its state when the night theme around it changes shape
  /// (a new band's season or weather): a Descent stop's result stayed lost
  /// when its choice took the run into the next band (2.10.451).
  final GlobalKey _body = GlobalKey();

  @override
  Widget build(BuildContext context) =>
      TowerNight(sky: true, child: _TowerFloorBody(key: _body));
}

class _TowerFloorBody extends ConsumerStatefulWidget {
  const _TowerFloorBody({super.key});

  @override
  ConsumerState<_TowerFloorBody> createState() => _TowerFloorScreenState();
}

class _TowerFloorScreenState extends ConsumerState<_TowerFloorBody> {
  /// The hero's panel open on [b] (the hero's double tap or long press, or
  /// the portrait's tap); Vica's line on it is spent.
  void _openPanel(TowerBookmark b) {
    towerInventoryHintSpent();
    towerVicaTouched(ref, b.name);
    setState(() => _bookmark = b);
  }

  bool _busy = false;
  bool _resumed = false;

  /// The rail, to skip its step on a tap.
  final _ladder = GlobalKey<TowerLadderState>();

  /// The floor whose spoils sheet was taken: its boon or oath comes next.
  int _spoilsTaken = 0;

  /// The card picked on a table, waiting for Confirm (its index in the offer):
  /// the choice only counts then, and Change goes back to the cards.
  int? _pending;

  /// A Green Descent's stop just played: the result's key, shown with
  /// "Continue" before the run goes on (tower_descent_stop.dart).
  ({
    String stem,
    int depth,
    int options,
    String result,
    String? outcome
  })? _stopShown;

  /// Whether the held card of the run (TowerRun.held) was looked for as
  /// the screen opened.
  bool _heldRestored = false;

  /// The open bookmark's view (stats, gear, dice), or null.
  TowerBookmark? _bookmark;

  /// Whether the floor's page has scrolled from its top (#1881).
  bool _scrolled = false;

  /// The page [_scrolled] was measured on: a new page opens at its top
  /// without a scroll event, so the fade is put away when the page changes
  /// (QA's L3: the heading stayed dark on the pages after a lifted card).
  String? _scrollPage;

  /// [page] with its top fading across the width once it has scrolled, so
  /// no line passes between the bookmarks' tags (#1881, the fade look).
  Widget _tabsScrollGuard(Widget page) => TowerTabsFade(
        key: const Key('tower_tabs_fade'),
        on: _scrolled,
        hang: _towerTabsHang,
        child: page,
      );

  /// The labels' hero before this climb's screen opened
  /// (app_strings.dart's labelCallingOverride), given back as it closes.
  String? _labelCallingBefore;

  @override
  void dispose() {
    labelCallingOverride = _labelCallingBefore;
    _merchantHint?.cancel();
    super.dispose();
  }

  /// The Level Up screen, the main game's own, under the run's hero: a pick
  /// is owed after a floor that gained a level (the engine holds the points,
  /// Core's v1.857). What is picked goes back to the run.
  Future<void> _levelUp(TowerRun run, TowerData data) async {
    _resumed = true;
    final session = TowerLevelUpSession(run, data);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TowerNight(
          child: session.wrap(
            const LevelUpScreen(doneLabelKey: 'tower_continue', tower: true),
          ),
        ),
      ),
    );
    if (!mounted) return;
    await ref.read(towerProvider.notifier).setRun(session.run);
  }

  /// An ended run: its marks banked, its end screen in this one's place.
  Future<void> _finish(TowerRun over) async {
    final before = ref.read(towerProvider).value?.progress;
    final heatBefore = before?.heatWon ?? -1;
    final firstWin = before?.firstWinBonusOf(over) ?? 0;
    final progress = await ref.read(towerProvider.notifier).end(over);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TowerEndScreen(
          run: over,
          progress: progress,
          heatBefore: heatBefore,
          firstWinBonus: firstWin,
        ),
      ),
    );
  }

  /// The check being played (Face it was tapped, the result saved): its d20
  /// pop-in is over the floor until it goes on by itself (tower_check_roll.dart),
  /// and whether the fight follows it.
  TowerEventResult? _checkRolling;
  bool _checkAmbush = false;

  /// Face it: the check is rolled and saved (towerResolveCheck), then its d20
  /// plays in a pop-in and goes on with no tap, back to the floor or, when
  /// the fight is the landing's next step, through the ambush alert into it.
  Future<void> _faceCheck(TowerData data) async {
    if (_checkRolling != null) return;
    await ref.read(towerProvider.notifier).resolveCheck(data: data);
    if (!mounted) return;
    final run = ref.read(towerProvider).value?.run;
    if (run == null || run.isOver) return;
    final result = towerEventOf(run, data)?.result;
    if (result == null || result.kind != TowerEventKind.test) return;
    if (result.roll == null) return;
    // The pop-in plays the die: the floor's line sets it down at once.
    ref.read(towerProvider.notifier).markEventShown();
    setState(() {
      _checkRolling = result;
      _checkAmbush = towerCheckAmbushOf(run, data);
    });
  }

  Future<void> _checkDone(TowerData data) async {
    final ambush = _checkAmbush;
    final run = ref.read(towerProvider).value?.run;
    if (!ambush || run == null || run.isOver) {
      setState(() => _checkRolling = null);
      return;
    }
    // The arrival pop-in is not for a floor entered by an ambush.
    _arrivalSeen = '${run.seed}:${run.floor}';
    // The pop-in stays over the floor until the fight covers it: clearing it
    // first showed the floor's old screen for a moment before the fight (the
    // user, 10 December: "it showed the old screen then switched to ambush").
    await _fight(run, data);
    if (mounted) setState(() => _checkRolling = null);
  }

  /// The floor whose pedlar pop-in was put up this visit (once a landing).
  int? _pedlarFloor;

  /// The floor-arrival pop-in (v2.10.149), once a floor of a climb: the last
  /// one shown (`seed:floor`, kept on the device so a resume of the same
  /// landing does not show it again) and the one up now. Null until the
  /// saved one is read.
  static const _arrivalPrefsKey = 'tower_arrival_seen';
  String? _arrivalSeen;
  bool _arrivalLoaded = false;
  String? _arrivalUp;

  /// The arrival pop-in was opened by a tap on the sky box: it tells the
  /// weather alone (#1863).
  bool _arrivalSky = false;

  /// The ambush's banner up now (`seed:floor`), in place of the arrival
  /// pop-in on an ambush floor (A of the user's pick of 6 December); and the
  /// sudden event whose card (B) has been tapped (it opens the choice).
  String? _ambushUp;
  String? _eventIntroSeen;

  @override
  void initState() {
    super.initState();
    // A new visit: Vica may speak again on the floor she stands on.
    towerVicaNewVisit();
    _loadArrival();
    // The climb's hero words the calling's labels (the Drawer's ink) on
    // its screens: the build menu, the tips, the sheets opened from here.
    _labelCallingBefore = labelCallingOverride;
    labelCallingOverride = ref.read(towerProvider).value?.run?.professionId;
  }

  Future<void> _loadArrival() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _arrivalSeen = prefs.getString(_arrivalPrefsKey);
    } catch (_) {}
    if (mounted) setState(() => _arrivalLoaded = true);
  }

  /// Puts the pop-in up the first time [run]'s landing is reached.
  void _maybeArrival(TowerRun run, TowerData data) {
    if (!_arrivalLoaded || _arrivalUp != null) return;
    if (towerLandingStepOf(run, data) == null) return;
    if (_checkRolling != null) return;
    final key = '${run.seed}:${run.floor}';
    if (_arrivalSeen == key) return;
    _arrivalSeen = key;
    // An ambush floor opens with the banner, then the fight (Tower only).
    if (_ambushFloor(run, data)) {
      _ambushUp = key;
    } else if (noticesWaitForTap &&
        towerArrivalEffectsOf(run, towerFloorEffectsOf(run, data)).isEmpty &&
        !towerDiceUnreadable(run, data)) {
      // Nothing to say (551): no notice at all, so no tap or back press is
      // spent on one, and Vica's tip comes at once.
    } else {
      _arrivalUp = key;
    }
    SharedPreferences.getInstance()
        .then((p) => p.setString(_arrivalPrefsKey, key))
        .catchError((_) => false);
  }

  /// Purse's pedlar, the landing's step after the store and the event: one
  /// line in a pop-in of its own ("Buy a potion for N coins?"), Yes buys,
  /// Go on (or a tap outside) declines; asked once a landing.
  void _maybePedlar(TowerRun run, TowerData data) {
    if (_pedlarFloor == run.floor) return;
    // Not over a check's die, an arrival's pop-in or an ambush's banner: the
    // rebuild when they close asks it in its turn (#1842).
    if (_checkRolling != null || _ambushUp != null || _arrivalUp != null) {
      return;
    }
    if (towerLandingStepOf(run, data) != TowerLandingStep.pedlar) return;
    _pedlarFloor = run.floor;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final yes = await showInkChoice<bool>(
        context,
        dialogKey: const Key('tower_pedlar_dialog'),
        title: tr(ref, 'tower_pedlar_title'),
        body: tr(
          ref,
          'tower_pedlar_ask',
        ).replaceAll('{n}', '$towerPedlarPrice'),
        back: tr(ref, 'tower_pedlar_no'),
        backKey: const Key('tower_pedlar_no'),
        choices: [
          InkChoice(
            value: true,
            key: const Key('tower_buy_potion'),
            label: tr(ref, 'tower_pedlar_yes'),
          ),
        ],
      );
      if (!mounted) return;
      final tower = ref.read(towerProvider.notifier);
      await (yes ?? false ? tower.buyPotion() : tower.declinePedlar());
    });
  }

  /// "Fight with {die}": the die picked and saved (one tap), then the fight.
  Future<void> _fightWith(String dieId, TowerData data) async {
    if (_busy) return;
    final next =
        await ref.read(towerProvider.notifier).fight(dieId, data: data);
    if (next == null || !mounted) return;
    await _fight(next, data);
  }

  /// Whether the bonfire is on the floor now, and whether the hero is leaving
  /// it for the fight.
  bool _bonfireShown = false;

  /// Whether the page is the bare fire (fire B), for the flag's words.
  bool _fireBareNow = false;

  /// The floor whose fight's pictures are decoded already ('seed:floor').
  String? _figuresCached;
  bool _bonfireLeaving = false;

  /// The next foe's banner by the bonfire (tower_foe_banner.dart): a tap
  /// selects, the next one fights; a long-press reads it, Perception allowing.
  Widget _foeBanner(
    TowerRun run,
    TowerData data, {
    double edgeRoom = double.infinity,
  }) {
    final enemies =
        ref.watch(localizedDbProvider(enemiesSchema)).value ?? const {};
    // A cleared floor with nothing to choose rests by the fire too: its flag
    // names the floor above and goes on to it (no Continue button since
    // v2.10.391, the user's note of 19 December).
    final resting = run.status == TowerStatus.choosing;
    var ahead = resting ? towerPick(run, data, null) : run;
    // Still on a floor won (a test to roll first, a shortcut's table to take):
    // the flag names the floor after it.
    if (resting && ahead.status == TowerStatus.choosing) {
      ahead = ahead.copyWith(
        status: TowerStatus.climbing,
        floor: ahead.floor + 1,
        checkPending: false,
      );
    }
    final floor = towerFloorOf(ahead, data);
    final windUps = towerFoeWindUpOf(ahead, data);
    final guardian = floor.kind == TowerFloorKind.warden ||
        floor.kind == TowerFloorKind.boss;
    final storm = ahead.weather && towerSkyOfRun(ahead, ahead.floor).storm;
    final first = towerAmbushFloor(ahead) ||
        towerConditionOf(ahead, floor) == BattlefieldCondition.ambush;
    // The floor's setback, told before its fight, rolled after the win
    // (Core's towerSetbackOnBanner).
    final setback = resting ? null : towerSetbackOnBanner(ahead, data);
    final setbackLine = setback == null
        ? null
        : tr(ref, 'tower_banner_setback')
            .replaceAll(
              '{stat}',
              tr(ref, abilityAbbrevKey(setback.ability ?? 'dexterity')),
            )
            .replaceAll('{p}', '${((setback.chance ?? 0) * 100).round()}');
    final setbackDetail = setback == null
        ? null
        : tr(ref, 'tower_banner_setback_detail')
            .replaceAll(
              '{stat}',
              tr(ref, abilityAbbrevKey(setback.ability ?? 'dexterity')),
            )
            .replaceAll('{f}', '${setback.fallTo ?? ahead.floor}')
            .replaceAll('{g}', '${setback.gain ?? 0}');
    // The first setback told on a flag: Vica says what it is, once.
    if (setback != null && towerDiscoveryOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(towerDiscoveryProvider.notifier).reach('setback');
      });
    }
    // The floor's fight on the cloth's foot (2.10.522).
    final marks = [
      if (floor.elite || floor.elitePack)
        TowerBannerMark('elite', Icons.star, tr(ref, 'tower_floor_elite')),
      if (first)
        TowerBannerMark(
          'first',
          Icons.flash_on,
          tr(ref, 'condition_ambush_tag'),
        ),
      // Two foes, two words (2.10.541): a boss is Boss, a warden Gardien.
      if (guardian)
        TowerBannerMark(
          'guardian',
          Icons.shield,
          tr(
            ref,
            floor.kind == TowerFloorKind.boss
                ? 'tower_banner_boss'
                : 'tower_banner_warden',
          ),
        ),
      if (storm)
        TowerBannerMark(
          'storm',
          Icons.thunderstorm,
          tr(ref, 'anomaly_thunderstorm'),
        ),
    ];
    // The fight's pictures decoded while the player rests by the fire: the
    // hero and the foes are drawn on its first frame (2.10.523).
    final figuresKey = '${ahead.seed}:${ahead.floor}';
    if (_figuresCached != figuresKey) {
      _figuresCached = figuresKey;
      precacheFightFigures(
        raceId: ahead.raceId,
        callingId: ahead.professionId,
        enemyIds: floor.enemyIds,
      ).ignore();
    }
    // Vica's first line points at the flag; tapping it is the answer. Under
    // a setback's sheet, before its roll, the flag is away: the floor it
    // names would give the result away (QA, 523).
    return Visibility(
      visible: !run.checkPending,
      maintainState: true,
      maintainSize: true,
      maintainAnimation: true,
      child: TowerVicaTarget(
        id: 'flag',
        child: Listener(
          onPointerDown: (_) =>
              ref.read(towerDiscoveryProvider.notifier).told('flag'),
          child: TowerFoeBanner(
            // A new one on each visit: the plate never shows on arrival.
            key: ValueKey(
              'foe_banner_${run.floor}_${run.status.name}_$_fireVisit',
            ),
            // A boon bought by the fire waits for its pick: no fight yet.
            // Nor while a choice of the floor (its sheet over the fire)
            // waits: the fight comes after it.
            enabled: !_busy &&
                run.stallOffer.isEmpty &&
                !run.checkPending &&
                (resting ||
                    towerLandingStepOf(run, data) != TowerLandingStep.event),
            climb: resting,
            edgeRoom: edgeRoom,
            // A cleared floor's flag says the next fight's too (QA's star
            // guard): it leads on to it.
            marks: marks,
            roomFree: _fireBareNow,
            guardian: floor.kind == TowerFloorKind.warden,
            elite: floor.elite || floor.elitePack,
            // What the fire no longer says over the scene: the traits, the
            // ground's condition, a Hex.
            traits: [
              for (final a in floor.affixes) tr(ref, affixLabelKey(a)),
              if (towerConditionOf(ahead, floor) case final c?
                  when c != BattlefieldCondition.ambush)
                towerConditionTag(ref, c),
              if (towerHexedOf(ahead)) tr(ref, 'tower_hex_tag'),
            ].join(' · '),
            after: setbackLine,
            afterDetail: setbackDetail,
            readable: !towerDiceUnreadable(ahead, data),
            // A merchant's landing: the store is left as Back to the stair did,
            // then the fight (v2.10.406).
            onEnter: () => resting
                ? _climbOn(run, data)
                : _merchantNow(run, towerEventOf(run, data))
                    ? _leaveMerchant(run, data)
                    : _fight(run, data),
            foes: [
              for (var i = 0; i < floor.enemyIds.length; i++)
                TowerFoeInfo(
                  floor.enemyIds[i],
                  towerEnemyName(enemies[floor.enemyIds[i]], floor.enemyIds[i]),
                  words:
                      '${(enemies[floor.enemyIds[i]] as Map?)?['description'] ?? ''}',
                  windUp: i < windUps.length && windUps[i] != null
                      ? tr(
                          ref,
                          'tower_windup_plate',
                        ).replaceAll('{n}', '${windUps[i]}')
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The merchant's panel up on a merchant's landing (`seed:floor`), and the
  /// landings whose merchant has been tapped once (no more hint there).
  String? _storeUp;
  final Set<String> _merchantMet = {};

  /// When each merchant's landing was first drawn (`seed:floor`), and the
  /// timer that shows its plate once a walking keeper has arrived.
  final Map<String, DateTime> _merchantFrom = {};
  Timer? _merchantHint;

  /// Whether the merchant of landing [key] stands at his place: at once when
  /// he is seated from the start (or animations are off), else once his walk
  /// in is over (towerGuestArrivalMs); until then the floor redraws when it is.
  bool _merchantHere(String key, Size stage, bool walksIn) {
    if (!walksIn || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      return true;
    }
    final from = _merchantFrom.putIfAbsent(key, DateTime.now);
    final left = towerGuestArrivalMs(stage) -
        DateTime.now().difference(from).inMilliseconds;
    if (left <= 0) return true;
    _merchantHint?.cancel();
    _merchantHint = Timer(Duration(milliseconds: left + 20), () {
      if (mounted) setState(() {});
    });
    return false;
  }

  /// Each return to the fire (a fight fought or turned back): the banner
  /// starts again with its plate away.
  int _fireVisit = 0;

  /// The flag of a merchant's landing: his store left, then what the landing
  /// still holds (Purse's pedlar, #1842), else the fight.
  Future<void> _leaveMerchant(TowerRun run, TowerData data) async {
    final left = towerLeaveStore(run);
    if (towerLandingStepOf(left, data) == TowerLandingStep.fight) {
      return _fight(left, data);
    }
    if (_busy) return;
    await ref.read(towerProvider.notifier).setRun(left);
  }

  /// The flag of a cleared floor's rest: the floor is left as Continue did
  /// (nothing taken), then the fight above, when it is the next step.
  Future<void> _climbOn(TowerRun run, TowerData data) async {
    if (_busy) return;
    // Straight to a fight above: no arrival pop-in in between (the fight's
    // own header names the floor). Any other landing plays as after Continue.
    final ahead = towerPick(run, data, null);
    if (!ahead.isOver &&
        ahead.status != TowerStatus.choosing &&
        towerLandingStepOf(ahead, data) == TowerLandingStep.fight &&
        !_ambushFloor(ahead, data)) {
      _arrivalSeen = '${ahead.seed}:${ahead.floor}';
    }
    await _pick(run, data, null);
    if (!mounted) return;
    final next = ref.read(towerProvider).value?.run;
    if (next == null ||
        next.isOver ||
        next.status == TowerStatus.choosing ||
        towerLandingStepOf(next, data) != TowerLandingStep.fight ||
        _ambushFloor(next, data) ||
        _arrivalUp != null) {
      return;
    }
    await _fight(next, data);
  }

  Future<void> _fight(TowerRun run, TowerData data) async {
    if (_busy) return;
    // The run as the floor stands, without the pre-battle mark (the
    // launcher sets it again): what the fight's result is worked out from.
    run = run.copyWith(fightOpen: false);
    // By the bonfire the hero stands and walks off to the right first.
    if (_bonfireShown &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      setState(() {
        _busy = true;
        _bonfireLeaving = true;
      });
      await Future<void>.delayed(
        const Duration(milliseconds: towerBonfireLeaveMs),
      );
      if (!mounted) return;
    }
    setState(() => _busy = true);
    try {
      final result = await ref.read(towerFightLauncherProvider)(
        context,
        run,
        data,
      );
      if (!mounted) return;
      // Not fought (Back before the first roll): the floor stays as it was.
      if (result == null) return;
      final next = towerAfterFight(
        run,
        data,
        won: result.won,
        healthLeft: result.healthLeft,
        potionsLeft: result.potionsLeft,
        antidotesLeft: result.antidotesLeft,
        rounds: result.rounds,
        recap: result.recap,
      );
      // The fight's damage and the floor's recovery, for the move's change.
      ref.read(towerProvider.notifier).noteFight(
            before: run.health,
            left: result.healthLeft,
            after: next.health,
          );
      if (next.isOver) {
        await _finish(next);
      } else {
        _resumed = true; // this visit opens the Level Up itself
        // A guardian beaten: the view pulls back to the tower for a second
        // and its window catches (a tap skips it). The view covers the
        // page at once and the win is saved under it, not after it: the
        // app closed during that second keeps the floor won.
        Future<void>? moment;
        if (result.won &&
            towerLightsGuardian(run.floor, descent: run.isDescent)) {
          final best = ref.read(towerProvider).value?.progress;
          moment = showTowerLightsMoment(
            context,
            won: next.floorsCleared,
            best: (run.isDescent ? best?.bestDepth : best?.bestFloor) ?? 0,
            descent: run.isDescent,
            label: tr(
              ref,
              run.isDescent ? 'descent_depth_short' : 'tower_floor_of',
            )
                .replaceAll('{n}', '${run.floor}')
                .replaceAll('{max}', '$descentDepths'),
          );
        }
        await ref.read(towerProvider.notifier).setRun(next);
        await moment;
        if (!mounted) return;
        // A floor that gained a level: its pick, before the cards.
        if (towerPendingPicks(next) > 0 && mounted) {
          await _levelUp(next, data);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _bonfireLeaving = false;
          _fireVisit++;
        });
      }
    }
  }

  /// Card [i] of [run]'s table held (taken, its Confirm or gear question
  /// up), or none: saved with the run (TowerRun.held), so leaving and
  /// coming back shows the same question.
  void _hold(TowerRun run, int? i) {
    setState(() => _pending = i);
    final card = i == null || i >= run.offer.length ? null : run.offer[i];
    if (card == run.held) return;
    ref.read(towerProvider.notifier).setRun(
          card == null
              ? run.copyWith(clearHeld: true)
              : run.copyWith(held: card),
        );
  }

  /// Card [i] taken: held for its Confirm or its question, but a piece of gear
  /// for an empty slot is put on at once (#1944).
  void _take(TowerRun run, TowerData data, int i) {
    if (towerGearChoiceOn &&
        run.table == TowerTableKind.loot &&
        run.offer[i].kind == TowerRewardKind.gear &&
        towerGearSlotEmpty(run, data, run.offer[i].id)) {
      _pending = i;
      _pickGear(run, data, true);
      return;
    }
    // A Level Up's card is taken with Take, no second confirmation (the
    // user, 26 Dec); a card that asks a choice (a stat to raise) still asks
    // it.
    if (run.table == TowerTableKind.levelUp &&
        run.offer[i].kind != TowerRewardKind.statPick) {
      towerShowStandingToast(context, ref, run, data, run.offer[i]);
      _pick(run, data, i);
      return;
    }
    _hold(run, i);
  }

  /// The card [run] holds (TowerRun.held) where it stands on the table, or
  /// null: a table changed since finds it no more.
  int? _heldOn(TowerRun run) {
    final held = run.held;
    if (held == null || run.status != TowerStatus.choosing) return null;
    final i = run.offer.indexOf(held);
    return i < 0 ? null : i;
  }

  Future<void> _pick(
    TowerRun run,
    TowerData data,
    int? index, {
    String? stat,
  }) async {
    // The card is played: nothing is held any more.
    run = run.copyWith(clearHeld: true);
    final gamble = index != null &&
        index < run.offer.length &&
        run.offer[index].kind == TowerRewardKind.gamble;
    final fused = index != null &&
            index < run.offer.length &&
            run.offer[index].kind == TowerRewardKind.fuse
        ? run.offer[index].id
        : null;
    final next = towerPick(run, data, index, stat: stat);
    await ref.read(towerProvider.notifier).setRun(next);
    // The merge, shown once it is done (two cards come together).
    if (fused != null && mounted) {
      await towerShowFuseMoment(context, ref, next, data, fused);
    }
    // A gamble card turns over: what it was.
    final revealed = next.lastGamble;
    if (gamble && revealed != null && mounted) {
      await towerShowGambleReveal(context, ref, revealed);
    }
    // A rival's skip lands two floors up and the skipped floor's level-ups
    // wait there: their pick opens on the landing floor.
    if (!next.isOver &&
        next.status == TowerStatus.climbing &&
        towerPendingPicks(next) > 0 &&
        mounted) {
      _resumed = true;
      await _levelUp(next, data);
    }
  }

  /// A gear card taken on the replace question: the card is picked (the piece
  /// waits on the run), then worn or dropped as asked.
  Future<void> _pickGear(TowerRun run, TowerData data, bool equip) async {
    // A second tap on Replace or Keep while the first is applied: nothing.
    final i = _pending;
    if (i == null) return;
    setState(() => _pending = null);
    towerShowStandingToast(context, ref, run, data, run.offer[i]);
    await _pick(run, data, i);
    if (!mounted) return;
    final now = ref.read(towerProvider).value?.run;
    if (now?.pendingGear == null) return;
    final tower = ref.read(towerProvider.notifier);
    await (equip ? tower.equipGear(data: data) : tower.discardGear(data: data));
  }

  /// The parley's choice: talk (a pass lands on the next floor, its level's
  /// pick waits there like a rival's) or fight.
  Future<void> _parley(TowerRun run, TowerData data, bool talk) async {
    final next = towerChooseParley(run, data, talk);
    await ref.read(towerProvider.notifier).setRun(next);
    if (!next.isOver &&
        next.status == TowerStatus.climbing &&
        towerPendingPicks(next) > 0 &&
        mounted) {
      _resumed = true;
      await _levelUp(next, data);
    }
  }

  /// The merchant's Buy; the stall stays open for the next one.
  Future<void> _buy(TowerRun run, TowerData data, String id) async {
    final next = await towerBuyAsking(context, ref, run, data, id);
    // The Stranger's scrap of map reads at once (v2.10.273).
    if (id == 'map' && mounted && towerHasMapScrap(next)) {
      await showTowerMapScrap(context, next, data);
    }
  }

  /// The merchant's Leave: the store closes and the fight is next.
  Future<void> _leaveStore(TowerRun run) =>
      ref.read(towerProvider.notifier).setRun(towerLeaveStore(run));

  /// The bargain's choice; its hero change shows in the health at once.
  Future<void> _bargain(TowerRun run, TowerData data, bool accept) => ref
      .read(towerProvider.notifier)
      .setRun(towerChooseBargain(run, data, accept));

  Future<void> _leave(TowerRun run) async {
    final yes = await showInkConfirm(
      context,
      body: tr(ref, towerKeyFor('tower_leave_confirm', descent: run.isDescent)),
      cancel: tr(ref, 'cancel'),
      confirm: tr(ref, towerKeyFor('tower_leave', descent: run.isDescent)),
      confirmKey: const Key('tower_leave_yes'),
    );
    if (!yes || !mounted) return;
    // The climb as it stands now, not as it stood when the question opened.
    final now = ref.read(towerProvider).value?.run ?? run;
    await _finish(towerAbandon(now));
  }

  /// The rail's fork marks of a door climb (rules 12): a mark for each fork
  /// from floor 1, open while its door step is up, closed to the door taken
  /// afterwards.
  /// A descent waiting for its next node: the depth's view of the map, one
  /// card for each way down (Maps' DescentDepthView). A way taken is saved as
  /// the run's path and the node's fight follows, as a floor's does.
  Widget _descentRoute(TowerRun run) {
    final progress = DescentProgress.ofRun(
      run,
      data: ref.read(towerDataProvider).value,
    );
    return Scaffold(
      appBar: AppBar(
        title: FitTitle(tr(ref, 'descent_title')),
        actions: const [FeedbackSlot()],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        descent: true,
        child: SafeArea(
          child: DescentDepthView(
            key: const Key('tower_descent_route'),
            progress: progress,
            warningOf: (node) => _descentWarningOf(run, node),
            onGo: (node) => _descentGo(run, node),
            onOpenMap: () => _openDescentMap(context, run),
          ),
        ),
      ),
    );
  }

  /// A stop of the descent (a rest, a trader, a treasure, an event): the
  /// choice is Core's (descentChooseStop); the screen says what it gave.
  Widget _descentStop(TowerRun run, TowerData data) {
    final shown = _stopShown;
    final view = descentStopOf(run);
    final stem = shown?.stem ?? descentStopStem(view!);
    final healthFull = run.health >= towerHeroOf(run, data).maxHealth;
    Future<void> choose(int option) async {
      final language = ref.read(appLanguageProvider);
      final next = descentChooseStop(run, data, option);
      if (identical(next, run)) return;
      await ref.read(towerProvider.notifier).setRun(next);
      final done = descentStopResultOf(next, run.floor);
      final key = descentStopResultKey(
        language,
        stem,
        option,
        passed: done?.passed,
      );
      // What changed, in plain words (#1761): the fig's hex is the mark
      // the choice added.
      final hexed = (next.gambles[run.floor]?.length ?? 0) >
          (run.gambles[run.floor]?.length ?? 0);
      final outcome = descentOutcomeLine(
        language,
        stem,
        option,
        passed: done?.passed,
        hexed: hexed,
        stat: towerHeroOf(run, data).preferredStat,
        healthFull: healthFull,
      );
      if (key != null && mounted) {
        setState(
          () => _stopShown = (
            stem: stem,
            depth: run.floor,
            options: view!.options,
            result: key,
            outcome: outcome,
          ),
        );
      }
    }

    final language = ref.watch(appLanguageProvider);
    final options = shown?.options ?? view!.options;

    return Scaffold(
      appBar: AppBar(
        title: FitTitle(tr(ref, 'descent_title')),
        actions: const [FeedbackSlot()],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        descent: true,
        // A rest or a trader's stop is the bonfire scene too (v2.10.452): the
        // hero sits by the fire, the trader across it.
        stage: towerBonfireOn && (stem == 'rest' || stem == 'shop')
            ? TowerBonfireStage(
                key: ValueKey('descent_$stem${run.seed}_${run.floor}'),
                band: towerGroundKeyOf(run.floor),
                raceId: run.raceId,
                professionId: run.professionId,
                dog: true,
                guest: stem == 'shop'
                    ? towerKeeperRest(towerMerchantKeeperOf(run)).sheet
                    : null,
                // A rare merchant stands (his sheet is a standing one, as
                // the Tower's page reads it; v2.10.540).
                guestStands: stem == 'shop' &&
                    towerKeeperRest(towerMerchantKeeperOf(run)).stands,
              )
            : null,
        child: SafeArea(
          child: DescentStopScreen(
            health: () {
              final max = towerHeroOf(run, data).maxHealth;
              return max <= 0 ? 0.0 : (run.health / max).clamp(0.0, 1.0);
            }(),
            healthText: '${run.health} / ${towerHeroOf(run, data).maxHealth}',
            stem: stem,
            depth: shown?.depth ?? run.floor,
            options: options,
            resultKey: shown?.result,
            effects: [
              for (var i = 0; i < options; i++)
                descentEffectLine(language, stem, i, healthFull: healthFull),
            ],
            outcome: shown?.outcome,
            onChoose: choose,
            onContinue: () => setState(() => _stopShown = null),
          ),
        ),
      ),
    );
  }

  /// The cards a rare merchant's ware dealt at a descent stop's store
  /// (TowerRun.stallOffer): the Tower's stall table, a card to take (it is
  /// paid for: no way out but a card, #1741); the store comes back after.
  Widget _descentStallOffer(TowerRun run, TowerData data) => Scaffold(
        appBar: AppBar(
          title: FitTitle(tr(ref, 'descent_title')),
          actions: const [FeedbackSlot()],
        ),
        body: SafeArea(
          child: TowerOfferView(
            key: const Key('tower_stall_boon_table'),
            run:
                run.copyWith(offer: run.stallOffer, table: TowerTableKind.loot),
            data: data,
            boon: true,
            onPick: (i) => i == null
                ? null
                : ref.read(towerProvider.notifier).takeStallBoon(i),
          ),
        ),
      );

  /// The store a descent stop left waiting (descentStoreWaiting): the same
  /// stall or bargain as the Tower's, on the stop's bonfire scene.
  Widget _descentStore(TowerRun run, TowerData data) {
    final view = towerEventOf(run, data);
    final merchant = view?.kind == TowerEventKind.merchant;
    final hero = towerHeroOf(run, data);
    return Scaffold(
      appBar: AppBar(
        title: FitTitle(tr(ref, 'descent_title')),
        actions: const [FeedbackSlot()],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        descent: true,
        stage: towerBonfireOn
            ? TowerBonfireStage(
                key: ValueKey('descent_store${run.seed}_${run.floor}'),
                band: towerGroundKeyOf(run.floor),
                raceId: run.raceId,
                professionId: run.professionId,
                dog: true,
                guest: merchant
                    ? towerKeeperRest(towerMerchantKeeperOf(run)).sheet
                    : null,
                // A rare merchant stands, as on the Tower's page (v2.10.540).
                guestStands: merchant &&
                    towerKeeperRest(towerMerchantKeeperOf(run)).stands,
              )
            : null,
        // The scene stays behind the open store, dimmed so the cards read.
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(
                key: Key('tower_descent_store_dim'),
                color: Color(0xB8000000),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TowerBonfireInfo(
                      health: hero.maxHealth <= 0
                          ? 0.0
                          : (run.health / hero.maxHealth).clamp(0.0, 1.0),
                      healthText: '${run.health} / ${hero.maxHealth}',
                      healthKey: const Key('tower_descent_health'),
                      foes: const [],
                    ),
                    const SizedBox(height: 12),
                    if (view != null)
                      TowerEventCard(
                        view,
                        onBuy: (id) => _buy(run, data, id),
                        onLeaveStore: () => ref
                            .read(towerProvider.notifier)
                            .setRun(descentLeaveStore(run)),
                        // The bargain is answered once: the store closes with
                        // it and the way down is next.
                        onBargain: (take) async {
                          await _bargain(run, data, take);
                          final now = ref.read(towerProvider).value?.run;
                          if (now != null) {
                            await ref
                                .read(towerProvider.notifier)
                                .setRun(descentLeaveStore(now));
                          }
                        },
                        atFire: true,
                        // The bonfire's own store menu (v2.10.540), the
                        // trader's and a rare merchant's alike: each ware's
                        // words, picture and choice (its cards: the stall
                        // table, _descentStallOffer). None for the pool's
                        // bargain.
                        storeMenu: towerStoreMenuOf(
                          ref,
                          run,
                          data,
                          hero,
                          (id) => _buy(run, data, id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The way picked on the map: saved as the run's path; the node's fight
  /// follows as a floor's does.
  /// A way's fight condition told before it (Core's descentNodeConditionOf,
  /// v2.10.541): the Ambush and the Dark as the floor page's red tags say
  /// them, the others on the floor page only.
  Widget? _descentWarningOf(TowerRun run, DescentNode node) {
    final data = ref.read(towerDataProvider).value;
    if (data == null) return null;
    // Shut with the story's conditions, decided as the descent began
    // (TowerRun.descentConditionsShut): as the fight plays it.
    final c = descentNodeConditionOf(run, node, data);
    final key = Key('descent_condition_${node.id}');
    return switch (c) {
      BattlefieldCondition.ambush => TowerRuleTag(
          towerConditionTag(ref, c!),
          key: key,
        ),
      BattlefieldCondition.dark => InkTag(
          towerConditionTag(ref, c!),
          key: key,
          red: true,
        ),
      _ => null,
    };
  }

  void _descentGo(TowerRun run, DescentNode node) =>
      ref.read(towerProvider.notifier).setRun(
            descentStep(run, node.id, data: ref.read(towerDataProvider).value),
          );

  /// The whole map, read-only while the party stands on its node (no way to
  /// pick), with "Go down" while it waits for one.
  void _openDescentMap(BuildContext context, TowerRun run) {
    final progress = DescentProgress.ofRun(
      run,
      data: ref.read(towerDataProvider).value,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TowerNight(
          child: DescentMapScreen(
            progress: progress,
            warningOf: (node) => _descentWarningOf(run, node),
            // No way down while a stop's store waits (Leave first).
            onGo: descentNeedsRoute(run) && !descentStoreWaiting(run)
                ? (node) => _descentGo(run, node)
                : null,
          ),
        ),
      ),
    );
  }

  List<TowerForkMark> _forkMarks(TowerRun run) {
    if (!run.doorsOn) return const [];
    final pending = towerDoorPendingFork(run);
    return [
      for (var k = 0; k < towerForkFloors.length; k++)
        TowerForkMark(
          after: towerForkFloors[k],
          open: pending == k
              ? [for (final id in towerDoorOfferOf(run)) towerDoorKindOf(id)]
              : null,
          taken: k < run.doors.length && run.doors[k] != towerDoorSkipped
              ? towerDoorKindOf(run.doors[k])
              : null,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final run = ref.watch(towerProvider).value?.run;
    final data = ref.watch(towerDataProvider).value;
    if (run != null && data == null && !run.isOver) {
      // The saved climb is known (the start screen showed it): its frame, its
      // rail on the floor it stands on, and nothing to wait on but the data.
      return _FloorSkeleton(run: run);
    }
    if (run == null || data == null || run.isOver) {
      return Scaffold(
        appBar: AppBar(
          title: FitTitle(tr(ref, 'tower_name')),
          actions: const [FeedbackSlot()],
        ),
        body: const InkLoading(),
      );
    }
    // A card held when the screen was left: its question again (once, as
    // the screen opens; a Change since is the player's).
    if (!_heldRestored) {
      _heldRestored = true;
      _pending ??= _heldOn(run);
      // Left on the pre-battle screen: it opens again.
      if (run.fightOpen && run.status == TowerStatus.climbing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _fight(run, data);
        });
      }
    }
    // A descent's stop: its scene and choices, then what the choice gave.
    if (_stopShown != null) return _descentStop(run, data);
    // The stop's store, open at the stop itself (v2.10.452): the trader by
    // the fire, or the pool's bargain; Leave goes on to the way down.
    if (descentStoreWaiting(run)) {
      // A rare merchant's ware that deals a choice (the fuse, a rank, fresh
      // skills, a clan's die; v2.10.540): its cards, the Tower's own table.
      return run.stallOffer.isNotEmpty
          ? _descentStallOffer(run, data)
          : _descentStore(run, data);
    }
    if (descentStopOf(run) != null) return _descentStop(run, data);
    // A descent between two nodes: the map's way down comes first.
    if (descentNeedsRoute(run)) return _descentRoute(run);
    // A new skill waits for its face (the trial, tower_skill_face.dart): the
    // step comes before anything else on the landing.
    if (towerLandingStepOf(run, data) == TowerLandingStep.placeSkill) {
      // No title bar (less is more, round 2): the fire's top strip with no
      // weather (back, the floor, the notes).
      final topPad = MediaQuery.paddingOf(context).top;
      return Scaffold(
        // A descent's jungle stays behind the step (#1842: a Tower room,
        // a warden's at depths 5 to 20).
        body: TowerBackdrop(
          floor: run.floor,
          descent: run.isDescent,
          child: Stack(
            children: [
              Positioned.fill(
                child: SafeArea(
                  // The standing note waits until the step closes.
                  child: Padding(
                    padding: const EdgeInsets.only(top: 52),
                    child: TowerToastHold(
                      child: TowerPlaceSkill(
                        run: run,
                        data: data,
                        onPlace: (face) => ref
                            .read(towerProvider.notifier)
                            .placeSkill(face, data: data),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPad,
                left: 0,
                right: 0,
                child: TowerFireTop(
                  run: run,
                  onBack: () => _leave(run),
                  onSky: null,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final choosing = run.status == TowerStatus.choosing;
    // A card table (the loot and the Level Up hands): no rail (2.10.519).
    final handPage = choosing &&
        towerHandPageOf(run) &&
        !towerDoorPending(run) &&
        !run.checkPending &&
        run.pendingGear == null &&
        _pending == null &&
        _bookmark == null;
    _maybePedlar(run, data);
    _maybeArrival(run, data);
    // The floor's event (off for a run that plays without them).
    final event = towerEventOf(run, data);
    // An ordinary floor with nothing else on it: the hero sits by a bonfire on
    // the plate (the foes' preview stays on any other floor).
    final bonfire = _bonfireNow(run, data, event);
    // A Market (a fixed shop, a Market door): its own room of three stalls
    // (v2.10.276, tower_market_screen.dart).
    final market = towerMarketScreenOn ? towerMarketOf(run, data) : null;
    if (market != null) {
      return TowerToastHold(
        child: TowerMarketScreen(
          run: run,
          data: data,
          market: market,
          onLeave: () => _leaveStore(run),
        ),
      );
    }
    // A merchant's floor with its store open: the keeper sits by the bonfire
    // with his stall, on the floor's own picture (v2.10.271).
    final merchant = _merchantNow(run, event);
    _bonfireShown = bonfire || merchant;
    // The fire page, emptied (fire B, 2.10.521): no title bar and no rail;
    // a floating back arrow, the floor's number and the weather at the top,
    // the tabs behind a bag by the hero (tower_fire_bare.dart).
    // The Descent's stops keep their page (Core, 26 Dec).
    final fireBare = bonfire &&
        !run.isDescent &&
        !merchant &&
        run.stallOffer.isEmpty &&
        !towerDoorPending(run);
    _fireBareNow = fireBare;
    // Less is more, round 2: the doors take the fire's bare page
    // too (top strip, bag, no title bar, rail or tabs).
    final doorsBare = towerDoorPending(run) && !run.isDescent;
    final bare = fireBare || doorsBare;
    final top = MediaQuery.paddingOf(context).top;
    final storeKey = '${run.seed}:${run.floor}';
    // How the merchant looks by the fire (seated, or standing with his banner).
    final rest = merchant ? towerKeeperRest(towerMerchantKeeperOf(run)) : null;
    // How the last event moved the run, for the rail: an arrow down a fall,
    // up a skip, ending on this floor.
    final last = event?.result;
    // A shortcut offered or taken: the arrow up to where it lands.
    final stair = event?.kind == TowerEventKind.shortcut &&
            (event?.accepted ?? true) &&
            event?.landsOn != null
        ? (run.floor, event!.landsOn!)
        : null;
    // The table too: a loot of three then a Level Up of three are two
    // pages (#1937).
    final page = '${run.seed}:${run.floor}:${run.status.name}:'
        '${run.offer.length}:${run.atPouchStep}:${run.pendingGear != null}:'
        '${run.checkPending}:${run.stallOffer.length}:${run.table?.name}';
    if (page != _scrollPage) {
      _scrollPage = page;
      _scrolled = false;
    }
    // Where the hero's head stands on the rail: on the floor won, it is
    // already on the next notch (or the stair's landing), so the step is
    // taken as the cards open, never after a defeat (the run is over then).
    final headFloor = !choosing
        ? run.floor
        : (event?.kind == TowerEventKind.shortcut &&
                (event?.accepted ?? false) &&
                event?.landsOn != null)
            ? event!.landsOn!
            : min(run.floor + 1, towerTop);
    final jump = stair ??
        (last != null &&
                last.to == run.floor &&
                (last.to < last.from || last.to > last.from + 1)
            ? (last.from, last.to)
            : null);
    // Back on a floor won with a pick still owed: the Level Up first.
    if (!_resumed && choosing && towerPendingPicks(run) > 0) {
      _resumed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _levelUp(run, data);
      });
    }
    // Back closes what is laid over the floor first (the open tab, then the
    // arrival pop-in), and leaves the floor on the press after (v2.10.344,
    // QA's #1618: it used to go straight out from under them).
    final arrivalShown = _arrivalUp == '${run.seed}:${run.floor}';
    return PopScope(
      canPop: _bookmark == null && !arrivalShown,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() {
          if (_bookmark != null) {
            _bookmark = null;
          } else {
            _arrivalUp = null;
          }
        });
      },
      child: Scaffold(
        appBar: bare
            ? null
            : AppBar(
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_towerTitleOf(ref, run)),
                ),
                actions: [
                  IconButton(
                    key: const Key('tower_leave'),
                    tooltip: tr(
                      ref,
                      towerKeyFor('tower_leave', descent: run.isDescent),
                    ),
                    icon: const PixelGlyph(
                      PixelGlyphs.towerLeave,
                      size: IconSize.s24,
                    ),
                    // Not while a check's die rolls or an ambush's banner is up:
                    // a fight can open by itself over the question (#1834).
                    onPressed: _busy ||
                            _checkRolling != null ||
                            _ambushUp == '${run.seed}:${run.floor}'
                        ? null
                        : () => _leave(run),
                  ),
                  const FeedbackSlot(),
                ],
              ),
        body: Stack(
          children: [
            TowerBackdrop(
              floor: run.floor,
              descent: run.isDescent,
              stage: bonfire || merchant
                  ? TowerBonfireStage(
                      key: ValueKey(
                        '${merchant ? 'merchant' : 'bonfire'}_${run.seed}_${run.floor}',
                      ),
                      leaving: _bonfireLeaving,
                      band: towerGroundKeyOf(run.floor),
                      raceId: run.raceId,
                      professionId: run.professionId,
                      // The merchant across the fire, the hero in his seat
                      // (v2.10.406).
                      guest: rest?.sheet,
                      guestWalk: rest?.walk,
                      guestWalkCell: rest?.walkCell ?? 48,
                      guestStands: rest?.stands ?? false,
                      guestWalksIn: merchant &&
                          towerKeeperWalksIn(towerMerchantKeeperOf(run)),
                    )
                  : null,
              // The picture of the event on offer (the parley's guardian), until it
              // is chosen; the floor's own otherwise.
              asset: event != null && event.accepted == null && !merchant
                  ? towerEventPlate(event.background)
                  : null,
              child: SafeArea(
                child: Listener(
                  // A tap anywhere puts the head on its notch at once.
                  onPointerDown: (_) => _ladder.currentState?.skip(),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        // While a bookmark is open the floor's pieces are not built, so
                        // the snow field's drifts (it draws over everything) leave with
                        // them instead of lying over the panel.
                        child: _bookmark != null
                            ? const SizedBox.shrink()
                            : Row(
                                // Tight height: the floor's scroll view fills it and starts at
                                // the top (a Row would centre a short one).
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // The rail keeps its place and its width on every screen of the
                                  // floor but the card tables and the fire: there the hand (or
                                  // the scene) takes the whole width and the floor's number sits
                                  // with the health or at the top (2.10.519, fire B).
                                  if (handPage || bare)
                                    const SizedBox(width: 8)
                                  else
                                    SizedBox(
                                      width: towerLadderWidth + 12,
                                      child: ClipRect(
                                        child: OverflowBox(
                                          alignment: Alignment.centerLeft,
                                          minWidth: 0,
                                          maxWidth: towerLadderWidth + 12,
                                          child: run.isDescent
                                              ? Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                    8,
                                                    4,
                                                    4,
                                                    8,
                                                  ),
                                                  child: DescentMiniMap(
                                                    progress:
                                                        DescentProgress.ofRun(
                                                      run,
                                                      data: data,
                                                    ),
                                                    width: towerLadderWidth,
                                                    onOpen: () =>
                                                        _openDescentMap(
                                                      context,
                                                      run,
                                                    ),
                                                  ),
                                                )
                                              : Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                    8,
                                                    4,
                                                    4,
                                                    8,
                                                  ),
                                                  child: TowerLadder(
                                                    key: _ladder,
                                                    floor: headFloor,
                                                    jump: jump,
                                                    forks: _forkMarks(run),
                                                    skipped: run.skippedFloors,
                                                    skies: towerSkySigns(run),
                                                    storm: towerStormSignFloor(
                                                      run,
                                                    ),
                                                    best: ref
                                                            .watch(
                                                              towerProvider,
                                                            )
                                                            .value
                                                            ?.progress
                                                            .bestFloor ??
                                                        0,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    // Its content never lies on the fire
                                    // scene (tower_content_foot.dart).
                                    child: TowerStepRoom(
                                      scene: (bonfire || merchant) &&
                                          run.stallOffer.isEmpty &&
                                          _bookmark == null,
                                      child: NotificationListener<
                                          ScrollUpdateNotification>(
                                        onNotification: (n) {
                                          if (n.metrics.axis == Axis.vertical) {
                                            final now = n.metrics.pixels > 4;
                                            if (now != _scrolled) {
                                              setState(() => _scrolled = now);
                                            }
                                          }
                                          return false;
                                        },
                                        child: Column(
                                          children: [
                                            // The hero's health, read-only, over the doors,
                                            // the pouches, the cards and the confirm (F2).
                                            if ((towerDoorPending(run) &&
                                                    !doorsBare) ||
                                                (choosing &&
                                                    !run.checkPending &&
                                                    !(fireBare &&
                                                        run.offer.isEmpty)))
                                              TowerHealthBand(
                                                run: run,
                                                data: data,
                                                floor:
                                                    handPage && !run.isDescent
                                                        ? run.floor
                                                        : null,
                                              ),
                                            Expanded(
                                              // A setback's check waiting (the event modal): the
                                              // floor under a dimmed sheet, one button to roll it.
                                              // The oath is a Yes/No moment, never a card.
                                              child: _tabsScrollGuard(
                                                TowerStepFade(
                                                  // The intro's header stays under the fade.
                                                  animate:
                                                      !towerDoorPending(run) &&
                                                          !choosing,
                                                  underlay:
                                                      !towerDoorPending(run) &&
                                                              !choosing
                                                          ? TowerSkeletonHeader(
                                                              run: run,
                                                            )
                                                          : null,
                                                  child: TowerStepSwitcher(
                                                    // The doors open into the step they led to.
                                                    stepKey: towerDoorPending(
                                                            run)
                                                        ? 'doors_${run.floor}'
                                                        : 'step',
                                                    child: towerDoorPending(run)
                                                        // The fork's three doors come first, before
                                                        // the floor's fight (rules 12).
                                                        ? TowerDoorStep(
                                                            bare: doorsBare,
                                                            run: run,
                                                            data: data,
                                                            onTake: (i) => ref
                                                                .read(
                                                                  towerProvider
                                                                      .notifier,
                                                                )
                                                                .takeDoor(
                                                                  i,
                                                                  data: data,
                                                                ),
                                                          )
                                                        : choosing &&
                                                                run
                                                                    .checkPending &&
                                                                event?.kind ==
                                                                    TowerEventKind
                                                                        .test
                                                            ? _FloorIntro(
                                                                key:
                                                                    _checkModalKey,
                                                                run: run,
                                                                data: data,
                                                                event: event,
                                                                busy: _busy,
                                                                eventIntroSeen:
                                                                    _eventIntroSeen,
                                                                onEventIntro: (
                                                                  key,
                                                                ) =>
                                                                    setState(
                                                                  () =>
                                                                      _eventIntroSeen =
                                                                          key,
                                                                ),
                                                                onFight: () =>
                                                                    _fight(
                                                                  run,
                                                                  data,
                                                                ),
                                                                onFace: () =>
                                                                    _faceCheck(
                                                                  data,
                                                                ),
                                                              )
                                                            : choosing &&
                                                                    run.pendingGear !=
                                                                        null
                                                                // The loot's gear waits on the run (a saved
                                                                // climb, a gamble's gilded piece): the replace
                                                                // question, no way back.
                                                                ? TowerGearReplace(
                                                                    key:
                                                                        ValueKey(
                                                                      'tower_gear_${run.floor}${run.pendingGear!.twin ? '_twin' : ''}',
                                                                    ),
                                                                    run: run,
                                                                    data: data,
                                                                    itemId: run
                                                                        .pendingGear!
                                                                        .itemId,
                                                                    onReplace:
                                                                        () => ref
                                                                            .read(
                                                                              towerProvider.notifier,
                                                                            )
                                                                            .equipGear(
                                                                              data: data,
                                                                            ),
                                                                    onKeep: () => ref
                                                                        .read(
                                                                          towerProvider
                                                                              .notifier,
                                                                        )
                                                                        .discardGear(
                                                                          data:
                                                                              data,
                                                                        ),
                                                                  )
                                                                : choosing &&
                                                                        run.table ==
                                                                            TowerTableKind
                                                                                .oath
                                                                    ? TowerOathMoment(
                                                                        key:
                                                                            ValueKey(
                                                                          'tower_oath_${run.floor}',
                                                                        ),
                                                                        run:
                                                                            run,
                                                                        data:
                                                                            data,
                                                                        onPick:
                                                                            (i) {
                                                                          if (i !=
                                                                              null) {
                                                                            towerShowStandingToast(
                                                                              context,
                                                                              ref,
                                                                              run,
                                                                              data,
                                                                              run.offer[i],
                                                                            );
                                                                          }
                                                                          _pick(
                                                                            run,
                                                                            data,
                                                                            i,
                                                                          );
                                                                        },
                                                                      )
                                                                    : choosing &&
                                                                            _pending !=
                                                                                null &&
                                                                            _pending! <
                                                                                run.offer.length &&
                                                                            run.offer[_pending!].kind == TowerRewardKind.statPick
                                                                        ? TowerStatChoice(
                                                                            run:
                                                                                run,
                                                                            data:
                                                                                data,
                                                                            stats:
                                                                                towerStatChoicesOf(
                                                                              run,
                                                                              data,
                                                                              _pending!,
                                                                            ),
                                                                            onChange: () =>
                                                                                _hold(
                                                                              run,
                                                                              null,
                                                                            ),
                                                                            onConfirm:
                                                                                (stat) {
                                                                              final i = _pending!;
                                                                              setState(
                                                                                () => _pending = null,
                                                                              );
                                                                              _pick(
                                                                                run,
                                                                                data,
                                                                                i,
                                                                                stat: stat,
                                                                              );
                                                                            },
                                                                          )
                                                                        : choosing && _pending != null && _pending! < run.offer.length && towerGearChoiceOn && run.table == TowerTableKind.loot && run.offer[_pending!].kind == TowerRewardKind.gear
                                                                            // A gear card: its one step is the
                                                                            // replace question (Change goes back).
                                                                            ? TowerGearReplace(
                                                                                key: ValueKey(
                                                                                  'tower_gear_pick_${run.floor}',
                                                                                ),
                                                                                run: run,
                                                                                data: data,
                                                                                itemId: run.offer[_pending!].id,
                                                                                onChange: () => _hold(
                                                                                  run,
                                                                                  null,
                                                                                ),
                                                                                onReplace: () => _pickGear(
                                                                                  run,
                                                                                  data,
                                                                                  true,
                                                                                ),
                                                                                onKeep: () => _pickGear(
                                                                                  run,
                                                                                  data,
                                                                                  false,
                                                                                ),
                                                                              )
                                                                            : choosing && _pending != null && _pending! < run.offer.length
                                                                                ? TowerPickConfirm(
                                                                                    run: run,
                                                                                    data: data,
                                                                                    reward: run.offer[_pending!],
                                                                                    loot: run.rules >= 2 && run.table == TowerTableKind.loot,
                                                                                    styled: run.rules >= 2 && (run.table == TowerTableKind.loot || run.table == TowerTableKind.levelUp),
                                                                                    coinsGained: towerFloorCoinsOf(
                                                                                      run,
                                                                                      data,
                                                                                    ),
                                                                                    onChange: () => _hold(
                                                                                      run,
                                                                                      null,
                                                                                    ),
                                                                                    onConfirm: () {
                                                                                      // A second tap while the first is applied: nothing.
                                                                                      final i = _pending;
                                                                                      if (i == null) {
                                                                                        return;
                                                                                      }
                                                                                      setState(
                                                                                        () => _pending = null,
                                                                                      );
                                                                                      towerShowStandingToast(
                                                                                        context,
                                                                                        ref,
                                                                                        run,
                                                                                        data,
                                                                                        run.offer[i],
                                                                                      );
                                                                                      _pick(
                                                                                        run,
                                                                                        data,
                                                                                        i,
                                                                                      );
                                                                                    },
                                                                                  )
                                                                                : choosing && run.rules < 2 && _spoilsTaken != run.floor
                                                                                    ? TowerSpoilsView(
                                                                                        run: run,
                                                                                        coinsGained: towerFloorCoinsOf(
                                                                                          run,
                                                                                          data,
                                                                                        ),
                                                                                        onTake: () => run.offer.isEmpty && event?.kind != TowerEventKind.test
                                                                                            ? _pick(
                                                                                                run,
                                                                                                data,
                                                                                                null,
                                                                                              )
                                                                                            : setState(
                                                                                                () => _spoilsTaken = run.floor,
                                                                                              ),
                                                                                      )
                                                                                    : choosing && fireBare && run.offer.isEmpty && !run.checkPending
                                                                                        // A cleared floor's fire with nothing to take: the top strip
                                                                                        // and the flag say it all (no title, coins or health again,
                                                                                        // QA's fire guard).
                                                                                        ? (event?.kind == TowerEventKind.shortcut && (event?.accepted ?? false)
                                                                                            // A stair taken still says where it led.
                                                                                            ? Padding(
                                                                                                padding: const EdgeInsets.fromLTRB(
                                                                                                  8,
                                                                                                  64,
                                                                                                  16,
                                                                                                  0,
                                                                                                ),
                                                                                                child: Align(
                                                                                                  alignment: Alignment.topLeft,
                                                                                                  child: TowerShortcutWonLine(
                                                                                                    event!,
                                                                                                  ),
                                                                                                ),
                                                                                              )
                                                                                            : const SizedBox.shrink())
                                                                                        : choosing
                                                                                            ? TowerOfferView(
                                                                                                // Rules 2 deals tables one after another on a
                                                                                                // floor (loot, Level Ups): each its own view.
                                                                                                key: run.rules >= 2
                                                                                                    ? ValueKey(
                                                                                                        'tower_table_${run.floor}_'
                                                                                                        '${run.table?.name}_'
                                                                                                        '${run.levelUps[run.floor]?.length ?? 0}_'
                                                                                                        '${run.rerolls[run.floor] ?? 0}',
                                                                                                      )
                                                                                                    : null,
                                                                                                run: run,
                                                                                                data: data,
                                                                                                event: event,
                                                                                                byTheFire: bonfire,
                                                                                                // A card picked waits for Confirm; leaving the
                                                                                                // table (Not now) is final at once.
                                                                                                onPick: (i) => i == null
                                                                                                    ? _pick(
                                                                                                        run,
                                                                                                        data,
                                                                                                        null,
                                                                                                      )
                                                                                                    : _take(
                                                                                                        run,
                                                                                                        data,
                                                                                                        i,
                                                                                                      ),
                                                                                              )
                                                                                            : run.stallOffer.isNotEmpty
                                                                                                ? TowerOfferView(
                                                                                                    key: const Key(
                                                                                                      'tower_stall_boon_table',
                                                                                                    ),
                                                                                                    run: run.copyWith(
                                                                                                      offer: run.stallOffer,
                                                                                                      table: TowerTableKind.loot,
                                                                                                    ),
                                                                                                    data: data,
                                                                                                    // A boon is paid for: no way out but a card (#1741).
                                                                                                    boon: true,
                                                                                                    onPick: (i) => i == null
                                                                                                        ? null
                                                                                                        : ref
                                                                                                            .read(
                                                                                                              towerProvider.notifier,
                                                                                                            )
                                                                                                            .takeStallBoon(
                                                                                                              i,
                                                                                                            ),
                                                                                                  )
                                                                                                : _FloorIntro(
                                                                                                    run: run,
                                                                                                    data: data,
                                                                                                    event: event,
                                                                                                    busy: _busy,
                                                                                                    eventIntroSeen: _eventIntroSeen,
                                                                                                    onEventIntro: (
                                                                                                      key,
                                                                                                    ) =>
                                                                                                        setState(
                                                                                                      () => _eventIntroSeen = key,
                                                                                                    ),
                                                                                                    onFight: () => _fight(
                                                                                                      run,
                                                                                                      data,
                                                                                                    ),
                                                                                                    onFightWith: (id) => _fightWith(
                                                                                                      id,
                                                                                                      data,
                                                                                                    ),
                                                                                                    onSkyOpen: () => setState(() {
                                                                                                      _arrivalUp = '${run.seed}:${run.floor}';
                                                                                                      _arrivalSky = true;
                                                                                                    }),
                                                                                                    onParley: (talk) => _parley(
                                                                                                      run,
                                                                                                      data,
                                                                                                      talk,
                                                                                                    ),
                                                                                                    onBuy: (id) => _buy(
                                                                                                      run,
                                                                                                      data,
                                                                                                      id,
                                                                                                    ),
                                                                                                    // By the fire, Back to the stair only closes the
                                                                                                    // panel: the flag leaves the store for the fight.
                                                                                                    onLeaveStore: merchant
                                                                                                        ? () => setState(
                                                                                                              () => _storeUp = null,
                                                                                                            )
                                                                                                        : () => _leaveStore(
                                                                                                              run,
                                                                                                            ),
                                                                                                    storeShown: !merchant || _storeUp == storeKey,
                                                                                                    waits: !_arrivalLoaded || arrivalShown || _ambushUp == '${run.seed}:${run.floor}',
                                                                                                    onBargain: (take) => _bargain(
                                                                                                      run,
                                                                                                      data,
                                                                                                      take,
                                                                                                    ),
                                                                                                    onShortcut: (take) => ref
                                                                                                        .read(
                                                                                                          towerProvider.notifier,
                                                                                                        )
                                                                                                        .setRun(
                                                                                                          towerChooseShortcut(
                                                                                                            run,
                                                                                                            data,
                                                                                                            take,
                                                                                                          ),
                                                                                                        ),
                                                                                                  ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // The next foe's banner by the bonfire: above the floor's scroll so a tap
            // reaches it.
            // Not while a boon bought by the fire waits for its pick (#1818:
            // the flag took the boon's first card).
            if ((bonfire || merchant) && run.stallOffer.isEmpty)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final at = towerBannerPos(
                      Size(box.maxWidth, box.maxHeight),
                      towerGroundKeyOf(run.floor),
                    );
                    return Stack(
                      children: [
                        Positioned(
                          left: at.dx,
                          top: at.dy,
                          child: _foeBanner(
                            run,
                            data,
                            edgeRoom:
                                box.maxWidth - at.dx - towerFoeBannerWidth,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            // The merchant across the fire (v2.10.406): a tap opens his panel;
            // until it has been opened once a plate says so.
            if (merchant &&
                _bookmark == null &&
                _storeUp != storeKey &&
                run.stallOffer.isEmpty)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final seat = towerGuestSeatRect(
                      Size(box.maxWidth, box.maxHeight),
                      towerGroundKeyOf(run.floor),
                      stands: rest?.stands ?? false,
                    );
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fromRect(
                          rect: seat,
                          child: GestureDetector(
                            key: const Key('tower_merchant_figure'),
                            behavior: HitTestBehavior.opaque,
                            // Straight to his panel: the event's card is the
                            // figure itself here.
                            onTap: () => setState(() {
                              _storeUp = storeKey;
                              _merchantMet.add(storeKey);
                              _eventIntroSeen = '$storeKey:merchant';
                            }),
                          ),
                        ),
                        if (!_merchantMet.contains(storeKey) &&
                            _merchantHere(
                              storeKey,
                              Size(box.maxWidth, box.maxHeight),
                              towerKeeperWalksIn(towerMerchantKeeperOf(run)),
                            ))
                          Positioned(
                            left: seat.center.dx - 95,
                            width: 190,
                            bottom: box.maxHeight - seat.top + 6,
                            child: IgnorePointer(
                              child: Center(
                                child: TowerMerchantHint(
                                  text: tr(ref, 'tower_merchant_tap'),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            // The floor-arrival pop-in: over the floor, before any sheet.
            if (_arrivalUp == '${run.seed}:${run.floor}')
              Positioned.fill(
                child: TowerToastHold(
                  child: TowerArrival(
                    key: ValueKey('tower_arrival_$_arrivalUp'),
                    floor: run.floor,
                    effects: _arrivalSky
                        ? towerSkyRowsOf(run, data)
                        : towerArrivalEffectsOf(
                            run,
                            towerFloorEffectsOf(run, data),
                          ),
                    // The foes' unread dice are not the weather's: no line
                    // about them under the sky alone (the user's fix of 505).
                    dicePerceptionHint: !_arrivalSky &&
                        !towerArrivalSkyOnly(
                          towerArrivalEffectsOf(
                            run,
                            towerFloorEffectsOf(run, data),
                          ),
                        ) &&
                        towerDiceUnreadable(run, data),
                    onClose: () => setState(() {
                      _arrivalUp = null;
                      _arrivalSky = false;
                    }),
                  ),
                ),
              ),
            // The ambush's banner: over the floor; when it closes the fight
            // starts with the foes first (when nothing else is left to choose).
            if (_ambushUp == '${run.seed}:${run.floor}')
              Positioned.fill(
                child: TowerToastHold(
                  child: TowerAmbushBanner(
                    key: ValueKey('tower_ambush_$_ambushUp'),
                    onClose: () async {
                      // The banner stays over the floor until the fight covers it
                      // (no frame of the old screen between the two).
                      if (towerLandingStepOf(run, data) ==
                          TowerLandingStep.fight) {
                        await _fight(run, data);
                      }
                      if (mounted) setState(() => _ambushUp = null);
                    },
                  ),
                ),
              ),
            TowerDiscoveryWatch(floor: run.floor, coins: run.coins),
            // By the fire, the climb's ladder at the left as on the other
            // pages (2.10.555); the foe's name over the flag stays.
            if (fireBare && _bookmark == null)
              Positioned(
                top: top + 56,
                left: 0,
                bottom: 24 + MediaQuery.paddingOf(context).bottom,
                width: towerLadderWidth + 12,
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
                    child: TowerLadder(
                      key: const Key('tower_fire_ladder'),
                      floor: headFloor,
                      jump: jump,
                      forks: _forkMarks(run),
                      skipped: run.skippedFloors,
                      skies: towerSkySigns(run),
                      storm: towerStormSignFloor(run),
                      best:
                          ref.watch(towerProvider).value?.progress.bestFloor ??
                              0,
                    ),
                  ),
                ),
              ),
            // One panel (2.10.555): no tab banners. Where the hero does not
            // stand, his portrait in the top right corner opens it; by the
            // fire, the hero himself (below).
            if (!bare &&
                _bookmark == null &&
                !((bonfire || merchant) && run.stallOffer.isEmpty))
              Positioned(
                top: 4,
                right: 8,
                child: TowerVicaTarget(
                  id: 'portrait',
                  child: TowerGainWatch(
                    child: TowerHeroPortrait(
                      raceId: run.raceId,
                      professionId: run.professionId,
                      onOpen: () => _openPanel(TowerBookmark.stats),
                    ),
                  ),
                ),
              ),
            if (_bookmark == null &&
                (bonfire || merchant) &&
                run.stallOffer.isEmpty)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final seat = towerHeroSeatRect(
                      Size(box.maxWidth, box.maxHeight),
                      towerGroundKeyOf(run.floor),
                      centred: merchant,
                    );
                    final maxHp = towerHeroOf(run, data).maxHealth;
                    return Stack(
                      children: [
                        // Fire B: the health just over the hero, only when hurt,
                        // and the bag that holds the four tabs beside him.
                        if (fireBare && run.health < maxHp && maxHp > 0)
                          Positioned(
                            // Centred over his head, on its own dark plate.
                            // Room for large text (QA: "13/29" ran over at
                            // 1.3x); the plate scales down past it.
                            left: seat.center.dx - 64,
                            width: 128,
                            top: seat.top + seat.height * 0.45 - 22,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: TowerFireHealth(
                                  now: run.health,
                                  max: maxHp,
                                ),
                              ),
                            ),
                          ),
                        Positioned.fromRect(
                          rect: seat,
                          child: TowerVicaTarget(
                            id: 'hero',
                            // A double tap opens the panel; a long press too,
                            // and a screen reader's tap, for who cannot double
                            // tap.
                            child: TowerGainWatch(
                              child: Semantics(
                                button: true,
                                label: tr(ref, 'tower_hero_open'),
                                onTap: () => _openPanel(TowerBookmark.stats),
                                child: GestureDetector(
                                  key: const Key('tower_hero_tap'),
                                  behavior: HitTestBehavior.translucent,
                                  onDoubleTap: () =>
                                      _openPanel(TowerBookmark.stats),
                                  onLongPress: () =>
                                      _openPanel(TowerBookmark.stats),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            // Vica presents what has just arrived (2.10.415), one line at a
            // time, over the floor; what she points at stays tappable. Not
            // while an event's sheet waits for its answer: her tip lay on the
            // card and took its first tap (seen on 523's stills).
            // Nor while the floor's arrival notice (or the ambush's banner)
            // is up: one voice at a time, the notice's rows read whole; her
            // tip comes once it is closed (2.10.541).
            if (_bookmark == null &&
                _arrivalUp == null &&
                _ambushUp == null &&
                !run.checkPending &&
                !(!choosing &&
                    towerLandingStepOf(run, data) == TowerLandingStep.event))
              Positioned.fill(
                // Her hint on the hero waits while the merchant's store
                // is open: it would lie on the store's buttons.
                child: TowerVicaGuide(
                  floorKey: '${run.seed}:${run.floor}',
                  heroHint: bonfire || (merchant && _storeUp != storeKey),
                  bag: fireBare,
                  fills: {
                    if (towerSetbackOnBanner(run, data)?.ability case final a?)
                      '{stat}': tr(ref, '${a}_label'),
                  },
                ),
              ),
            // The bag open: the notes keep their slot on the page (its button
            // is drawn in the top right corner, under the status bar; QA's
            // recount of fire B: without one it lay in the status bar).
            if (bare && _bookmark != null)
              Positioned(
                top: top + 8,
                left: 8,
                child: const FeedbackSlot(key: Key('tower_fire_notes')),
              ),
            // Fire B's top strip: back, the floor's number, the weather.
            if (doorsBare && _bookmark == null) ...[
              Positioned(
                top: top + 8,
                right: 8,
                child: const FeedbackSlot(key: Key('tower_door_notes')),
              ),
              Positioned(
                top: top + 56,
                right: 10,
                child: TowerGainWatch(
                  child: TowerHeroPortrait(
                    raceId: run.raceId,
                    professionId: run.professionId,
                    onOpen: () => _openPanel(TowerBookmark.stats),
                  ),
                ),
              ),
              if (run.health < towerHeroOf(run, data).maxHealth)
                Positioned(
                  top: top + 60,
                  left: 14,
                  child: TowerFireHealth(
                    now: run.health,
                    max: towerHeroOf(run, data).maxHealth,
                  ),
                ),
            ],
            if (bare && _bookmark == null)
              Positioned(
                top: top,
                left: 0,
                right: doorsBare ? feedbackSlotWidth + 6 : 0,
                child: TowerFireTop(
                  run: run,
                  onBack: _busy ||
                          _checkRolling != null ||
                          _ambushUp == '${run.seed}:${run.floor}'
                      ? null
                      : () => _leave(run),
                  // The forecast always opens, a clear sky's too (QA's
                  // recount of fire B).
                  onSky: () => showTowerForecast(context, run),
                ),
              ),
            if (_bookmark != null)
              Positioned(
                top: bare ? top + 56 : 8,
                left: 8,
                right: 8,
                bottom: 8 + MediaQuery.paddingOf(context).bottom,
                // The weather stays behind it (tower_sky_hole.dart).
                child: TowerSkyHole(
                  child: TowerBookmarkPanel(
                      run: run,
                      data: data,
                      which: _bookmark!,
                      onSwitch: (b) {
                        towerVicaTouched(ref, b.name);
                        setState(() => _bookmark = b);
                      },
                      onClose: () => setState(() => _bookmark = null)),
                ),
              ),
            // The check's d20 in its own pop-in, then straight on.
            if (_checkRolling != null)
              Positioned.fill(
                child: TowerToastHold(
                  child: TowerCheckRoll(
                    key: ValueKey('tower_check_${run.seed}_${run.floor}'),
                    result: _checkRolling!,
                    ambush: _checkAmbush,
                    onDone: () => _checkDone(data),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The floor's fight rules as red tags (the forced ambush, the condition, the
/// Hex, the affixes, the Elite marks): on the floor page under the foes, and
/// by the fire under the top strip (fire B keeps them, 2.10.521).
List<Widget> _floorRedTags(
  WidgetRef ref,
  TowerRun run,
  TowerFloor floor, {
  bool fire = false,
}) =>
    [
      // Rules 5's early floors: the forced ambush, foes first.
      // The foes striking first: the small dark tag with its icon, as the
      // fight shows it (2.10.522).
      if (towerAmbushFloor(run))
        towerTagBehind(TowerRuleTag(tr(ref, 'tower_ambush_tag'))),
      // Rules 29: the fight's condition, told before it (an
      // Ambush, the Dark, the High Ground, a Shrine, Cramped).
      // By the fire only the foes striking first stays on the scene; the
      // other conditions are told in the flag's details (2.10.523).
      if (towerConditionOf(run, floor) case final c?
          when !(c == BattlefieldCondition.ambush && towerAmbushFloor(run)) &&
              (!fire || c == BattlefieldCondition.ambush))
        towerTagBehind(
          c == BattlefieldCondition.ambush
              ? TowerRuleTag(
                  towerConditionTag(ref, c),
                  key: Key('tower_condition_${c.name}'),
                )
              : InkTag(
                  towerConditionTag(ref, c),
                  key: Key('tower_condition_${c.name}'),
                  red: true,
                ),
        ),
      // The Hex of a gamble card: this floor's foes 15% stronger.
      if (towerHexedOf(run) && !fire)
        towerTagBehind(InkTag(tr(ref, 'tower_hex_tag'), red: true)),
      // By the fire the flag says the Elite (its star, its word) and its
      // details the traits: no chips again over the scene (2.10.523).
      if (!fire) ...[
        for (final a in floor.affixes)
          towerTagBehind(InkTag(tr(ref, affixLabelKey(a)), red: true)),
        for (var i = 0; i < floor.enemyIds.length; i++)
          if ((i == 0 && floor.elite) || floor.elitePack)
            towerTagBehind(InkTag(tr(ref, 'tower_floor_elite'))),
      ],
    ];

/// Whether an ambush floor skips the bonfire (note 26, v2.10.291): its banner,
/// then the fight, the forced early ambush included. Off in the tests, as in
/// test/flutter_test_config.dart (the older ones keep the old landing); the
/// tests of the new flow turn it on.
bool towerAmbushSkipsFire = true;

/// Whether the floor is an ambush: the early floors' forced ambush (rules 5) or
/// a floor effect of one.
bool _ambushFloor(TowerRun run, TowerData data) =>
    (towerAmbushSkipsFire && towerAmbushFloor(run)) ||
    towerFloorEffectsOf(
      run,
      data,
    ).any((e) => e.kind == TowerFloorEffectKind.ambush);

/// Whether the floor is a merchant's with its store open, in the bonfire's look
/// (the keeper by the fire with his stall, v2.10.271); off with the bonfire
/// (towerBonfireOn), as in the tests.
bool _merchantNow(TowerRun run, dynamic event) =>
    towerBonfireOn &&
    !run.isDescent &&
    event?.kind == TowerEventKind.merchant &&
    (event?.storeOpen ?? false);

/// Whether the floor shows the bonfire now: an ordinary floor, the fight the
/// next step, no event on it, no reward waiting; and the quiet landing of a
/// cleared floor, whatever it held, that has nothing to choose (no cards, no
/// stats, no check waiting): the bonfire marks that rest too (the user, v2.10.264).
bool _bonfireNow(TowerRun run, TowerData data, dynamic event) {
  final cleared = run.status == TowerStatus.choosing;
  // Before the fight: every floor whose next step is its fight (2.10.523,
  // the user: "always the fire"), an Elite's, a guardian's, a floor whose
  // setback comes after its fight (told on the flag) or whose talk is over;
  // a choice still open keeps its page. Once cleared, any floor rests, but
  // for a store still open.
  if (cleared
      ? !towerBonfireOn || (event?.storeOpen ?? false)
      : !towerBonfireOn) {
    return false;
  }
  // An ambush floor does not stop at the fire: its banner, then the fight
  // (the user's note 26, 10 December).
  if (towerAmbushSkipsFire && _ambushFloor(run, data)) return false;
  if (!cleared) {
    // The pedlar's question pops over the fire (a dialog), as it did over
    // the floor page.
    final step = towerLandingStepOf(run, data);
    return step == TowerLandingStep.fight ||
        step == TowerLandingStep.pedlar ||
        // A talk, a shortcut or a bargain to choose: its sheet over the fire.
        (step == TowerLandingStep.event && towerEventModalOn);
  }
  // Nothing to choose: not the pouches (the pantheon), not a gear piece
  // waiting, not a stall's boons (the user's note 22: the banner shows on the
  // bonfire scene only, never over another step).
  // A setback still to roll (its test after the won fight) comes up in its
  // sheet over the fire too (QA's replay of 523).
  return run.offer.isEmpty &&
      (!run.checkPending ||
          (towerEventModalOn &&
              towerEventOf(run, data)?.kind == TowerEventKind.test)) &&
      towerPendingPicks(run) == 0 &&
      !run.atPouchStep &&
      run.pendingGear == null &&
      run.stallOffer.isEmpty;
}

class _FloorIntro extends ConsumerWidget {
  const _FloorIntro({
    super.key,
    required this.run,
    required this.data,
    required this.busy,
    required this.onFight,
    this.eventIntroSeen,
    this.onEventIntro,
    this.onFightWith,
    this.onShortcut,
    this.onParley,
    this.onBuy,
    this.onLeaveStore,
    this.onBargain,
    this.onFace,
    this.event,
    this.storeShown = true,
    this.waits = false,
    this.onSkyOpen,
  });

  /// A tap on the sky box: the weather's pop-in.
  final VoidCallback? onSkyOpen;

  /// Whether an open merchant's panel is up (v2.10.406): on a merchant's
  /// landing by the fire it opens by a tap on the merchant and closes back
  /// to the scene.
  final bool storeShown;

  /// The arrival's window is up (or not known yet): the floor's own windows
  /// wait for it to close, one at a time (#1942).
  final bool waits;

  /// The setback's check waiting (the event modal): Face it rolls it.
  final VoidCallback? onFace;

  /// The sudden event whose card has been tapped (`seed:floor:kind`), and
  /// the tap: the card (B) comes before the event's modal.
  final String? eventIntroSeen;
  final void Function(String key)? onEventIntro;

  final TowerRun run;
  final TowerData data;

  /// The floor's event: the last result, the floor met again, a rival.
  final TowerEventView? event;
  final bool busy;
  final VoidCallback onFight;

  /// "Fight with {die}": the die picked with the tap (two dice or more).
  final void Function(String dieId)? onFightWith;

  /// The shortcut's choice (true: the stair); the fight waits for it.
  final void Function(bool take)? onShortcut;

  /// The parley's choice (true: talk); the fight waits for it.
  final void Function(bool talk)? onParley;

  /// The merchant's Buy and Leave, and the bargain's choice (true takes
  /// it); the fight waits for the store to close or the bargain to be chosen.
  final void Function(String id)? onBuy;
  final VoidCallback? onLeaveStore;
  final void Function(bool accept)? onBargain;

  /// The open merchant's goods as a menu (towerStoreMenuOf); null when no
  /// merchant is open.
  Widget? _storeMenu(WidgetRef ref, TowerRun run, SimCharacter hero) =>
      towerStoreMenuOf(ref, run, data, hero, onBuy);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final floor = towerFloorOf(run, data);
    final hero = towerHeroOf(run, data);
    final enemies =
        ref.watch(localizedDbProvider(enemiesSchema)).value ?? const {};
    final band = floor.floor <= 10
        ? 1
        : floor.floor <= 20
            ? 2
            : 3;
    final danger = floor.kind != TowerFloorKind.fight;
    final storeOpen =
        (event?.storeOpen ?? false) && event?.kind == TowerEventKind.merchant;
    // A merchant's landing with the panel closed (v2.10.406): it reads as a
    // rest by the fire, the merchant seated in the scene.
    final restMerchant = storeOpen && !storeShown;
    final bonfire = _bonfireNow(run, data, event) || restMerchant;
    // Fire B: by the fire the page says nothing; the scene, its top strip
    // and the foe's flag say it all (2.10.521).
    // (A choice still open on the floor, a talk or a shortcut, comes up in
    // its sheet over the fire: see fireOnly below.)
    Widget? fireOnly;
    if (bonfire && !restMerchant && !run.isDescent) {
      final tags = _floorRedTags(ref, run, towerFloorOf(run, data), fire: true);
      // Under the top strip (back, number, weather), at the right.
      fireOnly = tags.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              key: const Key('tower_fire_tags'),
              padding: const EdgeInsets.fromLTRB(8, 56, 8, 0),
              child: Align(
                alignment: Alignment.topRight,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 4,
                  children: tags,
                ),
              ),
            );
    }
    final windUps = towerFoeWindUpOf(run, data);
    final dice = towerDiceOf(run, data, clans: ref.watch(clanDataProvider));
    final storeAlone = storeOpen && storeShown;
    final hp = hero.maxHealth <= 0
        ? 0.0
        : (run.health / hero.maxHealth).clamp(0.0, 1.0);

    // The event modal: a choice still open (a shortcut, a parley, a bargain) or
    // a setback's check waiting is put on arrival in a sheet over the dimmed
    // floor, which cannot be left without choosing; its card is the same one
    // that would sit in the floor.
    final open = event?.accepted == null;
    final modalCard = switch (event) {
      final e? when towerEventModalOn && onFace != null => TowerEventCard(
          e,
          bagFull: false,
          onFace: onFace,
        ),
      final e?
          when towerEventModalOn &&
              open &&
              e.kind == TowerEventKind.shortcut &&
              onShortcut != null =>
        TowerEventCard(e, onShortcut: onShortcut),
      final e?
          when towerEventModalOn &&
              open &&
              e.kind == TowerEventKind.parley &&
              onParley != null =>
        TowerEventCard(e, onParley: onParley, foeId: floor.enemyIds.first),
      final e?
          when towerEventModalOn &&
              open &&
              e.kind == TowerEventKind.bargain &&
              onBargain != null =>
        TowerEventCard(e, onBargain: onBargain),
      _ => null,
    };
    if (fireOnly != null && modalCard == null) return fireOnly;
    final scrollView = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The band and the floor's number clear of the bookmark tabs
          // (on a narrow phone they wrap instead of running under them).
          TowerTabsClear(
            lines: [
              // A descent has no band of the Tower: its depth stands alone.
              if (!run.isDescent)
                (
                  tr(ref, 'tower_band_$band').toUpperCase(),
                  theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.2,
                    color: inkGrey,
                  ),
                ),
              (
                _floorTitleOf(ref, run),
                theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            builder: (shrink) {
              // The words keep the season's leaves behind them.
              Widget fit(Widget text) => InkSeasonBehind(
                    minWidth: 0,
                    tight: true,
                    child: shrink
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: text,
                          )
                        : text,
                  );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!run.isDescent)
                    fit(
                      Text(
                        tr(ref, 'tower_band_$band').toUpperCase(),
                        maxLines: shrink ? 1 : null,
                        style: theme.textTheme.labelMedium?.copyWith(
                          letterSpacing: 1.2,
                          color: inkGrey,
                        ),
                      ),
                    ),
                  // The floor's number, large and paper white (v1.1005).
                  fit(
                    Text(
                      _floorTitleOf(ref, run),
                      key: const Key('tower_floor_label'),
                      maxLines: shrink ? 1 : null,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: inkPaper,
                        fontWeight: FontWeight.w800,
                        shadows: const [Shadow(blurRadius: 8, color: inkBlack)],
                      ),
                    ),
                  ),
                ],
              );
            },
            // The chips under the title, clear of the tags too (#1881).
            after: Wrap(
              spacing: 8,
              children: [
                if (towerShows(ref, 'gold'))
                  TowerVicaTarget(
                    id: 'gold',
                    child: TowerCoinChip(coins: run.coins),
                  ),
                TowerNextLootChip(run: run),
                if (run.heat > 0)
                  TowerHeatChip(heat: run.heat, fever: run.isDescent),
                if (run.isDescent && towerSkiesAhead(run).isNotEmpty)
                  TowerSkyChip(
                    run: run,
                    onOpen: () => showDescentForecast(context, run),
                  ),
              ],
            ),
          ),
          if (!run.isDescent)
            Text(
              tr(ref, 'tower_floor_${run.floor}'),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                color: inkGrey,
              ),
            ),
          if (event case final e?) ...[
            const SizedBox(height: 10),
            if (e.result case final r? when r.to == run.floor)
              TowerEventResultLine(
                r,
                deal: e.deal,
                rolls: ref.read(towerProvider.notifier).eventIsNew(r),
                onShown: ref.read(towerProvider.notifier).markEventShown,
              ),
            if (e.revisit) ...[
              const SizedBox(height: 6),
              const TowerRevisitLine(),
            ],
            // The setback ahead, as a line: the test and its odds, rolled when
            // the climb goes on.
            if (e.kind == TowerEventKind.test &&
                onFace == null &&
                e.ability != null) ...[
              const SizedBox(height: 6),
              TowerEventRecap(e),
            ],
            if (e.kind == TowerEventKind.rival) ...[
              const SizedBox(height: 6),
              TowerEventCard(e),
            ],
            if (e.kind == TowerEventKind.shortcut && modalCard == null) ...[
              const SizedBox(height: 6),
              TowerEventCard(e, onShortcut: onShortcut),
            ],
            if (e.kind == TowerEventKind.parley && modalCard == null) ...[
              const SizedBox(height: 6),
              TowerEventCard(
                e,
                onParley: onParley,
                foeId: floor.enemyIds.first,
              ),
            ],
            if ((e.kind == TowerEventKind.merchant && !restMerchant) ||
                (e.kind == TowerEventKind.bargain && modalCard == null)) ...[
              const SizedBox(height: 6),
              TowerEventCard(
                e,
                onBuy: onBuy,
                onLeaveStore: onLeaveStore,
                onBargain: onBargain,
                storeMenu: _storeMenu(ref, run, hero),
              ),
            ],
          ],
          // The store is alone on its step (one choice a screen): the foes,
          // the oaths and the hero wait behind it.
          if (!storeAlone) ...[
            if (danger) ...[
              const SizedBox(height: 10),
              Container(
                key: const Key('tower_danger_band'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: inkBlack,
                  border: Border(
                    left: BorderSide(color: inkRed, width: 4),
                    top: BorderSide(color: inkRed),
                    right: BorderSide(color: inkRed),
                    bottom: BorderSide(color: inkRed),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        ref,
                        towerKeyFor(
                          floor.kind == TowerFloorKind.boss
                              ? 'tower_floor_boss'
                              : 'tower_floor_warden',
                          descent: run.isDescent,
                        ),
                      ).replaceAll('{n}', '${run.floor}'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: inkRed,
                        letterSpacing: 1,
                      ),
                    ),
                    if (floor.kind == TowerFloorKind.boss)
                      Text(
                        tr(
                          ref,
                          run.isDescent
                              ? 'descent_boss_line_${run.floor}'
                              : 'tower_boss_line_${run.floor}',
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
            // The oaths open with the climb's floor 10 (the discovery, Core's
            // rule: towerOathsOpenIn).
            if (!towerDiscoveryOn || core.towerOathsOpenIn(run)) ...[
              InkLabel(tr(ref, 'tower_oaths_label')),
              _SwornRow(run: run),
            ],
            if (!bonfire) ...[
              InkLabel(tr(ref, 'tower_foes')),
              InkFoeBand(
                plate: run.isDescent
                    ? descentPlate(run.floor)
                    : towerFloorPlate(floor.floor) ?? towerBackdropAsset(band),
                lit: danger,
                foes: [
                  for (var i = 0; i < floor.enemyIds.length; i++)
                    InkBandFoe(
                      floor.enemyIds[i],
                      towerEnemyName(
                        enemies[floor.enemyIds[i]],
                        floor.enemyIds[i],
                      ),
                      windUpLabel: windUps[i] == null
                          ? null
                          : tr(
                              ref,
                              'tower_windup_plate',
                            ).replaceAll('{n}', '${windUps[i]}'),
                    ),
                ],
              ),
            ] else ...[
              // What Vica's tip never lies on (towerVicaKeepId).
              TowerVicaTarget(
                id: towerVicaKeepId,
                child: TowerBonfireInfo(
                  health: hp,
                  healthText: '${run.health} / ${hero.maxHealth}',
                  healthKey: const Key('tower_health'),
                  foes: [
                    for (final id in floor.enemyIds)
                      towerEnemyName(enemies[id], id),
                  ],
                ),
              ),
            ],
            // Rules 29: the sky's stretch and what it gives and takes; the
            // older climbs keep their tags.
            if (towerSkiesAhead(run).isEmpty)
              TowerWeatherTags(run: run, data: data)
            // The Descent (rules 32): its weather is one small sign among the
            // chips under the title, the forecast on tap (nothing here).
            else if (run.isDescent)
              const SizedBox.shrink()
            else
              TowerSkyBox(
                run: run,
                fire: bonfire,
                onOpen: towerSkyRowsOf(run, data).isEmpty ? null : onSkyOpen,
              ),
            // The marks wrap under the picture: an Elite with an affix is too
            // wide for a nameplate. A lone Elite wears its mark, a pack made an
            // Elite pack (the shortcut's tougher fight) its own.
            if (floor.affixes.isNotEmpty ||
                towerConditionOf(run, floor) != null ||
                floor.elite ||
                floor.elitePack ||
                towerHexedOf(run) ||
                towerAmbushFloor(run))
              TowerVicaTarget(
                id: towerVicaKeepTagsId,
                child: Padding(
                  // By the fire the scene waits below: tighter, so the red
                  // tags are read whole at rest on a short phone (505).
                  padding: EdgeInsets.only(top: bonfire ? 6 : 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: _floorRedTags(ref, run, floor),
                  ),
                ),
              ),
            if (!bonfire) ...[
              const SizedBox(height: 10),
              InkHeroBand(
                plate: towerBackdropAsset(band),
                sprite: heroSpriteFor(run.raceId, run.professionId),
                raceId: run.raceId,
                professionId: run.professionId,
                health: hp,
                healthText: '${run.health} / ${hero.maxHealth}',
                healthKey: const Key('tower_health'),
                title: tr(ref, 'tower_your_health'),
              ),
            ],
          ],
          const SizedBox(height: 16),
          // A shortcut is chosen first: its card holds the two buttons.
          // A shortcut or a parley is chosen first, a bargain too, and an open
          // store is left first: their cards hold the buttons.
          if ((!(event?.kind == TowerEventKind.shortcut ||
                      event?.kind == TowerEventKind.parley ||
                      event?.kind == TowerEventKind.bargain) ||
                  event?.accepted != null) &&
              !((event?.storeOpen ?? false) &&
                  event?.kind == TowerEventKind.merchant))
            if (dice.length >= 2)
              // Two dice or more: the Fight button is the die choice, one
              // tap fights with that die.
              for (final d in dice)
                // Vica's tip never lies on a die's button (QA on 541).
                TowerVicaTarget(
                  id: towerVicaKeepTagsId,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkButton(
                          buttonKey: Key('tower_fight_${d.id}'),
                          label: tr(
                            ref,
                            'tower_fight_with',
                          ).replaceAll('{die}', towerDieName(ref, d.id)),
                          onPressed: busy || onFightWith == null
                              ? null
                              : () => onFightWith!(d.id),
                          primary: d.inPlay,
                        ),
                        // A caster's die with no Ink face says so (#1861).
                        if (towerNoInkLine(ref, run, data, d.id)
                            case final noInk?)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: TowerNoInkChip(
                                noInk,
                                key: Key('tower_fight_no_ink_${d.id}'),
                              ),
                            ),
                          ),
                        // The die's faces under its button: the choice is
                        // made on what the die does.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                          child: Builder(
                            builder: (context) {
                              final assigned = d.inPlay
                                  ? hero.diceSkillAssignments
                                  : towerDieAssignmentsOf(run, data, d.id);
                              return TowerFaceRow(
                                key: Key('tower_fight_faces_${d.id}'),
                                // As the fight rolls it (#1902).
                                faces: towerFacesAsRolled(
                                  d.faces,
                                  assigned,
                                  towerBastionKitOf(run, hero),
                                ),
                                side: 24,
                                assigned: assigned,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
            // By the bonfire the flag is the way into the fight (tap: the
            // next foe, again: the fight); no Fight button there (the
            // user's note of 20 December, v2.10.403). A floor with no flag
            // (boss, warden, elite, an event) keeps it, fixed at the foot
            // below (#1764: on a 640 phone it fell under the screen).
            else if (!bonfire)
              const SizedBox.shrink(),
        ],
      ),
    );
    final pinFight = !bonfire &&
        dice.length < 2 &&
        (!(event?.kind == TowerEventKind.shortcut ||
                event?.kind == TowerEventKind.parley ||
                event?.kind == TowerEventKind.bargain) ||
            event?.accepted != null) &&
        !((event?.storeOpen ?? false) &&
            event?.kind == TowerEventKind.merchant);
    final page = fireOnly ??
        (pinFight
            ? TowerPinnedActions(
                padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
                body: scrollView,
                actions: Align(
                  alignment: Alignment.centerLeft,
                  child: TowerVicaTarget(
                    id: 'fight',
                    child: InkButton(
                      buttonKey: const Key('tower_fight'),
                      label: tr(ref, 'tower_fight'),
                      onPressed: busy ? null : onFight,
                      primary: true,
                    ),
                  ),
                ),
              )
            : scrollView);
    if (waits && (modalCard != null || storeAlone)) {
      return IgnorePointer(child: page);
    }
    // The merchant's room is not a sheet, but it too opens behind the card
    // (the user, 7 December 2026: card, then the room, every time).
    if (modalCard == null) {
      final key = '${run.seed}:${run.floor}:merchant';
      if (storeAlone && onEventIntro != null && eventIntroSeen != key) {
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(child: Opacity(opacity: 0.35, child: page)),
            const TowerToastHold(child: SizedBox.shrink()),
            TowerEventIntro(
              key: ValueKey('popin:$key'),
              kind: TowerEventKind.merchant,
              onTap: () => onEventIntro!(key),
            ),
          ],
        );
      }
      return page;
    }
    // A sudden event first shows its card (B); a tap opens the choice.
    // One the player chose at the doors opens at once, and so do the
    // shortcut and the parley: their sheet carries the card's picture and
    // title (less is more, round 2).
    final shown = event;
    final introKey = '${run.seed}:${run.floor}:${shown?.kind?.name}';
    final oneSheet = towerEventOneSheet.contains(shown?.kind);
    if (!oneSheet &&
        shown != null &&
        shown.kind != null &&
        onEventIntro != null &&
        !towerDoorChose(run, shown.kind!) &&
        eventIntroSeen != introKey) {
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: Opacity(opacity: 0.35, child: page)),
          const TowerToastHold(child: SizedBox.shrink()),
          TowerEventIntro(
            key: ValueKey('popin:$introKey'),
            kind: shown.kind!,
            onTap: () => onEventIntro!(introKey),
          ),
        ],
      );
    }
    final note = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: onFace != null ? inkRed : inkGrey,
          fontWeight: FontWeight.w700,
        );
    final noteText = tr(
      ref,
      onFace != null ? 'tower_event_modal_forced' : 'tower_event_modal_choose',
    );
    // One sheet per floor event (round 2): its picture and title head it
    // (a Bargain's character heads its own card), the line "Choose your way"
    // goes; a forced setback keeps its one line under the head.
    final headed = oneSheet && towerEventHeaded.contains(shown!.kind);
    final Widget lead = !oneSheet
        ? Text(noteText, style: note)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (headed)
                TowerEventHead(
                  shown.kind!,
                  // A setback says its own test as its one title.
                  title:
                      shown.kind == TowerEventKind.test && shown.ability != null
                          ? tr(ref, 'tower_event_test_title').replaceAll(
                              '{ability}',
                              tr(ref, '${shown.ability}_label').toLowerCase(),
                            )
                          : null,
                ),
              if (onFace != null)
                Text(noteText, textAlign: TextAlign.center, style: note),
            ],
          );
    // On a short screen the answers stay at the sheet's foot with their odds
    // and outcomes, and the words above scroll under a fade (the user's rule
    // of pinned buttons); a tall one shows the card whole.
    final pin = towerEventPinned(context);
    final modal = Container(
      key: const Key('tower_event_modal'),
      padding: inkPopupInside(context, gap: pin ? 0 : 2),
      decoration: inkPopupPanel(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pinned, the line scrolls with the card's words.
          if (pin)
            Flexible(
              child: TowerEventPin(lead: lead, child: modalCard),
            )
          else ...[
            lead,
            const SizedBox(height: 8),
            modalCard,
          ],
        ],
      ),
    );
    // The standing note waits until the event's card is answered.
    return TowerSheetOverSnow(
      under: IgnorePointer(
        child: Opacity(
          opacity: 0.35,
          child: Stack(
            children: [
              page,
              const TowerToastHold(child: SizedBox.shrink()),
            ],
          ),
        ),
      ),
      sheet: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 12),
        child: Center(child: pin ? modal : SingleChildScrollView(child: modal)),
      ),
    );
  }
}

/// The clans the run has sworn to, the main one first: their banners, or
/// "Unsworn" before the first oath.
class _SwornRow extends ConsumerWidget {
  const _SwornRow({required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final factions = ref.watch(factionsProvider);
    final sworn = run.clanIds;
    return InkPanel(
      key: const Key('tower_sworn'),
      decor: const EnvParts(corners: true),
      child: sworn.isEmpty
          ? Text(
              tr(ref, 'tower_unsworn'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final id in sworn)
                  if (factions[id] case final faction?)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClanDisc(faction, size: 28, name: true),
                        if (id == run.mainClanId && sworn.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              '(${tr(ref, 'tower_main_clan')})',
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                      ],
                    ),
              ],
            ),
    );
  }
}

/// The floor's frame while the Tower's data loads (v2.10.120): the header and
/// the rail on the saved floor, so the screen does not start on a loader.
class _FloorSkeleton extends ConsumerWidget {
  const _FloorSkeleton({required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(_towerTitleOf(ref, run)),
        ),
        actions: const [FeedbackSlot()],
      ),
      body: TowerBackdrop(
        floor: run.floor,
        descent: run.isDescent,
        child: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The Tower's rail is not a descent's (#1842).
              if (!run.isDescent)
                SizedBox(
                  width: towerLadderWidth + 12,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: 0,
                      maxWidth: towerLadderWidth + 12,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 4, 8),
                        child: TowerLadder(
                          floor: run.floor,
                          forks: const [],
                          skipped: run.skippedFloors,
                          skies: towerSkySigns(run),
                          storm: towerStormSignFloor(run),
                          best: ref
                                  .watch(towerProvider)
                                  .value
                                  ?.progress
                                  .bestFloor ??
                              0,
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(child: TowerSkeletonHeader(run: run)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The saved run's header, as the floor draws it: the band, "Floor N of 30",
/// the coins, the weather and the floor's name, all from the run alone. It is
/// the skeleton's body, and it stays under the content while that fades in, so
/// the header never goes out.
class TowerSkeletonHeader extends ConsumerWidget {
  const TowerSkeletonHeader({super.key, required this.run});

  final TowerRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final kind = run.weather ? towerSkyOfRun(run, run.floor).kind : null;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TowerFloorHeader(run: run, floor: run.floor),
          if (kind != null && kind != WeatherKind.clear)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                children: [
                  towerTagBehind(InkTag(tr(ref, 'weather_${kind.name}'))),
                ],
              ),
            ),
          if (!run.isDescent)
            Text(
              tr(ref, 'tower_floor_${run.floor}'),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontStyle: FontStyle.italic,
                color: inkGrey,
              ),
            ),
        ],
      ),
    );
  }
}

/// A step's first appearance: it fades in once, on the floor's first build
/// (the climb's entry); later steps are the floor's own business. Off or a
/// built-in-place cut shows it at once.
class TowerStepFade extends ConsumerStatefulWidget {
  const TowerStepFade({
    super.key,
    required this.child,
    this.underlay,
    this.animate = true,
  });

  final Widget child;

  /// What stays under the content while it fades in (the saved header).
  final Widget? underlay;

  /// Whether it fades at all (only the floor's intro does: the other steps
  /// have their own header and appear at once).
  final bool animate;

  @override
  ConsumerState<TowerStepFade> createState() => _TowerStepFadeState();
}

class _TowerStepFadeState extends ConsumerState<TowerStepFade>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;
  bool _faded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null) return;
    final motion = TowerMotion.read(context, ref);
    final d = widget.animate ? motion.of(TowerMotion.step) : Duration.zero;
    _faded = d == Duration.zero;
    _c = AnimationController(
      vsync: this,
      duration: d,
      value: d == Duration.zero ? 1 : 0,
    )..forward().whenComplete(() {
        // The header under the fade has done its work: it goes, so the text
        // is never drawn twice.
        if (mounted) setState(() => _faded = true);
      });
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.passthrough,
        children: [
          if (widget.underlay != null && !_faded)
            Positioned.fill(child: widget.underlay!),
          FadeTransition(opacity: _c!, child: widget.child),
        ],
      );
}

/// The open merchant's goods of [run] as a menu of one-line goods, each in
/// its own pop-in (v2.10.137); null when no merchant is open. The Tower's
/// stall and a Descent's rare merchant's (v2.10.540: his wares had no words
/// nor pictures on the Descent's page) share it.
Widget? towerStoreMenuOf(
  WidgetRef ref,
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  void Function(String id)? onBuy,
) {
  final goods = towerStoreGoodsOf(run, data);
  if (goods.isEmpty) return null;
  final tower = ref.read(towerProvider.notifier);
  return TowerStoreMenu(
    goods: goods,
    wallet: run.coins,
    onBuy: onBuy,
    onBuyExtra: () => tower.setRun(towerBuyExtraBoon(run, data, hero: hero)),
    smithDice: [
      for (final (i, id) in towerSmithDiceOf(hero).indexed)
        (index: i, name: towerDieName(ref, id)),
    ],
    smithFaces: (die) => towerSmithableFaces(run, data, die, hero: hero),
    smithSkills: (die) => towerSmithSkillsOf(run, data, die, hero: hero),
    onSmith: (die, face) =>
        tower.setRun(towerSmith(run, data, die, face, hero: hero)),
    // The Hooded Stranger's blood price (rules 19).
    onBlood: (die, face) =>
        tower.setRun(towerBloodHone(run, data, die, face, hero: hero)),
    // The dice seller's true cut (rules 23).
    onTrueCut: (die, face) =>
        tower.setRun(towerTrueCut(run, data, die, face, hero: hero)),
  );
}
