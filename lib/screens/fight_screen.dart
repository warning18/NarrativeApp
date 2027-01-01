import 'dart:async';
import '../widgets/overlay_place.dart';
import '../widgets/goblin_bench_layer.dart';
import '../widgets/goblin_blow_clips.dart';
import '../widgets/goblin_machine_bench.dart';
import '../data/tower/tower_oath_terms.dart'
    show
        TowerOath,
        descentOathGrowDepths,
        oathMirePoisonAfter,
        oathMirePoisonTurns,
        towerOathGrowFloors,
        towerOathOf;
import 'tower/tower_oath_card.dart' show towerOathColour;
import '../data/tower/tower_oath_live.dart' show TowerOathLive, TowerOathTally;
import '../widgets/tap_notice.dart'
    show afterNextTap, noticeStay, onNextTap, showTapSnackBar;
import 'tower/tower_discovery.dart' show towerDiscoveryProvider, towerShows;
import 'dart:ui' as ui;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../combat/armour_meter.dart';
import '../combat/carver_bastion.dart';
import '../combat/carver_core.dart';
import '../combat/inker_core.dart';
import '../combat/kindler_core.dart';
import '../combat/starters_by_floor.dart'
    show
        starterOpen,
        starterOrder,
        starterSecondFloor,
        starterThirdFloor,
        starterTowerFloor;
import '../combat/tracker_core.dart';
import '../combat/people_core.dart';
import '../combat/drawer_core.dart';
import '../combat/drawer_rime.dart';
import '../combat/foe_die.dart';
import '../combat/foe_real_dice.dart';
import '../combat/battlefield_condition.dart';
import '../combat/field_anomaly.dart';
import '../combat/hero_combat_odds.dart';
import '../combat/fight_ground_rule.dart';
import '../data/chapter_goals.dart';
import '../data/hunter_mercy.dart';
import '../data/place_traits.dart';
import '../data/climate.dart' show WeatherKind;
import '../providers/fight_events_provider.dart';
import '../providers/new_things_provider.dart';
import '../providers/fight_snapshot_provider.dart';
import '../providers/fight_random_provider.dart';
import '../providers/geography_provider.dart';
import '../widgets/chapter_goals_card.dart' show ChapterGoalSetupLine, GoalTick;
import '../widgets/fit_title.dart';
import '../theme/fight_pace.dart';
import '../widgets/core_bars.dart';
import '../widgets/empty_face.dart';
import '../widgets/core_pop.dart';
import '../widgets/boss_ribbon.dart';
import '../widgets/fury_meter.dart';
import '../widgets/payoff_flare.dart';
import '../widgets/rime_passives.dart';
import '../widgets/pool_meter.dart';
import '../widgets/spells_panel.dart';
import '../widgets/anomaly_atmosphere.dart';
import '../widgets/fight_backdrop.dart';
import '../widgets/tower_brutal_plates.dart';
import '../widgets/fight_plates.dart'
    show FightPlateImages, FightPlateOverride, fightPlateAsset;
import '../widgets/side_view/side_view.dart' show SideLayer, SideViewScene;
import '../widgets/fight_board.dart';
import '../widgets/effect_word.dart';
import '../widgets/fight_beat_queue.dart';
import '../widgets/figure_anchors.dart';
import '../widgets/fight_mark_legend.dart';
import '../data/enemy_groups.dart' show enemyGroupNameKey;
import '../widgets/enemy_groups.dart';
import '../widgets/fight_block.dart';
import '../widgets/fight_effect_icons.dart';
import '../widgets/fight_effect_info.dart';
import '../widgets/fight_figures.dart';
import '../widgets/foe_die.dart';
import '../widgets/foe_flight.dart';
import '../widgets/foe_die_throw.dart';
import '../widgets/foe_real_die_throw.dart';
import '../widgets/head_avatar.dart';
import '../widgets/pixel_ui.dart';
import '../widgets/fight_pick_card.dart';
import '../data/weather_effects.dart';
import '../providers/climate_provider.dart';
import '../combat/combat_aftermath.dart';
import '../combat/party_bonus.dart';
import '../combat/combat_engine.dart';
import '../combat/face_element.dart';
import '../combat/dice_faces.dart';
import '../combat/dice_tamper.dart';
import '../combat/clan_dice.dart';
import '../combat/fight_opening.dart';
import '../combat/die_locks.dart';
import '../combat/party_pick.dart';
import '../providers/fight_pick_provider.dart';
import '../combat/heal_target.dart';
import '../combat/duo_techniques.dart';
import '../combat/face_smithing.dart';
import '../combat/party_combos.dart';
import '../combat/encounter.dart';
import '../combat/doctrine.dart';
import '../combat/element_reaction.dart';
import '../combat/element_stacks.dart';
import '../combat/enemy_response.dart';
import '../combat/squad.dart';
import '../combat/parry.dart';
import '../combat/loadout.dart';
import '../combat/quick_resolve.dart';
import '../combat/turn_order.dart';
import '../combat/enemy_title.dart';
import '../combat/enemy_affix.dart';
import '../combat/fight_goal.dart';
import '../combat/fight_tips.dart';
import '../combat/context_rules.dart';
import '../data/clan_power.dart' show holderOf, reinforcementAt;
import '../combat/fight_length.dart';
import '../combat/heal_rules.dart';
import '../combat/foe_kind.dart';
import '../combat/profession_cores.dart';
import '../combat/spec_variants.dart';
import '../combat/specialisations.dart';
import '../combat/fight_numbers.dart';
import '../combat/gear_effects.dart';
import '../combat/strike_damage.dart';
import '../combat/strike_parts.dart';
import '../combat/loot_box.dart';
import '../combat/spells.dart';
import '../combat/status_effect.dart';
import '../data/encounter_text.dart';
import '../data/item_origin_here.dart';
import '../data/loot_changes.dart'
    show charmExtraRolls, healthAfterDrinks, rollsPerRoundOf;
import '../data/feature_unlocks.dart';
import '../data/factions.dart'
    show ClanData, Host, parseFactions, parseSubclans, parseTitles;
import '../data/offers.dart' show clanEffectsFor;
import '../data/temple.dart' show activeBlessingEffects;
import '../data/throne.dart' show fieldedHost, hostEffects;
import '../data/skill_tree.dart';
import '../combat/skill_vfx.dart';
import '../tutorial/guide_tour.dart';
import '../tutorial/tutorial_topics.dart';
import '../widgets/combat_vfx.dart';
import '../widgets/painted_fx.dart';
import '../widgets/die_3d.dart';
import '../widgets/fight_markers.dart';
import '../widgets/mercy_dialog.dart';
import '../widgets/die_skins.dart';
import '../widgets/item_stats.dart';
import '../data/approval.dart';
import '../data/chapter_loop.dart';
import '../data/journey_rules.dart';
import '../providers/chapter_loop_provider.dart' show reachedChapterProvider;
import '../data/perks.dart';
import '../data/signs.dart';
import '../data/contracts.dart' show ContractTally;
import '../data/story_repository.dart';
import '../gamedata/db_schema.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../models/ally_state.dart';
import '../providers/aftermath_provider.dart';
import '../providers/app_mode_provider.dart';
import '../providers/clans_provider.dart';
import '../providers/offers_provider.dart';
import '../providers/combat_settings_provider.dart';
import '../providers/tutorial_provider.dart' show towerLessonsProvider;
import '../providers/game_config_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/home_tab_provider.dart';
import '../providers/permadeath_provider.dart';
import '../providers/player_session_provider.dart';
import '../providers/story_providers.dart';
import '../theme/stitched_ink.dart';
import '../utils/fight_orientation.dart';
import '../utils/face_style.dart';
import '../utils/future_cache.dart';
import '../utils/game_icons.dart';
import '../utils/pixel_icons/game_pixel_icons.dart';
import '../widgets/fight_notice.dart';
import '../widgets/immersive_notice.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/fight_entrance.dart';
import '../widgets/fight_spoils_strip.dart';
import '../widgets/offer_dialog.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_portrait.dart';
import '../widgets/pixel_vfx.dart';
import '../widgets/spoils_chest_dialog.dart';
import 'death_screen.dart';
import 'fight/fight_page_style.dart';
import 'fight/fight_tips.dart';
import '../widgets/ink_sheet.dart';
import '../theme/palette.dart';
import '../theme/motion.dart';
import '../widgets/ink_loading.dart';
import '../theme/icon_sizes.dart';
import '../widgets/hero_sprite.dart' show heroIdsOf, heroWalkOf;
import '../widgets/fight_sprites.dart' show enemyFightSprite, heroWalkName;
import '../widgets/pixel_glyph.dart';
import '../feedback/feedback_ui.dart' show FeedbackSlot, feedbackSlotWidth;
import 'tower/ink/ink_armour_chip.dart';
import 'tower/ink/ink_hp_bar.dart';
import '../data/tower/tower_descent.dart'
    show descentGuardians, descentStandInFloor;
import 'tower/tower_coin_view.dart' show TowerCoinDisc;
import 'tower/tower_ladder.dart' show TowerLadder;
import 'tower/ink/ink_palette.dart'
    show inkDark, inkGold, inkGrey, inkIron, inkRed, inkSlate, inkViolet;
import '../widgets/dice_throw.dart';
import '../widgets/dice_ground.dart';
import 'tower/ink/ink_dice.dart' show inkDieSkin;
import 'tower/ink/ink_fight_marks.dart';
import 'tower/ink/ink_snowfall.dart' show SnowFlakesLayer;
import 'tower/ink/ink_weather.dart' show SnowFlakesHandOff, inkSnowFieldOf;
import 'tower/tower_backdrop.dart' show towerFightScene;
import 'tower/tower_death_moment.dart' show TowerDeathMoment;
import '../data/tower/tower_death_line.dart' show towerDeathTitleKey;
import 'tower/ink/ink_kit.dart'
    show InkButton, InkSlantPanel, TowerPanelLayout, towerPanelLayout;
import 'fight/fight_boss_scene.dart';
import 'fight/fight_foe_places.dart';
import 'fight/fight_page_parts.dart';
import 'fight/fight_glossary_view.dart';
import 'fight/fight_heritage_sky.dart';
import '../widgets/native_figure.dart';
import 'fight/fight_heritage_view.dart';
import 'fight/fight_boss_anim.dart';
import 'fight/fight_hero_breath.dart';
import 'fight/giant_loops.dart';
import '../widgets/hero_anim.dart' show heroAnimOn;
import 'fight/fight_panel_fx.dart';
import 'tower/ink/ink_palette.dart' show inkBlack, inkDeep, inkPaper;
import 'tower/tower_look.dart' show TowerPanelStyle;
import 'tower/descent_words.dart' show towerKeyFor;
import 'tower/tower_die_pick.dart' show TowerDieSwapMark, TowerRuleTag;
import 'tower/tower_providers.dart' show towerProvider;
import 'tower/tower_sky.dart' show towerSkyOfRun;
import 'tower/tower_sky_overlay.dart' show TowerSkyOverlay;
import '../tutorial/practice_fight.dart'
    show PracticeUntil, practiceNote, practiceSignals;
import 'fight/fight_win_hold.dart';
import '../data/tower/tower_enemy_name.dart';
import '../data/tower/tower_tables.dart'
    show towerMovesAlwaysTold, towerSeeThroughDark, towerSeeThroughFog;
import '../widgets/ink_popup.dart'
    show InkPopupBorder, InkPopupLook, inkPopupFill, inkPopupText;

part 'fight/fight_actions.dart';
part 'fight/fight_colossus.dart';
part 'fight/fight_simple.dart';
part 'fight/fight_board_view.dart';
part 'fight/fight_cards.dart';
part 'fight/fight_controls.dart';
part 'fight/fight_clash.dart';
part 'fight/fight_dice_rules.dart';
part 'fight/fight_effects.dart';
part 'fight/fight_effects_rows.dart';
part 'fight/fight_heritage.dart';
part 'fight/fight_goblin_bench.dart';
part 'fight/fight_enemy_turn.dart';
part 'fight/fight_goals.dart';
part 'fight/fight_ground.dart';
part 'fight/fight_lucky_die.dart';
part 'fight/fight_models.dart';
part 'fight/fight_quick.dart';
part 'fight/fight_queries.dart';
part 'fight/fight_rewards.dart';
part 'fight/fight_rounds.dart';
part 'fight/fight_setup.dart';
part 'fight/fight_sign_rounds.dart';
part 'fight/fight_squad.dart';
part 'fight/fight_auto_roll.dart';
part 'fight/fight_foe_dice.dart';
part 'fight/fight_tower_panels.dart';
part 'fight/fight_view.dart';
part 'fight/fight_widgets.dart';
part 'fight/fight_drawer.dart';
part 'fight/fight_goblin.dart';
part 'fight/fight_people.dart';

const int _potionHealAmount = potionHealAmount;

/// A knocked-out ally is revived at this fraction of their (live-derived)
/// max health after a won fight — see [_FightScreenState._finishFight].
const double _reviveHealthFraction = reviveHealthFraction;

/// Odds a solo fight is promoted to an Elite encounter, and an Elite's
/// health/damage multiplier (fight_numbers.dart, which the simulator plays
/// by too) -- see [_FightScreenState._isElite].
const double _eliteChance = eliteChance;
const double _eliteStatMultiplier = eliteStatMultiplier;

/// An Elite's gold/XP reward on a win are multiplied by this -- the
/// "worth the extra risk" payoff, alongside the guaranteed trophy drop
/// (see [_FightScreenState._finishFight]).
const double _eliteRewardMultiplier = 1.5;

/// Odds a still-active, non-acting ally reacts with a short banter line
/// (see companions.json's `critLine`/`dodgeLine` fields) when a crit or a
/// dodge lands -- rolled independently of the crit/dodge chance itself, so
/// the moment stays a pleasant surprise rather than a guaranteed line
/// every single time.
const double _banterChance = 0.35;

/// Per-member hp/damage multiplier for a multi-enemy pack, by pack size
/// (see packStatMultipliers).
const Map<int, double> _packStatMultipliers = packStatMultipliers;

/// A Defend face rolled by the party member an enemy is visibly (see
/// [telegraphTierFor]) about to hit blocks this many times its face value
/// -- the tactical payoff for reading a telegraph: brace where the blow is
/// coming, not where it isn't.
const int _telegraphBraceMultiplier = 2;

/// Damaging party hits that build up (with no enemy hit landing on the
/// party in between) before the next Attack/Skill face is a guaranteed
/// critical -- see [_FightScreenState._momentum].
const int _momentumThreshold = 3;

/// Luck added to the player's own crit roll for one fight by a
/// `charm_lucky_coin` (10 Luck = +15 percentage points, see
/// [criticalChanceFor]).
const int _luckyCoinLuckBonus = 10;

/// The color of damage that is coming but not dealt yet: the slice of an
/// enemy's health bar the aimed dice would take off, and its "-N" chip
/// (see [_FightScreenState._buildHpBar]). Blue on purpose -- nothing else
/// on the enemy side is blue, so it never reads as damage already taken.
const Color _previewColor = Palette.blue61;

/// Armor added to the player for one fight by a `charm_iron_skin`.
const int _ironSkinArmorBonus = 1;

/// The Poison a Venomous enemy's plain attack carries (enemy_affix.dart).
const StatusEffect _venomousPoison = venomousPoison;

const int _maxRolls = maxRollsPerTurn;

class FightScreen extends ConsumerStatefulWidget {
  const FightScreen({
    super.key,
    required this.enemyId,
    required this.enemy,
    this.additionalEnemyIds = const [],
    this.additionalEnemies = const {},
    this.modifiers = EncounterModifiers.none,
    this.random,
    this.landLayers,
    this.onRound,
    this.onFirstRoll,
    this.reopened = false,
    this.dieSheet,
    this.onFoeDice,
    this.onFinished,
    this.rival = false,
    this.towerDeathLine,
    this.towerWinLoot,
  });

  /// The Tower's death moment (tower_death_moment.dart): the key of the one
  /// line about this death, once the loss is known (set by onFinished); null
  /// until then and in every other fight, which keeps its own defeat screen.
  final String? Function()? towerDeathLine;

  /// The Tower's floor win (the user's yes of 26 December): what the win
  /// shows where the foe stood, once the fight is won and saved: the packet
  /// the sealed packets the next page offers (their pictures, as many as it
  /// shows) and the coins the floor paid. Null in every
  /// other fight, which keeps its word alone.
  final ({List<String> packets, int coins})? Function()? towerWinLoot;

  /// Told whether the fight was won as soon as it is over and settled,
  /// before its victory or defeat screen closes: the Tower saves its result
  /// there, so closing the app on that screen keeps it. Null (every other
  /// fight) changes nothing.
  final void Function(bool won)? onFinished;

  /// A rival's fight (the Tower's rival floor): the two fighters stand in two
  /// tall panels side by side. False (every other fight) keeps the usual
  /// layout.
  final bool rival;

  /// Told the number of each round as it starts (1 when the battle begins):
  /// the Tower's rival counts the rounds a fight took. Null (every other
  /// fight) changes nothing.
  final ValueChanged<int>? onRound;

  /// The direct path (2.10.522, the Tower and the Descent): told once, when
  /// the fight is committed: the first roll (the first Roll press, or the
  /// auto-roll's first throw), or the first blow of an ambush, which strikes
  /// before any roll. Until then Back leaves the page and nothing is spent:
  /// the charms armed are burnt only now. Null (every other fight): the
  /// fight is committed as it starts, as before.
  final VoidCallback? onFirstRoll;

  /// The page opened again on the same fight before its first roll (the
  /// die picked again, towerRepickDie): its entrance is not played twice.
  /// Looks only.
  final bool reopened;

  /// The direct path's die picker (2.10.522): the hero's dice, in a sheet
  /// the die's swap mark opens on the fight page before the first roll, at most
  /// [maxHeight] tall; [close] puts it away. Null: no mark.
  final Widget Function(
      BuildContext context, double maxHeight, VoidCallback close)? dieSheet;

  /// Told the round's foes' dice as they land (fight_foe_dice.dart's
  /// FoeDieView list, read at the party's tier), each round of a fight
  /// with EncounterModifiers.foeDice.
  final ValueChanged<List<FoeDieView>>? onFoeDice;

  /// The land the fight stands on, when it is met on a road: the side-view
  /// kit of the place (the camera's at the party's x, see world_camera.dart),
  /// drawn behind the battle's upper part and faded into the stage's ground.
  /// Null (every other fight) leaves the backdrop as it was.
  final List<SideLayer>? landLayers;

  /// The dice this fight rolls (see [fightRandomProvider]): null in play, so
  /// the fight makes its own unseeded Random; a test gives a seeded one.
  final Random? random;

  final String enemyId;
  final Map<String, dynamic> enemy;

  /// Per-encounter overrides (a hunt's named quarry, an alignment
  /// hunter's ambush) -- see encounter.dart. The default leaves every
  /// existing call site's fight exactly as it was.
  final EncounterModifiers modifiers;

  /// Extra enemy ids alongside [enemyId] for a 2-3-enemy pack fight — empty
  /// for a solo fight (every call site from before packs existed), which
  /// leaves this screen's behavior completely unaffected.
  final List<String> additionalEnemyIds;

  /// [additionalEnemyIds]' own gamedata records, keyed by id — parallels
  /// how [enemy] is [enemyId]'s own record.
  final Map<String, Map<String, dynamic>> additionalEnemies;

  /// Every enemy in this fight as (id, data) pairs, [enemyId]/[enemy] first
  /// followed by [additionalEnemyIds] in order — the one place that
  /// resolves "which enemies" for the whole screen.
  List<MapEntry<String, Map<String, dynamic>>> get _allEnemyEntries => [
        MapEntry(enemyId, enemy),
        for (final id in additionalEnemyIds)
          MapEntry(id, additionalEnemies[id] ?? const {}),
      ];

  @override
  ConsumerState<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends ConsumerState<FightScreen>
    with TickerProviderStateMixin {
  late final Random _random = widget.random ?? ref.read(fightRandomProvider)();
  final List<_LogEntry> _log = [];

  /// This fight's panel keys (two fights alive at once never share one).
  final PanelFxKeys _panelFxKeys = PanelFxKeys();

  late final FightSnapshotHub _snapshotHub = ref.read(fightSnapshotProvider);
  bool _started = false;

  /// Whether the fight is committed ([FightScreen.onFirstRoll]): its first
  /// roll made, or an ambush's first blow struck. Every fight with no
  /// onFirstRoll is committed as it starts.
  bool _committed = false;

  /// The direct path (2.10.522): a Tower fight with [FightScreen.onFirstRoll]
  /// has no pre-battle page, it opens on the fight itself; set once its
  /// start is asked for.
  bool _directStartAsked = false;

  /// Whether the direct path's die sheet is up ([FightScreen.dieSheet]).
  bool _dieSheetOpen = false;

  /// Whether this fight takes the direct path ([_directStart]).
  bool get _direct => widget.onFirstRoll != null && widget.modifiers.tower;
  bool _over = false;
  bool _won = false;

  /// True once [_finishFight] has applied everything (rewards, chest
  /// choices, the loss) -- only then can the fight be left.
  bool _settled = false;
  bool _leaving = false;

  /// What the won fight brought, for the strip over the log (fight_spoils_strip.dart).
  FightSpoils? _spoils;

  late int _playerLevel;
  int _lastDamageTaken = 0;

  /// True only for a solo fight promoted to Elite — rolled once in
  /// [_ensureEnemiesBuilt] and fixed for the rest of the fight. Always
  /// false for a multi-enemy pack (Elite and packs are never combined).
  bool _isElite = false;

  /// How much stronger the chapter's enemies have grown while the party
  /// lingered (see journey_rules.dart); bosses keep their tuning.
  double _threat = 0;

  /// What the hired sellsword deals each round (0: none hired, see
  /// journey_rules.dart).
  int _sellswordStrike = 0;

  /// Resolve and the camp's works, resolved once at party build (see
  /// party_bonus.dart).
  PartyBonus _partyBonus = PartyBonus.none;

  /// The Host beside the party in one of the last battles (v1.196, see
  /// throne.dart), fixed at party build; [Host.none] in any other fight.
  Host _host = Host.none;

  /// The factions the Host's contingents are named from.
  ClanData _hostData = ClanData.empty;

  /// Every enemy in this fight — a solo fight is `_enemies.length == 1`.
  /// Built once in [_ensureEnemiesBuilt], mutated in place for the rest of
  /// the fight (mirrors how [_party] already worked).
  List<_EnemyMember> _enemies = [];

  /// The loaded companions.json table, kept for [_rollBanter]'s
  /// crit/dodge reaction-line lookup -- set once in [_ensurePartyBuilt],
  /// alongside the party itself.
  Map<String, dynamic> _companions = const {};

  /// Which party member most recently took damage from an enemy, so the
  /// floating "-N" indicator lands on the right health bar. Null until the
  /// first hit lands.
  String? _lastDamagedMemberId;

  /// The mirror of [_lastDamagedMemberId]/[_lastDamageTaken] for the enemy
  /// side — which enemy (by [_EnemyMember.key]) most recently took damage
  /// from the party, and how much, so its own floating "-N" indicator lands
  /// on the right health bar.
  String? _lastDamagedEnemyKey;
  int _lastEnemyDamageTaken = 0;

  /// actorId -> target [_EnemyMember.key], this round's picks — only
  /// meaningful once `_enemies.length > 1`; a solo fight never populates
  /// this (every Attack/Skill face implicitly targets the only enemy).
  /// Cleared each [_confirmRoll], same lifecycle as [_currentFaces].
  final Map<String, String> _selectedTargets = {};

  /// The dice between rolls (die_locks.dart): a first tap selects a die, a
  /// second locks it; a lock is released (a double tap) only until the next
  /// roll is triggered. Cleared with the round.
  final DieLocks _dieLocks = DieLocks();

  /// The first tap on a die of the player's life in the game shows one line
  /// about its face ([faceTipSeenProvider]): the line, and the die it is for
  /// (it shows while that die stays picked).
  String? _faceTip;
  String? _faceTipDie;

  /// Acting members whose current face is kept (locked) through the next
  /// reroll (see [_dieLocks]).
  Set<String> get _lockedActorIds => _dieLocks.locked;

  /// The member each acting member's heal is aimed at this round (see
  /// _healTargetFor); none picked is the most wounded. Cleared with the
  /// round.
  final Map<String, String> _healTargets = {};

  /// In a pack fight, the member whose die an enemy-card tap re-aims.
  String? _selectedActorId;

  /// Block granted by spells this round, per member id -- added on top of
  /// whatever Defend face the member confirms (see [_confirmRoll]), so a
  /// Mana Ward cast before the roll isn't overwritten by it.
  final Map<String, int> _spellBlock = {};

  /// The party's mana pool this fight -- seeded from the session, moved by
  /// Mana faces and casts, written back through `setMana` as it moves.
  int _mana = 0;

  /// The mana the counter shows while the Ink Pump's jet is in the air (the
  /// ink counts up on its impact frame); null: the real one.
  int? _manaHold;

  /// The foes whose poison, weaken and stun marks wait for the Stink Bomb's
  /// burst (see fight_goblin.dart).
  final Set<String> _goblinMarksHeld = {};
  int _maxMana = 0;

  /// The Drawer's core (drawer_core.dart): whether the hero pours a Mana
  /// face's mana as the die lands, and what the player's die now showing
  /// poured.
  bool _drawer = false;
  int _drawerPoured = 0;

  /// What the round's pours put past the pool's top (the meter's OVER).
  int _drawerOverflow = 0;

  /// The Carver's core (carver_core.dart): whether the warrior carves
  /// Fury as a striking face lands, what the round carved past the top
  /// (the Fury bar's OVER), and the round a blow through last fed Fury
  /// (once a foes' turn).
  bool _carver = false;
  int _carverOverflow = 0;
  int _carverThroughRound = -1;

  /// The Inker (inker_core.dart): whether the rogue carves Edge as a
  /// striking face lands, its Edge (kept from round to round), this round's
  /// Quick Hands used, and its hooks for the Edge bar.
  bool _inker = false;
  int _inkerEdge = 0;
  bool _inkerQuickUsed = false;
  InkerEdgeApi? _edgeApi;
  final ValueNotifier<int> _inkerTick = ValueNotifier(0);

  /// The Kindler (kindler_core.dart): whether the cleric kindles the
  /// Watchfire as a kindling face lands, this round's Ember Ward used, and
  /// its hooks for the fire bar.
  bool _kindler = false;
  bool _kindlerWardUsed = false;
  KindlerFireApi? _fireApi;
  final ValueNotifier<int> _kindlerTick = ValueNotifier(0);

  /// The Tracker (tracker_core.dart): whether the ranger carves Aim as a
  /// striking face lands, its Aim (kept from round to round), this round's
  /// Steady Breath and this fight's Patience used, and its hooks.
  bool _tracker = false;
  int _trackerAim = 0;
  bool _trackerBreathUsed = false;
  bool _trackerPatienceUsed = false;
  TrackerAimApi? _aimApi;

  /// The hero's people skill (rules 39, people_core.dart), null with none.
  PeopleFight? _people;
  PeopleFightApi? _peopleApi;
  final ValueNotifier<int> _peopleTick = ValueNotifier(0);

  /// What the voidkin's debt paid back as the fight was won (the plate
  /// shows it coming back, 2.10.566).
  int _heritageDebtBack = 0;
  Map<String, dynamic> _peopleSkills = const {};
  final ValueNotifier<int> _trackerTick = ValueNotifier(0);

  /// The foes' own dice (foe_real_dice.dart): the screen's hooks, ticked
  /// when a throw lands or a foe starts or ends its turn.
  FoeRealDiceApi? _foeDiceApi;
  final ValueNotifier<int> _foeDiceTick = ValueNotifier(0);

  /// The Tower's practice fight (EncounterModifiers.practiceFaces): the
  /// hero's fixed faces still to land, in order (the ranger's go through
  /// the Trail's deck instead, so that its next face shows true).
  late final List<int> _practiceLeft = [...widget.modifiers.practiceFaces];

  /// The hero whose words the labels were in before this fight opened
  /// (app_strings.dart's labelCallingOverride), given back as it closes.
  String? _labelCallingBefore;
  bool _labelTowerBefore = false;
  (bool, bool, bool, bool) _labelRulesBefore = (true, true, true, true);

  /// The Carver's starters (carver_core.dart): which play, and this
  /// round's Set Your Feet and Blood Price used.
  /// The Carver's Bastion (carver_bastion.dart): its kit this fight (by
  /// Tower floor), Overbuilt used this round, Unbroken used this fight.
  Set<BastionSkill> _bastionKit = const {};
  bool _bastionOverbuiltUsed = false;
  bool _bastionUnbrokenUsed = false;

  /// Bastion's arts this round: those used, Shoulder In's bonus and Ram,
  /// waiting for the round's strike.
  final Set<BastionSkill> _bastionArtsUsed = {};
  int _bastionShoulder = 0;
  bool _bastionRam = false;

  bool _carverFeetOn = false;
  bool _carverPriceOn = false;
  bool _carverEdgeOn = false;
  bool _carverFeetUsed = false;
  bool _carverPriceUsed = false;
  CarverFuryApi? _furyApi;

  /// Bumped as the Carver's Fury moves ([CarverFuryApi.changes]).
  /// An art or Blood Price chip held down: the Fury it would take (or, for
  /// Blood Price, carve), for the bar's preview.
  /// The mana row's box: the spell list rises from its top.
  final GlobalKey _manaRowKey = GlobalKey();

  /// The new pages' die strip itself (the sheets and the spells list anchor to
  /// it when its first row is not the mana row).
  final GlobalKey _stripKey = GlobalKey();
  int _furySpendPreview = 0;
  bool _furyGainPreview = false;
  final ValueNotifier<int> _carverTick = ValueNotifier(0);

  /// The bar's big hit of this round (the Carver's heavy blow, the Inker's
  /// Edge strike, the Tracker's called shot): its word (LOURD, FIL, VISÉE)
  /// and colour, read by the blow's number (fight_effects.dart); the tick
  /// flares the bar's frame (widgets/payoff_flare.dart). Null otherwise,
  /// and for the Drawer.
  /// The bosses beaten at the fight's end (by foe key): their figure
  /// crumbles and a ribbon stays at their plate (the Tower).
  final Set<String> _felledBosses = {};

  /// Whether the boss scene is up this frame (its ribbon is drawn over the
  /// figure, not at the plate).
  bool _bossSceneOn = false;
  String? _payoffWord;
  Color? _payoffColor;
  final ValueNotifier<int> _payoffFlare = ValueNotifier(0);

  /// The spell chip held down: the meter previews its cost.
  SpellSpec? _poolPreview;

  /// The Drawer's starters (drawer_core.dart): whether they play, this
  /// round's Brimming Hand, Open Vein and Two Hands used, and the element of
  /// the fight's last spell (Two Hands).
  bool _drawerStarters = false;
  bool _drawerBrimmed = false;
  bool _drawerVeinUsed = false;
  bool _drawerHandsUsed = false;
  String? _drawerLastElement;

  /// The pool's hooks this fight registered (drawer_core.dart's
  /// drawerPoolApi), let go as it closes.
  DrawerPoolApi? _poolApi;

  /// Bumped as the Drawer's pool moves ([DrawerPoolApi]).
  final ValueNotifier<int> _drawerTick = ValueNotifier(0);

  /// The Drawer's Rime (drawer_rime.dart, fight_drawer.dart): whether it
  /// plays, its passives (the first build while the orientations are not
  /// offered), this round's landing, the Chill laid, Absolute Zero spent.
  bool _rime = false;
  Set<DrawerRimeSkill> _rimeSkills = const {};
  bool _rimeLanded = false;
  int _rimeChillLaid = 0;
  bool _rimeZeroUsed = false;

  /// spells.json, parsed -- set in [build].
  Map<String, SpellSpec> _spells = const {};

  /// item_sets.json, parsed -- set in [build].
  Map<String, ItemSet> _itemSets = const {};

  /// The session's New Game+ cycle, read once at fight start -- every
  /// enemy is scaled by [newGamePlusMultiplier] of it.
  int _newGamePlusCycle = 0;

  /// See [companionAutoTargetProvider]: when set, companions aim their
  /// own strikes (focus fire on the player's target, else the weakest
  /// enemy) and their cards aren't selectable in the target picker.
  bool _companionsAutoAim = true;

  String? _selectedDiceId;
  bool _rolling = false;

  /// The die being dragged onto a figure (the Tower's ink), or null.
  String? _draggingDie;

  /// True in the beat between a confirmed roll and the enemies' answer
  /// (see [_confirmRoll]): no die is rolled while the round settles.
  bool _settlingRound = false;

  /// The foes' turn is on (from their throw in an ambush, or from the first
  /// blow of a round, to the last blow and its bar): nothing of the player's
  /// hand starts, whatever the button or the auto roll say.
  bool _foeTurn = false;

  /// The dice have landed and rest for a beat before Reroll and Confirm
  /// appear: a tap on Roll there would silently spend a reroll.
  bool _landing = false;

  /// The Stack the aim line is drawn in and measured against.
  final GlobalKey _battleSpaceKey = GlobalKey();

  bool _partyBuilt = false;

  /// The first fight's lucky die (see fight_lucky_die.dart): whether the
  /// fight's tour may play yet, and the timer that lets it, a moment after
  /// the die has struck.
  bool _luckyDieTourReady = false;
  Timer? _luckyDieTourTimer;
  List<_PartyMember> _party = [];

  /// The hero's die's Resonance this fight (clan_dice.dart): lit, asleep
  /// and why, or none for a die of no clan. The die tray (UX's) shows it.
  Resonance _dieResonance = Resonance.none;

  /// How many log lines the player has seen in the history sheet.
  int _logSeen = 0;

  /// The pre-fight sheet's "keep as my party" toggle.
  bool _keepPick = false;

  /// Builds a companion as they fight this one (set with the party, see
  /// _ensurePartyBuilt); the pre-fight pick ([_fieldParty]) uses it.
  _PartyMember? Function(String companionId, {bool fullCompany})? _allyMember;

  /// The companions fielded beside the player, in seat order: the
  /// pre-fight pick (UX-2's) reads it.
  List<String> get _fieldedAllyIds => [
        for (final m in _party)
          if (!m.isPlayer) m.id,
      ];

  /// This fight's one-off circumstance, if any -- see
  /// battlefield_condition.dart. Rolled once in [_ensureEnemiesBuilt].
  BattlefieldCondition? _condition;

  /// True while a quick resolve plays the fight (v1.213, see
  /// quick_resolve.dart): short animations, the choices made for the
  /// player, a Stop button in place of the dice.
  bool _quick = false;

  /// Which enemy each defender's Defend face parries this round (v1.214,
  /// see parry.dart): actor id -> enemy key. Empty means a plain guard.
  final Map<String, String> _parryTargets = {};

  /// What this fight asks of the party besides killing everything
  /// (v1.212, see fight_goal.dart). Rolled once in [_ensureEnemiesBuilt].
  FightGoal _goal = FightGoal.slay;

  /// The doctrine the enemies fight under, if any (v1.212, see
  /// doctrine.dart). Set once in [_ensureEnemiesBuilt].
  Doctrine? _doctrine;

  /// What the day's sky does to this fight (v1.208, see
  /// weather_effects.dart): set once in [_ensureEnemiesBuilt].
  WeatherEffects _sky = WeatherEffects.of(null);

  /// Where the fight is drawn, and the anomaly that may break over it
  /// (v1.241, see fight_ground.dart). Set once in [_ensureEnemiesBuilt].
  FightStage _stage = FightStage.fields;
  FieldAnomalyPlan? _anomaly;

  /// The light the fight is fought in ('' for the day's, see
  /// place_traits.dart): set with the battlefield condition.
  String _light = '';

  /// Party rounds begun so far -- the spoils chest's "swift fight" bonus
  /// reads this, and an Ambush hides every telegraph while it's still 1.
  int _roundsStarted = 0;

  /// The foe whose blow last hurt the hero: the death screen's killer.
  String _lastStruckBy = '';

  /// The fight-length rules' tallies (see fight_length.dart).
  final _FightLength _length = _FightLength();

  /// The hero's profession core and its state (see profession_cores.dart).
  late final _HeroCore _core = () {
    final session = ref.read(playerSessionProvider);
    final core = coreOfProfession(session.professionId);
    final clans = ref.read(clanDataProvider);
    final held = specsByStanding(
        session.specIds, (id) => session.politics.standingOf(id, clans));
    final specs = specsFor(held.ids, core);
    return _HeroCore(core,
        specs: specs,
        halved: held.halved,
        roundOf: () => _roundsStarted,
        mods: specs.isEmpty ? SpecMods.none : SpecMods(held.ids));
  }();

  /// The member whose kept Defend face draws the enemies' attacks this
  /// round (see _confirmRoll): null outside a party fight or when nobody
  /// defended.
  String? _guardianId;

  /// Wind-ups the party broke this fight (see _checkChargeBreaks), and
  /// hits that landed on a weakness: both count on the camp's bounty board.
  int _chargesBroken = 0;
  int _weaknessHits = 0;

  /// Damaging party hits landed, less one for every hit the party takes
  /// (see momentumAfterHit). At [_momentumThreshold] the next Attack/Skill
  /// face is a guaranteed critical (which spends it).
  int _momentum = 0;

  /// The Crows' oath (rules 38): the hits the momentum still holds through
  /// this fight.
  int _oathHolds = 0;

  /// The Tower oath (rules 38): what it did this fight (written by the
  /// fight; the screens read [_oathLive]).
  final TowerOathTally _oathTally = TowerOathTally();

  /// The Compact's oath (rules 38): what it has stored of the blocked blows
  /// this fight (its burst, or its riposte on the hero's next hit).
  double _oathStore = 0;

  /// The sworn oath now, for the screens (null: no oath this fight).
  TowerOathLive? get _oathLive {
    final terms = widget.modifiers.towerOath;
    return terms == null
        ? null
        : TowerOathLive.of(terms, _oathTally,
            momentum: _momentum, holdsLeft: _oathHolds, store: _oathStore);
  }

  /// The member the player chose to cash a ready momentum surge on (see
  /// [_FightQueries._surgeRecipient]); null lets the game pick.
  String? _surgeActorId;

  /// Flawless-fight tracking for the spoils chest: no potion drunk, nobody
  /// knocked out.
  bool _potionUsed = false;
  bool _anyKnockedOut = false;

  /// The last companion knocked out this fight, for the story's aftermath
  /// line (see combat_aftermath.dart).
  String? _lastKnockedOutAllyName;

  /// Boss phases crossed this fight, across every enemy.
  int _phasesCrossed = 0;

  /// The party read at least one enemy at the full telegraph tier this
  /// fight -- the chest's Perception extra slot.
  bool _fullTelegraphRead = false;

  /// Whether the hit that took down the most recently killed enemy was a
  /// critical -- the chest's "critical finish" bonus reads it at the end.
  bool _lastKillWasCritical = false;

  /// The player's own alignment label ('Good'/'Neutral'/'Evil'), read once
  /// at party build -- stands for the whole party, as for skill gating.
  String _alignmentLabel = 'Neutral';

  /// Charms picked on the setup screen, burned (and applied) at
  /// [_startFight].
  final Set<String> _armedCharmIds = {};
  int _maxRollsThisFight = _maxRolls;

  /// Free rerolls this round (a Windwalker's last turn) and those granted
  /// for the next one.
  int _bonusRolls = 0;
  int _bonusRollsNext = 0;

  /// Rolls the party may make this round.
  // The troll's day and night (rules 39): a roll more, a roll fewer.
  int get _rollCap =>
      _people?.rollsFor(_maxRollsThisFight + _bonusRolls) ??
      _maxRollsThisFight + _bonusRolls;

  /// The player's level-up perks (see perks.dart), read at party build.
  PerkEffects _perks = PerkEffects.none;

  /// The player's signs (see signs.dart), read at party build like the
  /// perks, and the signs table for their names in the log.
  SignEffects _signs = SignEffects.none;
  Map<String, SignDef> _signDefs = const {};

  /// Health a running pact's curse took before the fight began, for the
  /// opening log.
  int _signStartCurseTaken = 0;

  /// A Defend face the player played this round arms the guard signs
  /// (retaliation, the guard's statuses) for the enemies' turn after it.
  bool _signGuardArmed = false;

  /// Enemies whose fall a kill-heal sign has already fed on.
  final Set<String> _signKillsFed = {};

  /// Hits needed for a surge: [_momentumThreshold], less a Battle Rhythm
  /// perk.
  int get _momentumNeeded => max(1, _momentumThreshold - _perks.momentumDrop);
  bool _luckyCoinArmed = false;
  bool _ironSkinArmed = false;
  int _wardingCharges = 0;

  /// The clans' Sworn boons this fight (see signs.dart's v1.194 kinds):
  /// enemy blows on the player the Lantern's Writ still cancels, enemy
  /// guards the Compact edge still breaks, Curses the Ember face still
  /// lifts, and the hits the Crow's Price has stolen on.
  int _writCharges = 0;
  int _edgeCharges = 0;
  int _emberCharges = 0;
  int _crowsHits = 0;

  /// This round's rolled face per conscious party member id — every
  /// conscious member (the player, plus each active ally) rolls their own
  /// die together as one combined action instead of taking separate
  /// sequential turns. Cleared once a roll is confirmed.
  final Map<String, DiceFaceResult> _currentFaces = {};

  /// The faces the dice in the air are about to land on (v1.214): the
  /// cubes tumble to them, and they become [_currentFaces] when the roll
  /// ends.
  Map<String, DiceFaceResult> _rollingTo = const {};

  /// How many times the party has rolled so far *this round* (0-3) — a
  /// single shared budget covering every member's die at once, not a
  /// per-member count.
  int _rollCount = 0;

  /// True right after a roll lands and before the player has chosen to
  /// keep it or reroll — false before the first roll of a turn, and false
  /// again once a choice is confirmed (manually, or forced at the 3rd roll).
  bool _awaitingDecision = false;

  // --- The dice's own rules (v1.182) -------------------------------------

  /// Growth faces' uses this fight, by `member id:face index` (see
  /// face_keywords.dart).
  final Map<String, int> _growthUses = {};

  /// The face each member played last round: what an Echo first in line
  /// repeats.
  final Map<String, DiceFaceResult> _lastPlayedFaces = {};

  /// Members whose landed face is Steady this round: kept, and not to be
  /// released.
  final Set<String> _steadyActorIds = {};

  /// Faces an enemy's Curse made Pain faces this fight, per member id.
  final Map<String, Set<int>> _cursedFaces = {};

  /// A Hex waiting on the party's next roll; a Silence over the party's
  /// next round, and the one over this round (see dice_tamper.dart).
  bool _hexPending = false;
  bool _silencePending = false;
  bool _silenced = false;

  /// Luck nudges left this fight (see nudgesForLuck).
  int _nudgesLeft = 0;

  /// The biggest hit the party landed this round: what a Mirror sends back.
  int _bestHitThisRound = 0;

  late final AnimationController _shakeController;
  late final AnimationController _rollController;

  /// Completes when a tap on the board lands the dice at once (the throw in
  /// flight is cut short).
  Completer<void>? _landNow;

  /// The wait while the party's blows play (a Tower tap ends it,
  /// [_skipHeroBlow]), and its timer.
  Completer<void>? _settleSkip;
  Timer? _settleTimer;

  /// The last round rolled by itself (fight_auto_roll.dart), and the round
  /// whose stamp is up (null, none).
  int _autoRolledRound = 0;
  int? _autoStampRound;

  /// The foes' dice (fight_foe_dice.dart): whether the round's foes' phase
  /// is on, done when it ends; each foe's die (by its key; empty, face down
  /// until its turn), the face it landed on, and the foes set on a wind-up's
  /// release.
  bool _foePhase = false;
  Completer<void>? _foePhaseDone;
  Timer? _foePhaseTimer;
  Map<String, List<FoeDieFace>> _foeDieFaces = const {};
  Map<String, int?> _foeDieLanded = const {};
  Set<String> _foeDieLocked = const {};

  /// The tray's dice and the icons under the bars, by foe (their flight).
  final Map<String, GlobalKey> _foeTrayKeys = {};
  final Map<String, GlobalKey> _foeChipKeys = {};

  /// The icons are in flight from the tray: they appear when it lands.
  bool _foeFlying = false;

  /// Whether the foes' phase is on (their dice thrown, flying, or a foe
  /// acting) or the player's own hand is being played out: nothing of the
  /// player's acts until it ends, as no roll does
  /// (the user's note: no spell while a foe die is rolling).
  bool get _foesBusy =>
      _foePhase ||
      _foeTurn ||
      _foeFlying ||
      _foeActing != null ||
      // The Tower's hand played out after Confirm (#1812).
      (widget.modifiers.tower && _settlingRound);

  /// The foes' turn, paced (fight_foe_dice.dart): the foe acting now, the
  /// foes that have acted, and the beat a tap skips.
  String? _foeActing;
  final Set<String> _foeActed = {};
  Completer<void>? _foeBeatSkip;

  /// A health bar held at its old value while a blow's effect plays (the
  /// number reads before the bar moves: fight_foe_dice.dart, _holdHp).
  final Map<String, int> _hpHold = {};

  /// The size of the area the new fight pages are drawn in this build (the
  /// app's SafeArea takes the status and navigation bars off the screen's).
  Size? _pageBox;

  /// The fight page's stage (for measuring what stands where), the foes'
  /// plates, and whether the turn word gave way to a plate on this screen.
  final GlobalKey _pageStackKey = GlobalKey();
  final Map<String, GlobalKey> _plateBoxKeys = {};
  bool _turnWordHidden = false;
  final Map<String, Timer> _hpTimers = {};
  Timer? _foeBeatTimer;

  /// The foes' beat in progress: its length (ms at x1), and, for a blow, the
  /// timer of its readable [foeReadMs] (a hurrying tap waits for it).
  int _foeBeatMs = 0;
  Timer? _foeReadTimer;

  /// A Tower tap hurried the turn (v2.10.460): until the next Roll, the
  /// foes' glows and pauses go and nothing waits for words already seen.
  bool _hurry = false;

  /// Runs for [towerTapGuard] after a hurrying tap (Roll and Confirm ignore a
  /// press meanwhile). Timers, not the clock: the same on a phone and in a
  /// test's simulated time (QA's note).
  Timer? _tapGuard;

  /// The simple page's potion: the first tap names it and says what it
  /// gives, the second (within a few seconds) drinks it.
  /// What struck the party in the foes' turn, until the next roll (the new
  /// page's one line: "Jaguar: 7, blocked 3").
  final List<
      ({
        String name,
        int dealt,
        int stopped,
        bool dodged,
        bool crit,
        bool heavy,
        int round
      })> _strikes = [];

  /// What the ground did at a round's start ("Wellspring: Caged Flame +5"),
  /// told once on the new pages.
  final List<
      ({
        String name,
        String who,
        bool foe,
        bool you,
        int change,
        bool mend,
        int round
      })> _notes = [];

  /// A boss's change of phase, said across the giants' page for a moment
  /// ("White Out: +23"), as Victory is.
  ({String name, int healed, int seq})? _phaseBanner;
  int _phaseBannerSeq = 0;

  /// When each fallen foe was first seen down (the new page draws it only
  /// until the blow that felled it has played).
  final Map<String, DateTime> _fellAt = {};

  bool _potionArmed = false;
  Timer? _hurryHintTimer;
  VoidCallback? _hurryHintUntap;
  Timer? _potionArm;
  VoidCallback? _potionUntap;

  /// The thrown dice's plan for the roll under way (see dice_throw.dart).
  DiceThrowPlan? _throwPlan;
  final GlobalKey _weatherKey = GlobalKey();

  /// The anomaly's atmosphere is drawn above the panels and the board and
  /// stops at the top of the face row (the Tower) or of the action bar: these
  /// keys find that line (fight_ground.dart's _AboveControls).
  final GlobalKey _atmosphereKey = GlobalKey(debugLabel: 'anomaly_layer');
  final GlobalKey _faceStripKey = GlobalKey(debugLabel: 'fight_face_strip');
  final GlobalKey _actionsKey = GlobalKey(debugLabel: 'fight_actions');

  /// The warning toast of the anomaly (null: none shown): its omen one round
  /// ahead, then its break, each for about two seconds.
  final ValueNotifier<_AnomalyToast?> _anomalyToast = ValueNotifier(null);
  final LayerLink _toastLink = LayerLink();
  final OverlayPortalController _toastPortal = OverlayPortalController();
  double _toastWidth = 0;
  Timer? _anomalyToastTimer;
  VoidCallback? _anomalyToastUntap;
  String _throwKey = '';

  /// Reduced motion: the dice are not thrown, they are there.
  bool get _still => MediaQuery.of(context).disableAnimations;

  /// The on-screen effects (see combat_vfx.dart): each card is anchored by
  /// a key so an effect lands on the fighter it belongs to.
  final CombatVfxController _vfx = CombatVfxController();

  /// The fight's hits and poison ticks, as the Tower's panel effects play them
  /// (fight_panel_fx.dart).
  StreamSubscription<FightHitEvent>? _fxHitSub;
  StreamSubscription<FightStatusTickEvent>? _fxTickSub;
  StreamSubscription<FightWatchfireBurnEvent>? _fxBurnSub;
  final List<StreamSubscription<Object?>> _foeEventSubs = [];

  /// What the foes' turn did that no number tells (a guard, a broken or
  /// stunned wind-up, a burn or poison biting), told in the new page's block.
  final List<({String text, int round})> _foeNotes = [];

  /// The words that pop over a fighter (effect_word.dart), and the events
  /// they are told by (fight_effects.dart).
  final EffectWordsController _words = EffectWordsController();

  /// What the fight waits on before its next action: every word, number and
  /// effect played (fight_beat_queue.dart). Skipped fights wait for nothing.
  late final FightBeatQueue _beats = FightBeatQueue(
      words: _words,
      vfx: _vfx,
      skip: () => !mounted || _quick || !_effectsOn || _hurry);
  StreamSubscription<FightHitEvent>? _wordHitSub;
  StreamSubscription<FightDouseEvent>? _wordDouseSub;
  StreamSubscription<FightStatusEvent>? _wordStatusSub;

  /// The events whose beatsIdle this screen set (cleared on dispose).
  FightEvents? _beatsHub;
  final Map<String, GlobalKey> _cardKeys = {};

  GlobalKey _memberCardKey(String id) =>
      _cardKeys.putIfAbsent('member:$id', GlobalKey.new);
  GlobalKey _enemyCardKey(String key) =>
      _cardKeys.putIfAbsent('enemy:$key', GlobalKey.new);

  /// Whether this fight holds the screen upright (see fight_orientation.dart).
  bool _heldUpright = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_heldUpright) _heldUpright = holdFightUpright(context);
  }

  @override
  void initState() {
    super.initState();
    _vfx.addImpactListener(_onVfxImpact);
    // The gold dot and the tags follow what has been seen (new_things_provider).
    ref.listenManual(newThingsSeenProvider, (_, __) {
      if (mounted) setState(() {});
    });
    _panelFxStart();
    // The feedback note's snapshot (fight_snapshot.dart), while open.
    _snapshotHub.attach(this, _snapshotNow);
    final session = ref.read(playerSessionProvider);
    _playerLevel = session.level;
    _newGamePlusCycle = session.newGamePlusCycle;
    _maxMana = session.maxMana;
    _mana = session.mana.clamp(0, _maxMana);
    // The starters unlock by Tower floor (starters_by_floor.dart).
    starterTowerFloor =
        widget.modifiers.tower ? widget.modifiers.towerFloor : 0;
    // The foes' own dice: the screen's hooks (foe_real_dice.dart).
    if (widget.modifiers.foeRealDice) {
      foeRealDiceApi = _foeDiceApi = FoeRealDiceApi(
          changes: _foeDiceTick,
          throws: _foeThrows,
          foesTurn: () => _foeTurn || _foePhase);
    }
    // The fight's own hero words its calling's labels (app_strings.dart).
    _labelCallingBefore = labelCallingOverride;
    labelCallingOverride = session.professionId;
    _labelTowerBefore = labelTower;
    labelTower = widget.modifiers.tower;
    // The Tower's words only for the rules this fight plays (#1876).
    _labelRulesBefore = (
      labelTowerCores,
      labelTowerSpells,
      labelTowerArmour,
      labelTowerPresence
    );
    labelTowerCores = widget.modifiers.towerCarver;
    labelTowerSpells = widget.modifiers.towerKindlerSpells;
    labelTowerArmour = widget.modifiers.armourMeter;
    labelTowerPresence = widget.modifiers.towerPresence > 0;
    _drawer = drawerCoreFor(session.professionId);
    // A climb begun before the Carver's rules keeps the warrior it began
    // with (EncounterModifiers.towerCarver).
    _carver =
        carverCoreFor(session.professionId, tower: widget.modifiers.tower) &&
            (!widget.modifiers.tower || widget.modifiers.towerCarver);
    // The Inker: the rogue's Edge, in a Tower climb on the reworked
    // callings' rules (EncounterModifiers.towerCarver), as the Carver.
    _inker =
        inkerCoreFor(session.professionId, tower: widget.modifiers.tower) &&
            widget.modifiers.towerCarver;
    // The Kindler: the cleric's Watchfire kindled as the die lands, in a
    // Tower climb on the reworked callings' rules, as the Carver.
    _kindler =
        kindlerCoreFor(session.professionId, tower: widget.modifiers.tower) &&
            widget.modifiers.towerCarver;
    if (_kindler) {
      kindlerFireApi = _fireApi = KindlerFireApi(
          fire: () => _core.fire,
          cap: () {
            final hero = _party.where((m) => m.isPlayer);
            return hero.isEmpty
                ? 0
                : (hero.first.maxHealth * watchfireCapShare).round();
          },
          changes: _kindlerTick,
          wardUsed: () => _kindlerWardUsed);
    }
    // The Tracker: the ranger's Aim, in a Tower climb on the reworked
    // callings' rules, as the Carver.
    _tracker =
        trackerCoreFor(session.professionId, tower: widget.modifiers.tower) &&
            widget.modifiers.towerCarver;
    if (_tracker) {
      trackerAimApi = _aimApi = TrackerAimApi(
          aim: () => _trackerAim,
          changes: _trackerTick,
          breathUsed: () => _trackerBreathUsed,
          patienceUsed: () => _trackerPatienceUsed,
          nextScatters: _trackerNextScatters);
    }
    // The peoples' skills (rules 39): the hero's sixth face, its rule.
    _peopleSetup(session.diceSkillAssignments, session.unlockedSkillIds);
    if (_inker) {
      inkerEdgeApi = _edgeApi = InkerEdgeApi(
          edge: () => _inkerEdge,
          changes: _inkerTick,
          quickUsed: () => _inkerQuickUsed);
    }
    if (_carver) {
      _carverFeetOn = carverStarterFor(session.professionId, 'feet');
      _carverPriceOn = carverStarterFor(session.professionId, 'price');
      if (carverBastionFor(session.professionId)) {
        _bastionKit = bastionKitAt(widget.modifiers.towerFloor);
      }
      _carverEdgeOn = carverStarterFor(session.professionId, 'edge');
      carverFuryApi = _furyApi = CarverFuryApi(
          fury: () => _core.fury,
          overflow: () => _carverOverflow,
          canPayPrice: _carverCanPayPrice,
          payPrice: _carverPayPrice,
          canUseArt: _bastionCanUseArt,
          artDud: _bastionArtDudKey,
          useArt: _bastionUseArt,
          isArtUnlocked: (art) {
            final skill = _bastionArt(art);
            return skill != null && _bastionKit.contains(skill);
          },
          changes: _carverTick);
    }
    _drawerStarters = drawerStartersFor(session.professionId);
    _rime = drawerRimeFor(session.professionId);
    // The pool's hooks, for UX-2's mana meter and the tests.
    drawerPoolApi = _poolApi = DrawerPoolApi(changes: _drawerTick);
    // The trial kit: in the Tower, Rime's skills by floor as the sweeps
    // grant them (drawer_rime.dart); elsewhere the whole first build.
    _rimeSkills =
        _rime ? rimeTrialKitAt(widget.modifiers.towerFloor) : const {};
    _ensureEnemiesBuilt();
    // The skill effects in pixel art (see pixel_vfx.dart).
    PixelStrips.preload(allPixelVfxAssets);
    _selectedDiceId = session.equippedDiceId ??
        (session.ownedDiceIds.isNotEmpty ? session.ownedDiceIds.first : null);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    // The dice tumble in 3D for a beat before a roll's result is applied
    // (see Die3D), so a tap reads as "rolling" rather than an instant stat
    // swap; with reduced motion the roll is instant (see _rollDice).
    // With reduced motion the controller would run 20 times faster by itself;
    // the reduced throw (a drop of 200 ms) sets its own length.
    _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      animationBehavior: AnimationBehavior.preserve,
    );
  }

  @override
  void dispose() {
    if (identical(drawerPoolApi, _poolApi)) drawerPoolApi = null;
    if (_furyApi != null && identical(carverFuryApi, _furyApi)) {
      carverFuryApi = null;
    }
    _drawerTick.dispose();
    starterTowerFloor = 0;
    labelCallingOverride = _labelCallingBefore;
    labelTower = _labelTowerBefore;
    labelTowerCores = _labelRulesBefore.$1;
    labelTowerSpells = _labelRulesBefore.$2;
    labelTowerArmour = _labelRulesBefore.$3;
    labelTowerPresence = _labelRulesBefore.$4;
    _carverTick.dispose();
    if (_edgeApi != null && identical(inkerEdgeApi, _edgeApi)) {
      inkerEdgeApi = null;
    }
    _inkerTick.dispose();
    if (_fireApi != null && identical(kindlerFireApi, _fireApi)) {
      kindlerFireApi = null;
    }
    _kindlerTick.dispose();
    if (_aimApi != null && identical(trackerAimApi, _aimApi)) {
      trackerAimApi = null;
    }
    _trackerTick.dispose();
    if (_peopleApi != null && identical(peopleFightApi, _peopleApi)) {
      peopleFightApi = null;
    }
    _peopleTick.dispose();
    if (_foeDiceApi != null && identical(foeRealDiceApi, _foeDiceApi)) {
      foeRealDiceApi = null;
    }
    _foeDiceTick.dispose();
    if (_heldUpright) releaseFightUpright();
    _luckyDieTourTimer?.cancel();
    _foePhaseTimer?.cancel();
    _foeBeatTimer?.cancel();
    _foeReadTimer?.cancel();
    _tapGuard?.cancel();
    _potionArm?.cancel();
    _potionUntap?.call();
    _hurryHintTimer?.cancel();
    _hurryHintUntap?.call();
    _settleTimer?.cancel();
    for (final t in _hpTimers.values) {
      t.cancel();
    }
    _skipFoeBeat();
    _anomalyToastTimer?.cancel();
    _anomalyToastUntap?.call();
    _anomalyToast.dispose();
    _shakeController.dispose();
    _vfx.removeImpactListener(_onVfxImpact);
    _panelFxStop();
    _beats.release();
    _words.dispose();
    _snapshotHub.detach(this);
    _vfx.dispose();
    _rollController.dispose();
    super.dispose();
  }

  /// [child] with the entrance card of the first boss or named foe in this
  /// fight laid over it (hasEntranceCard); none in a test or a lesson.
  Widget _withEntrance(Widget child) {
    // A fight opened again (its die picked again) plays it once only.
    final named =
        widget.reopened || widget.modifiers.isTest || widget.modifiers.tutorial
            ? null
            : widget._allEnemyEntries
                .where((e) => hasEntranceCard(e.key, e.value))
                .firstOrNull;
    if (named == null) return child;
    return FightEntrance(
      enemyId: named.key,
      name: named.value['enemyName']?.toString() ?? named.key,
      line: entranceLine(named.value['description']?.toString() ?? ''),
      boss: isBossEnemy(named.key, named.value),
      child: child,
    );
  }

  /// The direct path's opening (2.10.522): a Tower fight with
  /// [FightScreen.onFirstRoll] starts as it opens, its ground alone shown for
  /// the one frame before; null on every other fight (its pre-battle page).
  Widget? _directStart(
      Map<String, dynamic> skills, Map<String, dynamic> items) {
    if (!_direct) return null;
    if (!_directStartAsked) {
      _directStartAsked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_started) _startFight(skills, items);
      });
    }
    return IgnorePointer(child: _buildBackdrop(veil: 0));
  }

  /// [setState] for the part files: it is @protected, so the extensions
  /// on this state (see fight/) call this instead.
  void _update(VoidCallback fn) {
    setState(fn);
    if (_foeDiceApi != null) _foeDiceTick.value++;
  }

  /// This round's foe throws, in turn order (FoeRealDiceApi.throws).
  List<FoeDieThrowView> _foeThrows() => [
        for (final e in _enemies)
          if (e.pendingMove?.roll case final roll?)
            FoeDieThrowView(
              enemyKey: e.key,
              enemyId: e.enemyId,
              dieId: roll.dieId,
              face: roll.face,
              faceType: roll.faceType,
              step: _foeActing == e.key
                  ? FoeDieStep.acting
                  : _foeActed.contains(e.key) || e.pendingSpent
                      ? FoeDieStep.done
                      : FoeDieStep.landed,
            ),
      ];

  /// Members stunned when this round began. Their stun counts down at the
  /// start of the round (a one-turn stun is gone by the time the dice
  /// roll), so without this they would roll anyway -- they sit the whole
  /// round out instead, and their effects aren't ticked a second time.
  Set<String> _sittingOut = {};

  /// Why the player sits this round out (the words' key: stunned or frozen),
  /// or null: said in the die's place while nobody can roll (#1842).
  String? _roundLostWord;

  @override
  Widget build(BuildContext context) =>
      // The hero's native figure for the heads on the fight's cards (a Tower
      // or Descent fight under the peoples' rules).
      NativeHeroScope(figure: _nativeHero(), child: _buildFight(context));

  Widget _buildFight(BuildContext context) {
    final diceAsync = ref.watch(localizedDbProvider(diceSchema));
    final skillsAsync = ref.watch(localizedDbProvider(skillsSchema));
    final itemsAsync = ref.watch(localizedDbProvider(itemsSchema));
    final companionsAsync = ref.watch(localizedDbProvider(companionsSchema));
    final racesAsync = ref.watch(localizedDbProvider(racesSchema));
    final professionsAsync = ref.watch(localizedDbProvider(professionsSchema));
    final gameConfigAsync = ref.watch(gameConfigProvider);
    final spellsAsync = ref.watch(localizedDbProvider(spellsSchema));
    final itemSetsAsync = ref.watch(localizedDbProvider(itemSetsSchema));
    final housesAsync = ref.watch(localizedDbProvider(housesSchema));
    final skillTreesAsync = ref.watch(gameDbProvider(skillTreesSchema));
    final signsAsync = ref.watch(gameDbProvider(signsSchema));
    // The titles worn and the Sworn boons lend their effects too.
    final titlesAsync = ref.watch(gameDbProvider(titlesSchema));
    final factionsAsync = ref.watch(gameDbProvider(factionsSchema));
    // One of the last battles (v1.196): the sub-clans, for the Host's
    // Houses. Any other fight waits for nothing more.
    final subclansAsync = widget.modifiers.hostFight
        ? ref.watch(gameDbProvider(subclansSchema))
        : null;
    final session = ref.watch(playerSessionProvider);
    _companionsAutoAim = ref.watch(companionAutoTargetProvider);

    final dice = diceAsync.value;
    final skills = skillsAsync.value;
    final items = itemsAsync.value;
    final companions = companionsAsync.value;
    final races = racesAsync.value;
    final professions = professionsAsync.value;
    final gameConfig = gameConfigAsync.value;
    final spellsDb = spellsAsync.value;
    final itemSetsDb = itemSetsAsync.value;
    final houses = housesAsync.value;
    final skillTrees = skillTreesAsync.value;
    final signsDb = signsAsync.value;
    final titlesDb = titlesAsync.value;
    final factionsDb = factionsAsync.value;
    final subclansDb =
        subclansAsync == null ? const <String, dynamic>{} : subclansAsync.value;

    if (dice == null ||
        skills == null ||
        items == null ||
        companions == null ||
        races == null ||
        professions == null ||
        gameConfig == null ||
        spellsDb == null ||
        itemSetsDb == null ||
        houses == null ||
        skillTrees == null ||
        signsDb == null ||
        titlesDb == null ||
        factionsDb == null ||
        subclansDb == null) {
      final error = diceAsync.error ??
          skillsAsync.error ??
          itemsAsync.error ??
          companionsAsync.error ??
          racesAsync.error ??
          professionsAsync.error ??
          gameConfigAsync.error ??
          spellsAsync.error ??
          itemSetsAsync.error ??
          housesAsync.error ??
          skillTreesAsync.error ??
          signsAsync.error ??
          titlesAsync.error ??
          factionsAsync.error ??
          subclansAsync?.error;
      return Scaffold(
        appBar: AppBar(
          title: Text('${tr(ref, 'fight_prefix')}: ${_battleTitle()}'),
        ),
        body: Center(
          child: error != null
              ? Text('${tr(ref, 'failed_to_load_dice')}: $error')
              : const InkLoading(centered: false),
        ),
      );
    }

    // The tables are parsed and the party built once, on the first build
    // with every table in: the fight rebuilds on every roll and log line,
    // and none of this changes during it (_ensurePartyBuilt keeps the
    // first party).
    if (!_partyBuilt) {
      _itemSets = parseItemSets(itemSetsDb);
      final clanData = ClanData(
          factions: parseFactions(factionsDb),
          subclans: parseSubclans(subclansDb),
          titles: parseTitles(titlesDb));
      // One of the last battles (v1.196, see throne.dart): the Host fights
      // beside the party, its effects through the signs' machinery.
      if (widget.modifiers.hostFight) {
        _hostData = clanData;
        _host = fieldedHost(
            politics: session.politics,
            data: clanData,
            signPatrons: session.signPatronsThisLife);
      }
      _ensurePartyBuilt(session, companions, races, professions, gameConfig,
          items, _itemSets, houses, dice, skillTrees, skills, signsDb, [
        ...clanEffectsFor(
          activeTitleId: session.activeTitleId,
          heldTitleIds: session.heldTitleIds,
          swornBoonIds: session.swornBoonIds,
          swornFactionId: session.politics.swornFactionId,
          data: clanData,
        ),
        ...hostEffects(_host, clanData),
        // A temple's blessing (temple.dart), a fight of it spent at the start.
        if (!widget.modifiers.isTest)
          ...activeBlessingEffects(
              blessingFights: session.blessingFights,
              blessingClan: session.blessingClan,
              data: clanData),
      ]);
      _spells = {
        ...parseSpells(spellsDb),
        // Rime's spells (drawer_rime.dart), offered to no calling.
        if (_rime) ...rimeSpells,
      };
    }

    // Once the fight has begun, back is no way out of it: a fight in
    // progress must be finished, and a finished one is left through
    // [_leaveFight], so a loss always counts (its story branch and, with
    // permadeath on, the death) and a win is never walked away from before
    // the story records it.
    return PopScope(
      // The practice is a lesson: back leaves it at any time, as Skip does.
      canPop: !_started ||
          widget.modifiers.practice ||
          // The direct path: Back until the first roll (or an ambush's
          // first blow), nothing spent.
          (widget.onFirstRoll != null && !_committed),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_over) {
          _leaveFight();
          return;
        }
        showImmersiveNotice(
          context,
          icon: Icons.sports_martial_arts,
          // The Tower has no way out of a fight: it says so.
          message: tr(
              ref,
              widget.modifiers.tower
                  ? towerKeyFor('tower_no_retreat',
                      descent: ref.read(towerProvider).value?.run?.isDescent ??
                          false)
                  : 'fight_not_over_notice'),
          duration: noticeStay(const Duration(milliseconds: 2200)),
        );
      },
      child: Scaffold(
        appBar: (_colossus != null || _simple) && (_started || _direct)
            ? null
            : AppBar(
                title: _buildTitle(),
                actions: [
                  if (_canRetreat)
                    IconButton(
                      icon: const Icon(Icons.directions_run),
                      tooltip: tr(ref, 'retreat_button'),
                      onPressed: _rolling ? null : _retreat,
                    ),
                  // Edit mode only: skip a fight while testing the story. In the
                  // Tower and the Descent, only when edit mode was turned on in
                  // Settings (appEditChosenProvider): a player never sees it.
                  if (ref.watch(appModeProvider) == AppMode.edit &&
                      (!widget.modifiers.tower ||
                          ref.watch(appEditChosenProvider)) &&
                      !_over)
                    IconButton(
                      icon: const Icon(Icons.emoji_events_outlined),
                      tooltip: tr(ref, 'edit_auto_win_tooltip'),
                      onPressed:
                          _rolling ? null : () => _autoWin(skills, items),
                    ),
                  // The Tower's fight keeps the feedback button in its header.
                  if (widget.modifiers.tower) const FeedbackSlot(),
                ],
              ),
        extendBodyBehindAppBar:
            (_colossus != null || _simple) && (_started || _direct),
        body: _withEntrance(_victoryTapArea(!_started
            ? _directStart(skills, items) ??
                _buildSetup(dice, skills, items, session)
            : _colossus != null
                ? FightNoticeScope(
                    show: _fightNoticeShow,
                    child: _buildColossusBattle(dice, skills, items, session))
                : _simple
                    ? FightNoticeScope(
                        show: _fightNoticeShow,
                        child: _buildSimpleBattle(dice, skills, items, session))
                    : _buildBattle(dice, skills, items, session))),
      ),
    );
  }
}
