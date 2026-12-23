// QA: a sweep of Tower climbs on the bot, for bugs and for numbers (docs/qa/
// tower-sweep-*.md). Inert without TOWER_SWEEP_OUT=<file.jsonl>: it then plays
// seeds x heats x policies x unlocks on the live ruleset (rules towerRulesLive,
// events towerEventsLive) and writes one JSON line a climb: its end, where it
// died and to what, the offers it was dealt and what it took, the events it
// met, and every problem found on the way (an exception, a stuck climb, an
// impossible number, a table with a repeated gift, a pending gear or check
// left unresolved, a run that does not read back the same after a save).
//
// TOWER_SWEEP_FIRST (1), TOWER_SWEEP_COUNT (100), TOWER_SWEEP_HEATS (0,1,2,3),
// TOWER_SWEEP_POLICIES (greedy,random,first,last,refuse), TOWER_SWEEP_UNLOCKS
// (none,all), TOWER_SWEEP_RESUME (8: every seed divisible by it is also saved
// and read back at each choice).
//
// The policies vary what is taken at a table: `greedy` is the bot's own
// (balance), `random` picks a card (one time in ten, none), `first` and `last`
// take the first or the last card, `refuse` takes none where it may, and `die`,
// `spell` and `gamble` take that kind of card whenever one is dealt (the
// bot's own choice otherwise), to see what a card the bot never takes is
// worth.
import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/dice_faces.dart'
    show
        isBasicFace,
        isOpenSkillFace,
        skillRarity,
        skillRarityFaceLimitsOverride;
import 'package:narrative_data_app/data/sim_policy.dart'
    show simDieValue, simPlainSkillValueOn;
import 'package:narrative_data_app/combat/combat_engine.dart'
    show faceMarkShare;

import 'package:narrative_data_app/combat/drawer_rime.dart'
    show
        drawerRimeOverride,
        rimeBrittleShareOverride,
        rimeChillHoldsOverride,
        rimeExactChillOverride,
        rimeIceHoldsOverride,
        rimeLandingChillsAllOverride,
        rimeLandingWindowOverride,
        rimeTriggerOverride;
import 'package:narrative_data_app/combat/carver_bastion.dart'
    show
        BastionSkill,
        bastionKitDrop,
        bastionKitOverride,
        bastionTowerFacePlainOverride,
        carverBastionOverride;
import 'package:narrative_data_app/combat/inker_core.dart'
    show inkerCoreOverride;
import 'package:narrative_data_app/combat/kindler_core.dart'
    show kindlerCoreOverride, kindlerSpellKindleOverride;
import 'package:narrative_data_app/combat/starters_by_floor.dart'
    show startersByFloorOverride;
import 'package:narrative_data_app/combat/tracker_core.dart'
    show trackerCoreOverride;
import 'package:narrative_data_app/combat/carver_core.dart'
    show
        carverCoreOverride,
        carverStartersOnly,
        carverStartersOverride,
        carverStopFuryOverride,
        carverThroughOnceOverride;
import 'package:narrative_data_app/combat/drawer_core.dart'
    show
        drawerAshWellDiscountOverride,
        drawerAshWellOverride,
        drawerBrimWidthOverride,
        drawerCoreOverride,
        drawerPourWisdomOverride,
        drawerStartersOnly,
        drawerStartersOverride,
        drawerVeinHealthOverride;
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart'
    show towerRareKeeperOverride;
import 'package:narrative_data_app/combat/foe_real_dice.dart'
    show
        foeAttackFaceWeightOverride,
        foeDieDamageScaleOverride,
        foeGuardFaceHealthOverride,
        foeHealFaceHealthOverride,
        foeRealDiceOverride;

import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_basic_skills.dart'
    show basicSkillsOverride;
import 'package:narrative_data_app/combat/armour_meter.dart'
    show armourMeterOverride, armourMeterTuning;
import 'package:narrative_data_app/combat/element_stacks.dart'
    show chillOverride, foeCritOverride, shockOverride;
import 'package:narrative_data_app/combat/status_effect.dart'
    show burnFoesOverride, burnOverride, burnSkyOverride, burnTradesOverride;
import 'package:narrative_data_app/data/sim_combat.dart'
    show
        simAimBust,
        simAimCount,
        simAimMult,
        simAimStarters,
        simAimTop,
        simBastionArts,
        simCarverAttackOnly,
        simCarverCount,
        simCarverFish,
        simCarverThroughFury,
        simDrawerCastsAfter,
        simDrawerFish,
        simDrawerTally,
        simInkerCount,
        simInkerEdgeTop,
        simInkerFish,
        simInkerLowBlow,
        simInkerOn,
        simInkerOpen,
        simInkerSharpen,
        simInkerSlyFloor,
        simInkerStarters,
        simInkerVenomFloor,
        simInkerVenomPower,
        simKindle,
        simKindleBurn,
        simKindleCount,
        simKindleHealBurn,
        simKindleStarters,
        simKindlerOverheal,
        simPackHealth,
        simPackRestFrom,
        simPackRestOn,
        simRimeBuilds,
        simRimeFreezes,
        simRimeLine,
        simRimeSaves,
        simRimeSpendDown,
        simSpellAmountScale,
        simSpellCostDelta,
        simSpellFirst,
        simSpellStep,
        simSpellTally,
        simSteadyEndsRerolls,
        simWindupReact,
        simWindupShown;
import 'package:narrative_data_app/data/tower/tower_floors.dart'
    show towerTopHealthScale, towerUpperDamageScale;
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_gentle_start.dart';
import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentDepthScale;
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_grudges.dart'
    show towerHunterKills;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart'
    show towerCoinSinkOverride;
import 'package:narrative_data_app/data/tower/tower_early.dart';
import 'package:narrative_data_app/data/tower/tower_pace.dart';
import 'package:narrative_data_app/data/tower/tower_presence.dart'
    show towerPresenceOverride;
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart'
    show towerRiskyGambleOverride;
import 'package:narrative_data_app/data/tower/tower_rewards.dart'
    show towerSecondHalfChance, towerSecondHalfOverride;
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart'
    show towerFuseBothFacesOverride, towerFuseSureOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_ladder.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_sweep.dart';
import 'support/tower_data.dart';

void main() {
  final out = Platform.environment['TOWER_SWEEP_OUT'];
  final career = Platform.environment['TOWER_CAREER_OUT'];
  if ((out == null || out.isEmpty) && (career == null || career.isEmpty)) {
    test('the Tower sweep runs only with TOWER_SWEEP_OUT', () {});
    return;
  }
  // TOWER_SWEEP_POUCH: live (the app's switches), on (clan pouches and the
  // loot's), clans (the clans' only), off (rules 6's tables).
  switch (sweepEnv('TOWER_SWEEP_POUCH', 'live')) {
    case 'on':
      towerPouchOverride = true;
      towerLootPouchOverride = true;
    case 'clans':
      towerPouchOverride = true;
      towerLootPouchOverride = false;
    case 'off':
      towerPouchOverride = false;
  }
  // TOWER_SWEEP_GEAR=off: the loot table without its Gear pouch; TOWER_SWEEP_
  // FORCE=<gear|supplies|purse|gamble|clan id|never_gear>: that pouch is
  // opened whenever it is dealt.
  if (sweepEnv('TOWER_SWEEP_GEAR', 'live') == 'off') {
    towerGearPouchOverride = false;
  }
  sweepPouchChoice = sweepPouchForce(sweepEnv('TOWER_SWEEP_FORCE', ''));
  // TOWER_SWEEP_WEATHER=on: rules 13 with its switch forced on (the floors'
  // sky plays in the fights); live (default): the app's rules.
  final weather = sweepEnv('TOWER_SWEEP_WEATHER', 'live') == 'on';
  if (weather) towerWeatherOverride = true;
  // TOWER_SWEEP_WEATHER=off: the live rules without the floors' weather
  // (the mechanics report's control).
  if (sweepEnv('TOWER_SWEEP_WEATHER', 'live') == 'off') {
    towerWeatherOverride = false;
  }
  // TOWER_SWEEP_DOORS=on: rules 12 with the doors forced on (with WEATHER=on
  // too: rules 13, both).
  // TOWER_SWEEP_COINSINK=on: the coin sink (towerCoinSinkOn).
  if (sweepEnv('TOWER_SWEEP_COINSINK', 'live') == 'on') {
    towerCoinSinkOverride = true;
  }
  // TOWER_SWEEP_PACE=mana,die,stat,wardens (any of them): the builds-and-pace
  // trials (tower_pace.dart), each forced on.
  final pace = sweepEnv('TOWER_SWEEP_PACE', '').split(',');
  if (pace.contains('mana')) towerMageManaOverride = true;
  if (pace.contains('die')) towerEarlyDieOverride = true;
  if (pace.contains('stat')) towerOneStatCardOverride = true;
  if (pace.contains('wardens')) towerShortWardensOverride = true;
  // TOWER_SWEEP_EARLY=embers,merchant: Heat and coins earlier
  // (tower_early.dart), each forced on.
  final early = sweepEnv('TOWER_SWEEP_EARLY', '').split(',');
  if (early.contains('embers')) towerEarlyEmbersOverride = true;
  if (early.contains('merchant')) towerCheapMerchantOverride = true;
  // TOWER_SWEEP_FRESH=bargains,doors: fresher doors and Bargains
  // (tower_fresh.dart), each forced on.
  // TOWER_SWEEP_DEFAULTS=v161: the climb as v2.10.161 played it, before the
  // user's "all recommended" (v2.10.162): the six new-player trials, the
  // blow cap and calling mastery forced off.
  if (sweepEnv('TOWER_SWEEP_DEFAULTS', 'live') == 'v161') {
    towerMageManaOverride = false;
    towerEarlyDieOverride = false;
    towerOneStatCardOverride = false;
    towerShortWardensOverride = false;
    towerEarlyEmbersOverride = false;
    towerCheapMerchantOverride = false;
    towerBlowCapOverride = false;
    towerMasteryOverride = false;
  }
  // TOWER_SWEEP_SKILLFACE=on: a new skill on a chosen face
  // (tower_skill_face.dart), the bot's face for each.
  if (sweepEnv('TOWER_SWEEP_SKILLFACE', 'live') == 'on') {
    towerSkillFaceOverride = true;
  }
  // TOWER_SWEEP_BASIC=on: the basic faces as skills
  // (tower_basic_skills.dart), rank-ups raising them.
  if (sweepEnv('TOWER_SWEEP_BASIC', 'live') == 'on') {
    basicSkillsOverride = true;
  }
  // off (SKILLFACE, BASIC): the mechanics report's controls.
  if (sweepEnv('TOWER_SWEEP_SKILLFACE', 'live') == 'off') {
    towerSkillFaceOverride = false;
  }
  if (sweepEnv('TOWER_SWEEP_BASIC', 'live') == 'off') {
    basicSkillsOverride = false;
  }
  // TOWER_SWEEP_BURN=on: a hero's Fire hit sets a Burn (status_effect.dart).
  if (sweepEnv('TOWER_SWEEP_BURN', 'live') == 'on') {
    burnOverride = true;
  }
  // TOWER_SWEEP_BURN_SKY=on: the sky's Fire factor on a Burn's tick.
  if (sweepEnv('TOWER_SWEEP_BURN_SKY', 'live') == 'on') {
    burnSkyOverride = true;
  }
  // TOWER_SWEEP_CHILL=on, TOWER_SWEEP_SHOCK=on, TOWER_SWEEP_FOECRIT=on: Ice
  // and Electricity stack (element_stacks.dart), the foes strike critical.
  if (sweepEnv('TOWER_SWEEP_CHILL', 'live') == 'on') chillOverride = true;
  if (sweepEnv('TOWER_SWEEP_SHOCK', 'live') == 'on') shockOverride = true;
  if (sweepEnv('TOWER_SWEEP_FOECRIT', 'live') == 'on') foeCritOverride = true;
  // TOWER_SWEEP_BURN_FOES=off: Burn on for the party's blows only (a
  // foe's Fire does not burn the hero).
  if (sweepEnv('TOWER_SWEEP_BURN_FOES', 'live') == 'off') {
    burnFoesOverride = false;
  }
  // TOWER_SWEEP_BURN_TRADES=off: Burn on without the skills that trade
  // their hit for it (Pyre Heart, Ember Coal, Scorched Hymn).
  if (sweepEnv('TOWER_SWEEP_BURN_TRADES', 'live') == 'off') {
    burnTradesOverride = false;
  }
  // TOWER_SWEEP_SPELLFIRST=1: the player casts every spell the mana pays
  // for each round, the die after (sim_spell_cast.dart's simSpellFirst).
  if (sweepEnv('TOWER_SWEEP_SPELLFIRST', '') == '1') simSpellFirst = true;
  // TOWER_SWEEP_SPELL_STEP=1: each spell after the first in a round costs
  // that much more per spell already cast. TOWER_SWEEP_SPELL_COST=id:+n and
  // TOWER_SWEEP_SPELL_SCALE=id:x (comma-separated) change one spell.
  // TOWER_SWEEP_UPPER=1.08,1.08: the foes' damage from floor 11 and their
  // health from floor 21 (tower_floors.dart).
  final upper = sweepEnv('TOWER_SWEEP_UPPER', '');
  if (upper.isNotEmpty) {
    final parts = upper.split(',');
    towerUpperDamageScale = double.parse(parts[0]);
    towerTopHealthScale = double.parse(parts[1]);
  }
  simSpellStep = int.parse(sweepEnv('TOWER_SWEEP_SPELL_STEP', '0'));
  for (final part in sweepEnv('TOWER_SWEEP_SPELL_COST', '').split(',')) {
    if (!part.contains(':')) continue;
    final kv = part.split(':');
    simSpellCostDelta[kv[0]] = int.parse(kv[1]);
  }
  for (final part in sweepEnv('TOWER_SWEEP_SPELL_SCALE', '').split(',')) {
    if (!part.contains(':')) continue;
    final kv = part.split(':');
    simSpellAmountScale[kv[0]] = double.parse(kv[1]);
  }
  // The complexity ladder's trial (tower_ladder.dart, docs/proposals/
  // tower-complexity-by-floor.md): TOWER_SWEEP_LADDER_FLOORS=system:floor,...;
  // _CARVER=1|2; _INKER=1; _SCATTER=floor; _KINDLE=fire;
  // _STARTERS=calling.id:floor,...; _RIME=name:floor,...; _BASTION=name:floor,...
  Map<String, int> ladderMap(String key) => {
        for (final kv in sweepEnv(key, '').split(','))
          if (kv.contains(':'))
            kv.split(':').first: int.parse(kv.split(':').last),
      };
  final ladderFloors = ladderMap('TOWER_SWEEP_LADDER_FLOORS');
  if (ladderFloors.isNotEmpty) towerLadderFloorsOverride = ladderFloors;
  final ladderCarver = int.tryParse(sweepEnv('TOWER_SWEEP_LADDER_CARVER', ''));
  if (ladderCarver != null) towerLadderCarverRerollOverride = ladderCarver;
  if (sweepEnv('TOWER_SWEEP_LADDER_INKER', '') == '1') {
    towerLadderInkerConfirmOverride = true;
  }
  final ladderScatter =
      int.tryParse(sweepEnv('TOWER_SWEEP_LADDER_SCATTER', ''));
  if (ladderScatter != null) towerLadderScatterFromOverride = ladderScatter;
  final ladderKindle = int.tryParse(sweepEnv('TOWER_SWEEP_LADDER_KINDLE', ''));
  if (ladderKindle != null) towerLadderKindleSpellOverride = ladderKindle;
  final ladderStarters = ladderMap('TOWER_SWEEP_LADDER_STARTERS');
  if (ladderStarters.isNotEmpty) {
    final byCalling = <String, Map<String, int>>{};
    for (final e in ladderStarters.entries) {
      final parts = e.key.split('.');
      (byCalling[parts.first] ??= {})[parts.last] = e.value;
    }
    towerLadderStarterFloorsOverride = byCalling;
  }
  final ladderRime = ladderMap('TOWER_SWEEP_LADDER_RIME');
  if (ladderRime.isNotEmpty) towerLadderRimeFloorsOverride = ladderRime;
  final ladderBastion = ladderMap('TOWER_SWEEP_LADDER_BASTION');
  if (ladderBastion.isNotEmpty) {
    towerLadderBastionFloorsOverride = ladderBastion;
  }
  // TOWER_SWEEP_KEEN=loot|rarity: Keen Eye's part that plays (its trace).
  final keen = sweepEnv('TOWER_SWEEP_KEEN', '');
  if (keen.isNotEmpty) towerKeenEyePartOverride = keen;
  // TOWER_SWEEP_RARITY=kind:from-to: the rarity study's kind and floors.
  final rarity = sweepEnv('TOWER_SWEEP_RARITY', '');
  if (rarity.contains(':')) {
    sweepRarityKind = rarity.split(':').first;
    final band = rarity.split(':').last.split('-');
    sweepRarityFrom = int.parse(band.first);
    sweepRarityTo = int.parse(band.last);
  }
  // TOWER_SWEEP_FACES=common:3,uncommon:2,...: each rarity's face limit.
  final faces = sweepEnv('TOWER_SWEEP_FACES', '');
  if (faces.contains(':')) {
    skillRarityFaceLimitsOverride = {
      for (final kv in faces.split(','))
        kv.split(':').first: int.parse(kv.split(':').last),
    };
  }
  // TOWER_SWEEP_PLACE=F,A:0.5,B:1,C: the placement study's rules (F the
  // valuation fix; A the face's mark share; B the neighbour bonus; C the
  // second layer).
  for (final rule in sweepEnv('TOWER_SWEEP_PLACE', '').split(',')) {
    final [name, ...arg] = rule.split(':');
    switch (name) {
      case 'F':
        simPlainSkillValueOn = true;
      case 'A':
        faceMarkShare = double.parse(arg.first);
      case 'B':
        towerNeighbourBonus = int.parse(arg.first);
      case 'C':
        towerSecondLayerOn = true;
    }
  }
  // TOWER_SWEEP_QA=react,shown,packrest,steady: QA's ladder items (see
  // simWindupReact and the rest).
  for (final item in sweepEnv('TOWER_SWEEP_QA', '').split(',')) {
    switch (item) {
      case 'react':
        simWindupReact = true;
      case 'shown':
        simWindupShown = true;
      case 'packrest':
        simPackRestOn = true;
      case 'steady':
        simSteadyEndsRerolls = true;
      default:
        // packfrom:16, packhealth:1.2
        if (item.startsWith('packfrom:')) {
          simPackRestFrom = int.parse(item.substring(9));
        }
        if (item.startsWith('packhealth:')) {
          simPackHealth = double.parse(item.substring(11));
        }
    }
  }
  // TOWER_SWEEP_CLANTOP=1: the clan with the most standing always dealt.
  if (sweepEnv('TOWER_SWEEP_CLANTOP', '') == '1') {
    towerPouchTopAlwaysOverride = true;
  }
  // TOWER_SWEEP_FOESTEP=1.04: one foe step for every calling and floor.
  final foeStep = double.tryParse(sweepEnv('TOWER_SWEEP_FOESTEP', ''));
  if (foeStep != null) towerFoeStepOverride = foeStep;
  // TOWER_SWEEP_MERGE=half,both: the merge study's (a) the second half dealt
  // more often (TOWER_SWEEP_HALFCHANCE, 0.5) and (b) the merged skill on
  // both faces.
  final merge = sweepEnv('TOWER_SWEEP_MERGE', '').split(',');
  if (merge.contains('half')) {
    final partners = <String, Set<String>>{};
    final recipes =
        jsonDecode(File('assets/gamedata/skill_merges.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final r in recipes.values) {
      if (r is! Map) continue;
      final inputs = [
        for (final i in (r['inputSkillIDs'] as List?) ?? const []) '$i'
      ];
      for (final a in inputs) {
        for (final b in inputs) {
          if (a != b) (partners[a] ??= {}).add(b);
        }
      }
    }
    towerSecondHalfOverride = partners;
    towerSecondHalfChance =
        double.tryParse(sweepEnv('TOWER_SWEEP_HALFCHANCE', '')) ?? 0.5;
  }
  if (merge.contains('both')) towerFuseBothFacesOverride = true;
  // TOWER_SWEEP_COMPANION_DMG=x: the fighter's strikes at x of its damage.
  final compDmg = double.tryParse(sweepEnv('TOWER_SWEEP_COMPANION_DMG', ''));
  if (compDmg != null) towerLadderCompanionDamageScale = compDmg;
  // TOWER_SWEEP_KEEPDIE=cleric,ranger: those callings keep their die.
  final keepDie = sweepEnv('TOWER_SWEEP_KEEPDIE', '');
  if (keepDie.isNotEmpty) towerBotKeepDieCallings = keepDie.split(',').toSet();
  // TOWER_SWEEP_FOURTH=1: the four fourth clans (section 5's final picks).
  if (sweepEnv('TOWER_SWEEP_FOURTH', '') == '1') {
    towerFourthClanOverride = const {
      'dwarf:warrior': 'crows',
      'elf:rogue': 'vigil',
      'human:cleric': 'crows',
      'human:mage': 'mire',
    };
  }
  // TOWER_SWEEP_OATHONLY=x: gifts count x times towards the oath only.
  final oathOnly = double.tryParse(sweepEnv('TOWER_SWEEP_OATHONLY', ''));
  if (oathOnly != null) towerOathPaceFactor = oathOnly;
  // TOWER_SWEEP_OATHPACE=x: the standing a gift gives (towerPouchOathPace).
  final oathPace = double.tryParse(sweepEnv('TOWER_SWEEP_OATHPACE', ''));
  if (oathPace != null) towerPouchOathPaceOverride = oathPace;
  // TOWER_SWEEP_OATHSTEP=n: the standing an oath needs (the clans study).
  final oathStep = int.tryParse(sweepEnv('TOWER_SWEEP_OATHSTEP', ''));
  if (oathStep != null) towerOathStep = oathStep;
  // TOWER_SWEEP_FUSE=sure: the merge-card test (towerFuseSureOverride).
  if (sweepEnv('TOWER_SWEEP_FUSE', '') == 'sure') towerFuseSureOverride = true;
  // TOWER_SWEEP_FACEPICK=random|worst|lowplain: the placement study's face
  // pick (random among the faces offered; the one the bot rates lowest; the
  // bot's, but a plain face of value 1-2 first when one is free).
  final facePick = sweepEnv('TOWER_SWEEP_FACEPICK', '');
  if (facePick.isNotEmpty) {
    towerFacePickOverride = (run, hero, skillId, data) {
      final faces = hero.diceFaces;
      final offered = towerSkillFaceIndexes(
          faces, hero.diceSkillAssignments, skillId, data.skills);
      if (offered.isEmpty) return null;
      switch (facePick) {
        case 'random':
          final r = Random(run.seed * 7919 + run.floor * 31 + skillId.hashCode);
          return offered[r.nextInt(offered.length)];
        case 'worst':
          final base = simDieValue(
              faces, hero.diceSkillAssignments, data.skills,
              damage: hero.baseDamage, caster: hero.knownSpells.isNotEmpty);
          int? worst;
          var worstGain = double.infinity;
          for (final i in offered) {
            final g = simDieValue(faces,
                    {...hero.diceSkillAssignments, '$i': skillId}, data.skills,
                    damage: hero.baseDamage,
                    caster: hero.knownSpells.isNotEmpty) -
                base;
            if (g < worstGain) {
              worst = i;
              worstGain = g;
            }
          }
          return worst;
        case 'lowplain':
          final bot = towerBotSkillFace(hero, skillId, data);
          if (bot >= 0 && isOpenSkillFace(faces[bot])) return bot;
          final plain = [
            for (final i in offered)
              if (isBasicFace(faces[i]) &&
                  (hero.diceSkillAssignments['$i'] ?? '').isEmpty &&
                  faces[i]['type'] != 'Mana' &&
                  ((faces[i]['value'] as num?) ?? 9) <= 2)
                i,
          ]..sort((a, b) => ((faces[a]['value'] as num?) ?? 0)
              .compareTo((faces[b]['value'] as num?) ?? 0));
          return plain.isEmpty ? bot : plain.first;
      }
      return null;
    };
  }
  // TOWER_SWEEP_PLACETRACE=path: each placement, the faces and the gain the
  // bot rates for each face offered.
  final placeTrace = sweepEnv('TOWER_SWEEP_PLACETRACE', '');
  if (placeTrace.isNotEmpty) {
    final traceSink = File(placeTrace)..writeAsStringSync('');
    towerPlacementTrace = (run, hero, skillId, pick, data) {
      final faces = hero.diceFaces;
      final caster = hero.knownSpells.isNotEmpty;
      final base = simDieValue(faces, hero.diceSkillAssignments, data.skills,
          damage: hero.baseDamage, caster: caster);
      final offered = towerSkillFaceIndexes(
          faces, hero.diceSkillAssignments, skillId, data.skills);
      traceSink.writeAsStringSync(
          '${jsonEncode({
                'seed': run.seed,
                'calling': hero.professionId,
                'floor': run.floor,
                'skill': skillId,
                'die': hero.diceId,
                'faces': [
                  for (var i = 0; i < faces.length; i++)
                    '${faces[i]['type']}${faces[i]['value'] ?? ''}'
                        '${(hero.diceSkillAssignments['$i'] ?? faces[i]['linkedSkillID'] ?? '').toString().isEmpty ? '' : ':${hero.diceSkillAssignments['$i'] ?? faces[i]['linkedSkillID']}'}',
                ],
                'gain': {
                  for (final i in offered)
                    '$i': (simDieValue(
                                faces,
                                {...hero.diceSkillAssignments, '$i': skillId},
                                data.skills,
                                damage: hero.baseDamage,
                                caster: caster) -
                            base)
                        .toStringAsFixed(2),
                },
                'pick': pick,
              })}\n',
          mode: FileMode.append);
    };
  }
  // TOWER_SWEEP_PERKS=id,...: the perks every climb wears.
  final perks = sweepEnv('TOWER_SWEEP_PERKS', '');
  if (perks.isNotEmpty) sweepPerks = perks.split(',');
  // The companion trial (docs/proposals/tower-vs-roguelikes.md §9.3):
  // TOWER_SWEEP_COMPANION=floor, _PICK=seed|<id>, _STEP=foe health times.
  final companionFrom = int.tryParse(sweepEnv('TOWER_SWEEP_COMPANION', ''));
  if (companionFrom != null) {
    towerLadderCompanionFromOverride = companionFrom;
    towerLadderCompanionsOverride =
        jsonDecode(File('assets/gamedata/companions.json').readAsStringSync())
            as Map<String, dynamic>;
    final mode = sweepEnv('TOWER_SWEEP_COMPANION_MODE', '');
    if (mode.isNotEmpty) towerLadderCompanionModeOverride = mode;
    final pick = sweepEnv('TOWER_SWEEP_COMPANION_PICK', '');
    if (pick.isNotEmpty) towerLadderCompanionPickOverride = pick;
    final step = double.tryParse(sweepEnv('TOWER_SWEEP_COMPANION_STEP', ''));
    if (step != null) towerLadderCompanionStepOverride = step;
  }
  // TOWER_SWEEP_KSPELL=n: the fire a Kindler's spell adds (v2.10.427);
  // TOWER_SWEEP_KWANT=n: the spells the bot wants for a Kindler.
  final kSpell = int.tryParse(sweepEnv('TOWER_SWEEP_KSPELL', ''));
  if (kSpell != null) kindlerSpellKindleOverride = kSpell;
  final kScale = double.tryParse(sweepEnv('TOWER_SWEEP_KSCALE', ''));
  if (kScale != null) towerR11ProfessionScaleOverride = {'cleric': kScale};
  if (sweepEnv('TOWER_SWEEP_OVERHEAL', '') == 'off') simKindlerOverheal = false;
  final kWant = int.tryParse(sweepEnv('TOWER_SWEEP_KWANT', ''));
  if (kWant != null) towerBotKindlerSpellsWantedOverride = kWant;
  // TOWER_SWEEP_ARMOUR=on: armour as a fight meter (armour_meter.dart),
  // with its fight styles.
  if (sweepEnv('TOWER_SWEEP_ARMOUR', 'live') == 'on') {
    armourMeterOverride = true;
  }
  // off: flat armour (the mechanics report's control).
  if (sweepEnv('TOWER_SWEEP_ARMOUR', 'live') == 'off') {
    armourMeterOverride = false;
  }
  // TOWER_SWEEP_ARMOUR_TUNE=fill,block,cap,flat,heal: the meter's numbers.
  final tune = sweepEnv('TOWER_SWEEP_ARMOUR_TUNE', '');
  if (tune.isNotEmpty) {
    final t = tune.split(',');
    armourMeterTuning = (
      fill: int.parse(t[0]),
      block: int.parse(t[1]),
      cap: double.parse(t[2]),
      flat: double.parse(t[3]),
      heal: double.parse(t[4]),
      mana: t.length > 5 ? double.parse(t[5]) : 0,
    );
  }
  // TOWER_SWEEP_DESCENT=on: every climb is a Green Descent (the bot's
  // playTowerRun(descent:), tower_descent.dart).
  if (sweepEnv('TOWER_SWEEP_DESCENT', 'live') == 'on') {
    towerBotDescentOverride = true;
  }
  // TOWER_SWEEP_DSCALE=12:0.8,6:0.9: the descent's strength by depth
  // (tower_descent.dart's descentDepthScale), for the curve's tries.
  final dscale = sweepEnv('TOWER_SWEEP_DSCALE', '');
  if (dscale.isNotEmpty) {
    descentDepthScale = {
      for (final pair in dscale.split(','))
        if (pair.split(':') case [final d, final f])
          int.parse(d): double.parse(f),
    };
  }
  // TOWER_SWEEP_FOEDICE=on: the foes' own dice decide their turns
  // (foe_real_dice.dart).
  // ...,aw=1.3,gh=50,hh=30: the Attack face's weight, the Defend and Heal
  // faces' health gates (foe_real_dice.dart).
  // TOWER_SWEEP_RARE=off|skills|dice|relics: the rare merchants (rules 23,
  // tower_rare_merchants.dart) none, or one at every chance merchant in his
  // band.
  final rare = sweepEnv('TOWER_SWEEP_RARE', 'live');
  if (rare != 'live') towerRareKeeperOverride = rare;
  final foeDice = sweepEnv('TOWER_SWEEP_FOEDICE', 'live').split(',');
  if (foeDice.first == 'on') foeRealDiceOverride = true;
  // off: the foes' move lists (the mechanics report's control).
  if (foeDice.first == 'off') foeRealDiceOverride = false;
  for (final part in foeDice.skip(1)) {
    final v = double.tryParse(part.substring(3));
    if (part.startsWith('aw=')) foeAttackFaceWeightOverride = v;
    if (part.startsWith('gh=')) foeGuardFaceHealthOverride = v;
    if (part.startsWith('hh=')) foeHealFaceHealthOverride = v;
    if (part.startsWith('ds=')) foeDieDamageScaleOverride = v;
  }
  // TOWER_SWEEP_CALMFIRST=on: the plain first fight and straight ambushes
  // (tower_calm_first.dart).
  if (sweepEnv('TOWER_SWEEP_CALMFIRST', 'live') == 'on') {
    towerCalmFirstOverride = true;
  }
  // TOWER_SWEEP_CLANSOPEN=on: the clans from the hero (tower_clans_open.dart).
  if (sweepEnv('TOWER_SWEEP_CLANSOPEN', 'live') == 'on') {
    towerClansOpenOverride = true;
  }
  // TOWER_SWEEP_CALLINGSOPEN=on: every calling open (tower_clans_open.dart).
  if (sweepEnv('TOWER_SWEEP_CALLINGSOPEN', 'live') == 'on') {
    towerCallingsOpenOverride = true;
  }
  // TOWER_SWEEP_DRAWER=on[,...]: the Drawer's core (drawer_core.dart) and
  // its levers: single / double, the Ash Well's multiplier on the pour;
  // nowis, the Wisdom bonus once, at confirm; nodisc / disc, the Ash
  // Well's spell discount (live: single, nodisc); wis, the Wisdom bonus in
  // the pour; starters, the three starters (brim, vein, hands: that one
  // alone; vein=N, brim=N their numbers); castfirst, the Drawer casts
  // before its die like the other callings; rime, the Rime orientation
  // (drawer_rime.dart; nofreeze, shatters, saves: its bot's ablations);
  // fish, the bot rerolls a Mana face once poured; fishall, every face
  // while the pool has room.
  // TOWER_SWEEP_CARVER=on[,...]: the Carver's core (carver_core.dart):
  // fish / fishall (the bot rerolls for Fury); stop / nostop (a blow the
  // meter stops whole feeds Fury, or not: the core's default is not);
  // thruonce / thruall (blows through feed Fury once a foes' turn, the
  // default, or once a blow); nothru (never); attack (only Attack faces
  // carve); starters, only=feet+price+edge; bastion, kit=all, kit=<skills>,
  // drop=<skills>, noarts (the Bastion trial kit).
  final carver = sweepEnv('TOWER_SWEEP_CARVER', 'live').split(',');
  if (carver.contains('on')) carverCoreOverride = true;
  // off: the warrior without the Carver (the mechanics report's control).
  if (carver.contains('off')) carverCoreOverride = false;
  if (carver.contains('fish')) simCarverFish = 1;
  if (carver.contains('fishall')) simCarverFish = 2;
  if (carver.contains('nostop')) carverStopFuryOverride = false;
  if (carver.contains('stop')) carverStopFuryOverride = true;
  if (carver.contains('nothru')) simCarverThroughFury = false;
  if (carver.contains('attack')) simCarverAttackOnly = true;
  if (carver.contains('starters')) carverStartersOverride = true;
  // bastion: the Bastion trial kit by floor; kit=all, the whole kit from
  // floor 1; noarts, the bot spends no Fury on the arts.
  if (carver.contains('bastion')) carverBastionOverride = true;
  if (carver.contains('kit=all')) {
    bastionKitOverride = BastionSkill.values.toSet();
  }
  if (carver.contains('noarts')) simBastionArts = false;
  if (carver.contains('thruonce')) carverThroughOnceOverride = true;
  if (carver.contains('thruall')) carverThroughOnceOverride = false;
  for (final part in carver) {
    // drop=unbroken+ram: the kit by floor without these skills.
    if (part.startsWith('drop=')) {
      final names = part.substring(5).split('+').toSet();
      bastionKitDrop = {
        for (final k in BastionSkill.values)
          if (names.contains(k.name)) k,
      };
    }
  }
  for (final part in carver) {
    // kit=towerFace+bastionSlam: only these skills, from floor 1.
    if (part.startsWith('kit=') && part != 'kit=all') {
      final names = part.substring(4).split('+').toSet();
      bastionKitOverride = {
        for (final k in BastionSkill.values)
          if (names.contains(k.name)) k,
      };
    }
  }
  for (final part in carver) {
    if (part.startsWith('only=')) {
      carverStartersOnly = part.substring(5).split('+').toSet();
    }
  }
  // TOWER_SWEEP_INKER=on[,fish]: the rogue's Inker (the shadow).
  final inkerSw = sweepEnv('TOWER_SWEEP_INKER', 'live').split(',');
  if (inkerSw.contains('shadow')) simInkerOn = true;
  // on: the Inker as it is built (inker_core.dart's live numbers).
  if (inkerSw.contains('on')) inkerCoreOverride = true;
  if (inkerSw.contains('off')) inkerCoreOverride = false;
  if (inkerSw.contains('fish')) simInkerFish = 1;
  if (inkerSw.contains('fishall')) simInkerFish = 2;
  for (final part in inkerSw) {
    if (part.startsWith('vp=')) {
      simInkerVenomPower = int.parse(part.substring(3));
    }
    if (part.startsWith('venom=')) {
      simInkerVenomFloor = int.parse(part.substring(6));
    }
    if (part.startsWith('sly=')) {
      simInkerSlyFloor = int.parse(part.substring(4));
    }
    if (part.startsWith('open=')) {
      simInkerOpen = int.parse(part.substring(5));
    }
    if (part.startsWith('lb=')) {
      simInkerLowBlow = int.parse(part.substring(3));
    }
    if (part.startsWith('st=')) {
      simInkerStarters = part.substring(3).split('+').toSet();
    }
    if (part.startsWith('edge=')) {
      simInkerEdgeTop = int.parse(part.substring(5));
    }
    if (part.startsWith('sharp=')) {
      simInkerSharpen = int.parse(part.substring(6));
    }
  }
  // TOWER_SWEEP_KINDLE=N: the cleric's Kindle (N fire a kindling face).
  final kindleSw = sweepEnv('TOWER_SWEEP_KINDLE', '0').split(',');
  // on: the Kindler as it is built (kindler_core.dart's live numbers).
  if (kindleSw.first == 'on') kindlerCoreOverride = true;
  if (kindleSw.first == 'off') kindlerCoreOverride = false;
  simKindle = int.tryParse(kindleSw.first) ?? 0;
  for (final part in kindleSw.skip(1)) {
    if (part.startsWith('st=')) {
      simKindleStarters = part.substring(3).split('+').toSet();
    }
    if (part.startsWith('hb=')) {
      simKindleHealBurn = double.parse(part.substring(3));
    }
    if (part.startsWith('burn=')) {
      simKindleBurn = double.parse(part.substring(5));
    }
  }
  // TOWER_SWEEP_AIM=N[,x=2.0][,nobust]: the ranger's Aim (the Tracker).
  final aimSw = sweepEnv('TOWER_SWEEP_AIM', '0').split(',');
  // on: the Tracker as it is built (tracker_core.dart's live numbers).
  if (aimSw.first == 'on') trackerCoreOverride = true;
  if (aimSw.first == 'off') trackerCoreOverride = false;
  simAimTop = int.tryParse(aimSw.first) ?? 0;
  for (final part in aimSw.skip(1)) {
    if (part.startsWith('x=')) simAimMult = double.parse(part.substring(2));
    if (part == 'nobust') simAimBust = false;
    if (part.startsWith('st=')) {
      simAimStarters = part.substring(3).split('+').toSet();
    }
  }
  // TOWER_SWEEP_STARTERS_FLOOR=on: the starters unlock by floor.
  if (sweepEnv('TOWER_SWEEP_STARTERS_FLOOR', '') == 'on') {
    startersByFloorOverride = true;
  }
  final drawer = sweepEnv('TOWER_SWEEP_DRAWER', 'live').split(',');
  if (drawer.contains('on')) drawerCoreOverride = true;
  if (drawer.contains('off')) drawerCoreOverride = false;
  if (drawer.contains('single')) drawerAshWellOverride = 1;
  if (drawer.contains('nowis')) drawerPourWisdomOverride = false;
  if (drawer.contains('wis')) drawerPourWisdomOverride = true;
  if (drawer.contains('nodisc')) drawerAshWellDiscountOverride = false;
  if (drawer.contains('double')) drawerAshWellOverride = 2;
  if (drawer.contains('disc')) drawerAshWellDiscountOverride = true;
  if (drawer.contains('starters')) drawerStartersOverride = true;
  if (drawer.contains('fish')) simDrawerFish = 1;
  if (drawer.contains('fishall')) simDrawerFish = 2;
  if (drawer.contains('rime')) drawerRimeOverride = true;
  if (drawer.contains('nofreeze')) simRimeFreezes = false;
  if (drawer.contains('shatters')) rimeIceHoldsOverride = false;
  if (drawer.contains('saves')) simRimeSaves = true;
  if (drawer.contains('thaws')) rimeChillHoldsOverride = false;
  for (final part in drawer) {
    if (part == 'one') rimeLandingChillsAllOverride = false;
    if (part.startsWith('trigger=')) {
      rimeTriggerOverride = part.substring(8);
    }
    if (part.startsWith('window=')) {
      rimeLandingWindowOverride = int.parse(part.substring(7));
    }
  }
  if (drawer.contains('lock')) simRimeLine = 'lock';
  if (drawer.contains('shatter')) simRimeLine = 'shatter';
  if (drawer.contains('spend')) simRimeSpendDown = true;
  if (drawer.contains('build')) simRimeBuilds = true;
  if (drawer.contains('exact2')) rimeExactChillOverride = 2;
  if (drawer.contains('brittle3')) rimeBrittleShareOverride = 0.3;
  if (drawer.contains('castfirst')) simDrawerCastsAfter = false;
  for (final part in drawer) {
    if (part.startsWith('vein=')) {
      drawerVeinHealthOverride = int.parse(part.substring(5));
    }
    if (part.startsWith('brim=')) {
      drawerBrimWidthOverride = int.parse(part.substring(5));
    }
  }
  for (final id in ['brim', 'vein', 'hands']) {
    if (drawer.contains(id)) {
      drawerStartersOverride = true;
      (drawerStartersOnly ??= {}).add(id);
    }
  }
  final fresh = sweepEnv('TOWER_SWEEP_FRESH', '').split(',');
  // TOWER_SWEEP_MASTERY=max: calling mastery on (tower_mastery.dart), every
  // calling at rank 5 (its sidegrade die in the bag, the bot rolling the
  // die it values most).
  final masteryMax = sweepEnv('TOWER_SWEEP_MASTERY', 'none') == 'max';
  if (masteryMax) towerMasteryOverride = true;
  // TOWER_SWEEP_CLANRANK=max: clan rank on (tower_clan_rank.dart), every
  // clan at rank 5, each climb starting sworn to one of its open clans
  // (rank 4; the seed's).
  final clanMax = sweepEnv('TOWER_SWEEP_CLANRANK', 'none') == 'max';
  // TOWER_SWEEP_CLANRANK=on: clan rank on, as a fresh player has it.
  if (clanMax || sweepEnv('TOWER_SWEEP_CLANRANK', 'none') == 'on') {
    towerClanRankOverride = true;
  }
  if (fresh.contains('bargains')) towerFreshBargainsOverride = true;
  if (fresh.contains('doors')) towerFreshDoorsOverride = true;
  // ... or off (the trials as v2.10.150 had them: nobargains, nodoors).
  if (fresh.contains('nobargains')) towerFreshBargainsOverride = false;
  if (fresh.contains('nodoors')) towerFreshDoorsOverride = false;
  // TOWER_SWEEP_PRESENCE=on: Presence (towerPresenceOn).
  if (sweepEnv('TOWER_SWEEP_PRESENCE', 'live') == 'on') {
    towerPresenceOverride = true;
  }
  // TOWER_SWEEP_GAMBLE=risky: the riskier gamble (towerRiskyGambleOn).
  if (sweepEnv('TOWER_SWEEP_GAMBLE', 'live') == 'risky') {
    towerRiskyGambleOverride = true;
  }
  final doors = sweepEnv('TOWER_SWEEP_DOORS', 'live') == 'on';
  final sweepRules = int.tryParse(sweepEnv('TOWER_SWEEP_RULES', ''));
  if (doors) towerDoorsOverride = true;
  final data = towerDataFromAssets();
  // TOWER_SWEEP_BOOST=epic:2.0,legendary:1.75: those rarities' skills hit and
  // heal that many times harder (damageMultiplier, healAmount).
  final boost = sweepEnv('TOWER_SWEEP_BOOST', '');
  if (boost.contains(':')) {
    final by = {
      for (final kv in boost.split(','))
        kv.split(':').first: double.parse(kv.split(':').last),
    };
    for (final row in data.skills.values) {
      if (row is! Map) continue;
      final f = by[skillRarity(row.cast<String, dynamic>()).name];
      if (f == null) continue;
      final m = (row['damageMultiplier'] as num?)?.toDouble() ?? 0;
      if (m > 0) row['damageMultiplier'] = m * f;
      final h = (row['healAmount'] as num?)?.toInt() ?? 0;
      if (h > 0) row['healAmount'] = (h * f).round();
    }
  }
  // TOWER_SWEEP_SKILLSET=id.field=value;...: one skill's field set (a number,
  // or '' for none): the trim trials.
  for (final set in sweepEnv('TOWER_SWEEP_SKILLSET', '').split(';')) {
    if (!set.contains('=')) continue;
    final [path, value] = set.split('=');
    final [id, field] = path.split('.');
    final row = data.skills[id];
    if (row is Map) row[field] = num.tryParse(value) ?? value;
  }
  // TOWER_SWEEP_NOSTEADY=towerface,cinder_die,...: those faces a plain face
  // worth 1 more instead of Steady (2.10.439 and 2.10.442 in the sim).
  for (final id in sweepEnv('TOWER_SWEEP_NOSTEADY', '').split(',')) {
    if (id == 'towerface') bastionTowerFacePlainOverride = true;
    final die = data.dice[id];
    if (die is! Map) continue;
    for (final f in (die['faces'] as List?) ?? const []) {
      if (f is! Map) continue;
      final kw = [for (final k in (f['keywords'] as List?) ?? const []) '$k'];
      if (!kw.remove('steady')) continue;
      f['keywords'] = kw;
      f['value'] = ((f['value'] as num?) ?? 0) + 1;
    }
  }
  if (career != null && career.isNotEmpty) _careers(career, data);
  if (out == null || out.isEmpty) return;
  final first = int.parse(sweepEnv('TOWER_SWEEP_FIRST', '1'));
  final count = int.parse(sweepEnv('TOWER_SWEEP_COUNT', '100'));
  final heats =
      sweepEnv('TOWER_SWEEP_HEATS', '0,1,2,3').split(',').map(int.parse);
  final policies = sweepEnv('TOWER_SWEEP_POLICIES',
          'greedy,random,first,last,refuse,die,spell,gamble')
      .split(',');
  final unlocksSet = sweepEnv('TOWER_SWEEP_UNLOCKS', 'none,all').split(',');
  final cross = sweepEnv('TOWER_SWEEP_CROSS', '') == '1';
  final veteran = sweepEnv('TOWER_SWEEP_VETERAN', '') == '1';
  final resumeEvery = int.parse(sweepEnv('TOWER_SWEEP_RESUME', '8'));
  test('the Tower sweep', () {
    final sink = File(out)..createSync(recursive: true);
    final lines = StringBuffer();
    var runs = 0;
    for (var seed = first; seed < first + count; seed++) {
      for (final heat in heats) {
        for (final policy in policies) {
          for (final unlocks in unlocksSet) {
            // 'first3': the first three unlocks a player buys, cheapest
            // first (the careers' order); 'only:a+b': exactly those.
            final base = unlocks == 'all'
                ? towerAllUnlocked
                : unlocks.startsWith('first')
                    ? TowerProgress(unlocked: {
                        for (final u in ([...towerUnlocks]
                              ..sort((a, b) => a.cost.compareTo(b.cost)))
                            .take(int.parse(unlocks.substring(5))))
                          u.id,
                      })
                    : unlocks.startsWith('only:')
                        ? TowerProgress(
                            unlocked: unlocks.substring(5).split('+').toSet())
                        : const TowerProgress();
            final mastered = masteryMax
                ? base.copyWith(mastery: {
                    for (final c in base.professions) c: towerMasteryRanks.last,
                  })
                : base;
            final ranked = clanMax
                ? mastered.copyWith(favour: {
                    for (final c in towerClans) c: towerClanRanks.last,
                  })
                : mastered;
            // TOWER_SWEEP_VETERAN=1: a seasoned player, a foe slain often
            // enough that every climb has a hunter's reason for a rival
            // (tower_grudges.dart, rules 22).
            final progress = veteran
                ? ranked.copyWith(kills: {'veteran': towerHunterKills})
                : ranked;
            final pool = progress.clans.toList()..sort();
            final sworn = clanMax ? pool[seed % pool.length] : null;
            // The callings open (with TOWER_SWEEP_CALLINGSOPEN=on, all).
            final callings =
                towerOpenCallingsFor(progress, data.professions.keys).toList()
                  ..sort();
            // TOWER_SWEEP_CALLINGS=warrior,mage: only those callings.
            final only = sweepEnv('TOWER_SWEEP_CALLINGS', '');
            if (only.isNotEmpty) {
              callings.retainWhere(only.split(',').contains);
            }
            // TOWER_SWEEP_CROSS=1: every calling plays every seed (the same
            // seeds, so the callings are compared on equal ground); else one
            // calling a seed (seed % callings), a cheaper sweep whose
            // per-calling cells are each a different slice of the seeds.
            for (final calling
                in cross ? callings : [callings[seed % callings.length]]) {
              simSpellTally.clear();
              final climb = sweepClimb(seed, heat, policy, unlocks, progress,
                  calling, data, resumeEvery > 0 && seed % resumeEvery == 0,
                  clanId: sworn,
                  // TOWER_SWEEP_RULES=17: the climbs on those rules (a
                  // rules change measured against the one before).
                  rules: sweepRules ??
                      (weather
                          ? towerWeatherRules
                          : doors
                              ? towerDoorRules
                              : null));
              lines.writeln(jsonEncode({
                ...climb,
                'spells': {...simSpellTally}
              }));
              runs++;
            }
          }
        }
      }
      if (lines.length > 1 << 20) {
        sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
        lines.clear();
      }
    }
    sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
    // ignore: avoid_print
    print('SWEEP $runs climbs');
    // ignore: avoid_print
    if (simDrawerTally.isNotEmpty) print('DRAWER $simDrawerTally');
    // ignore: avoid_print
    if (simCarverCount.isNotEmpty) print('CARVER $simCarverCount');
    // ignore: avoid_print
    if (simInkerCount.isNotEmpty) print('INKER $simInkerCount');
    // ignore: avoid_print
    if (simAimCount.isNotEmpty) print('AIM $simAimCount');
    // ignore: avoid_print
    if (simKindleCount.isNotEmpty) print('KINDLE $simKindleCount');
  }, timeout: const Timeout(Duration(minutes: 55)));
}

void _careers(String out, TowerData data) {
  final players = int.parse(sweepEnv('TOWER_CAREERS', '60'));
  final maxClimbs = int.parse(sweepEnv('TOWER_CAREER_CLIMBS', '150'));
  test('the Tower careers', () {
    final rows = <Map<String, dynamic>>[];
    for (final climbHeat in [false, true]) {
      for (var p = 1; p <= players; p++) {
        var progress = const TowerProgress();
        var spent = 0;
        int? firstUnlock, treeFull, shop, firstWin;
        final paid = <int>[];
        for (var c = 1; c <= maxClimbs && shop == null; c++) {
          final heat = climbHeat ? progress.heatOpen : 0;
          final run = playTowerRun(
              seed: p * 1000 + c,
              data: data,
              progress: progress,
              events: towerEventsLive,
              rules: towerRulesLive,
              heat: heat);
          final before = progress.marks;
          progress = progress.afterRun(run);
          paid.add(progress.marks - before);
          if (run.status == TowerStatus.won) firstWin ??= c;
          // Buy: unlocks (cheapest first), then perks, then trims.
          bool bought;
          do {
            bought = false;
            final options = [
              for (final u in towerUnlocks)
                if (progress.canBuy(u.id)) u
            ]..sort((a, b) => a.cost.compareTo(b.cost));
            if (options.isNotEmpty) {
              spent += progress.unlockCost(options.first);
              progress = progress.buy(options.first.id);
              bought = true;
            } else if (progress.treeFull) {
              for (final perk in towerPerks) {
                if (progress.canBuyPerk(perk.id)) {
                  progress = progress.buyPerk(perk.id);
                  spent += perk.cost;
                  bought = true;
                  break;
                }
              }
              if (!bought) {
                for (final trim in towerTrims) {
                  if (progress.canBuyTrim(trim.id)) {
                    progress = progress.buyTrim(trim.id);
                    spent += trim.cost;
                    bought = true;
                    break;
                  }
                }
              }
            }
          } while (bought);
          if (progress.unlocked.isNotEmpty) firstUnlock ??= c;
          if (progress.treeFull) treeFull ??= c;
          if (progress.treeFull &&
              progress.perks.length == towerPerks.length &&
              progress.trims.length == towerTrims.length) {
            shop = c;
          }
        }
        rows.add({
          'player': p,
          'climbHeat': climbHeat,
          'firstUnlock': firstUnlock,
          'treeFull': treeFull,
          'shop': shop,
          'firstWin': firstWin,
          'spent': spent,
          'avgMarks':
              paid.isEmpty ? 0 : paid.reduce((a, b) => a + b) / paid.length,
          'heatWon': progress.heatWon,
          'climbs': paid.length,
        });
      }
    }
    File(out)
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(rows));
  }, timeout: const Timeout(Duration(minutes: 55)));
}
