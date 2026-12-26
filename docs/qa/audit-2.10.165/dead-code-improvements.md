# Dead code and improvements: audit of `main` at v2.10.165 (`ec1ed45b5`), 2026-12-05

Read-only. Nothing in the repository was edited. Scripts and raw outputs are in `/tmp/claude-0/-home-user-NarrativeApp/84491416-0bd1-56b3-939c-5ed3b5e40689/scratchpad/`
(`reach.py`, `strs.py`/`strs2.py`/`strs3.py`, `assets.py`, `gd.py`, `rep.py`, and their `.txt`/`.json` results).
The repo's own scans (`tool/qa_unused.py`, `qa_unused_strings.py`, `qa_unused_assets.py`, `qa_unused_fields.py`, `qa_size.py`, `qa_xref_audit.py`) were rerun too; where they and my scripts disagree, it is said below.

Not repeated here: what `docs/qa/code-cleanup-plan.md` already lists as done (waves 1, 2, 2b) or open and unchanged (3b UI duplicates, 3c simulator constants, 4 big-file splits). The six leftovers of its section 6 (`leadingClanProvider`, `snowMiddles`, `uiSkyProvider`, `towerOnBand`, `buyAtStall`, `levelUpLabelKey`) are gone from `lib/` and `test/`.

## Summary

| Category | Proven | Probably, needs the owner |
|---|---|---|
| 1. Dead symbols (no reference anywhere) | **2** (44 lines) | |
| 1. Test-only code (unreachable from `main()`, held only by tests) | **97 symbols, 1,639 lines** outside the simulators (18 of them, 174 lines, carry `@visibleForTesting` on purpose); two whole files: `tower_dice_panel.dart` (274) and the flat `PolyDie` (434) | Tower bot and records (50 symbols, 1,484 lines) and `simulatePlaythroughs` (220): test entry points by design, but they live in `lib/` |
| 2. Switches that are constant `false` | 3 with no way to turn them on (`towerPoolTrimLive`, `towerPouchBetterGiftFirst`, `towerPouchGearCard`), about 70 lines behind them | **one bug**: the clan-rank Settings row does not reach two screens (the oath sheet at the start, the Clans tab), about 420 lines unreachable in the shipped build |
| 3. Unused strings | **39 keys, 159 lines** (the repo tool reports 14, 4 of them wrongly) | 5 keys read only by a test |
| 4. Assets | 0 unused pictures; 2 pubspec entries on empty folders; 7 pubspec entries on folders holding only a README | 54 source pictures under `assets/` that the build does not ship (known since v1.611, still there) |
| 5. Gamedata nothing can reach | **0** skills, items, enemies, dice, spells | `factions.json` `_newKinds`: a 3.9 KB design note shipped as data |
| 6. Tests | 2 identical test bodies; 4 tests of `chapter_one_test` repeated by `story_rules_test` | 68 files (183 tests) skipped on every CI run (picture generators); 6 test files that test only dead code |
| 7. Unused dependencies | **0** of 8 (+2 dev) | |

## 1. Dead and test-only code

### Method
`reach.py`: every top-level declaration of `lib/` (private ones too) and every class member is a node; a node is alive when its name is used by a live node, starting from `main()` in `lib/main.dart` (the only entry point: `grep -rn "void main" lib`; no `tool/*.dart`). Tests do not keep anything alive. Comments and strings are blanked, interpolated code kept (the repo's `qa_dart_scan.strip_code`). `@override` members, constructors, fields and enum values live with their class. 11,182 nodes, 11,016 live, **149 unreachable, 3,343 lines**.
Limit: a name is matched, not a receiver, so two members with the same name hide each other. The script can miss dead members; it does not invent them. Fields and enum values are not judged.
Each row below was then checked with `grep -rnw <name> lib test tool`.

### 1a. Proven dead (no reference in `lib/`, `test/` or `tool/` but the declaration)

| Where | Name | Lines | Owner | Evidence | Priority |
|---|---|---|---|---|---|
| `lib/data/tower/tower_rare_cards.dart:377` | `towerIsFillerLoot` | 8 | Core (Cleanup removes) | `grep -rnw towerIsFillerLoot lib test tool` = 1 hit, the declaration. Never called since it was added in v2.10.86 (1 December) | Low |
| `lib/screens/tower/ink/ink_kit.dart:373` | `InkSplashPainter` | 36 | UX (Cleanup removes) | 3 hits, all inside the class. Its last use went with v2.10.111 (3 December, targeting on the figures) | Low |

Dead because their only caller is test-only code (they go with it, section 1b): `paintDieHalo` (`lib/widgets/die_art.dart:59`, 21 lines, only `poly_die.dart:414`), `inkDieSkinLit` (`lib/screens/tower/ink/ink_dice.dart:10`, only `tower_dice_panel.dart:268`), `_statAbbrevKey` (`lib/data/stat_pick_text.dart:100`, 12 lines, only `statPickEffect`), `_towerLeadingClanMinStanding` (`lib/data/tower/tower_run.dart:1863`, only `towerLeadingClan`), `towerBotFuseWorth` and `towerBotGamblesFreely` (`tower_rare_cards.dart:505,540`, 38 lines, only the bot).

### 1b. Test-only code: the big ones (proven: nothing reachable from `main()` uses them)

| What | Where | Lines | Owner | Evidence | Tests that hold it | Priority |
|---|---|---|---|---|---|---|
| The flat polygon die `PolyDie`, `_PolyDiePainter`, `_Facet.centroid`, `_cornersOf`, `_solids`, `_FrontSpot`, plus `paintDieHalo` | `lib/widgets/poly_die.dart:71-599`, `die_art.dart:59` | 434 | UX | `grep -rn "PolyDie(" lib` outside the file = 0. Replaced by the 3D solids in v1.952 (12 November); the file is still imported for `DieShape` and the roll durations | `poly_die_test` (6 of 9 tests), `ux_die_tile_test`, `ux_die_same_look_test`, `ux_die_solids_test`, `ux_die_cost_test`, `ux_dice3d_shots_test`, `dice_loadout_test`, `qa_smoke_l3_test` (1 each) | **High** (largest dead widget) |
| The Tower's "Your dice" panel: `TowerDicePanel`, `_TowerDicePanelState`, `_InkDie` | `lib/screens/tower/tower_dice_panel.dart` (whole file) | 274 | UX (shared Tower screen) | No file of `lib/` imports it (import scan); last use removed by v2.10.139 (4 December). Takes `TowerController.markDieSeen` (`tower_providers.dart:408`, 10 lines), `towerMarkDieSeen` (`tower_dice.dart:97`) and `inkDieSkinLit` with it; string `tower_dice_title` is already unread | `ux_tower_dice_panel_test`, `ux_tower_ink_pr2_shots_test`, `tower_dice_choice_test` | **High** |
| `TowerChoiceOutcome`, `towerChoiceOutcomesOf`, `towerOptionOutcomesOf` | `lib/data/tower/tower_event_outcomes.dart:65-244` | 181 of 244 | Core | Only `towerCheckResultOf` of that file is imported (`tower_event_card.dart:9`) | `tower_check_plumbing_test` (6 of 10 tests), `tower_event_modal_test` | Medium |
| `statPickEffect`, `statPreviewLabelKeys`, `_statAbbrevKey` | `lib/data/stat_pick_text.dart:100-209` | 53 | Core | 1 hit each in `lib/` | `stat_pick_preview_test` | Medium |
| `unresolvedPlaceholdersIn`, `unresolvedPlaceholders` | `lib/data/description_text.dart:83`, `text_placeholders.dart:50` | 35 | Core | 1 hit each in `lib/` | `text_placeholders_test` (3 of 7): a data lint, could live in `test/` | Low |
| `eventVariantFor`, `eventDue` | `lib/data/politics_events.dart:991,1001` | 28 | Core | 1 hit each in `lib/` | `politics_events_test`, `clan_power_moves_test` | Medium (is the live path tested?) |
| `towerLeadingClan` (+ its constant) | `lib/data/tower/tower_run.dart:1843` | 25 | Core | 1 hit in `lib/` | `leading_clan_test` (**all 3 tests: the file tests only dead code**), `qa_tower_clan_offers_test` | Medium |
| `towerRankUpFor` | `lib/data/tower/tower_rewards.dart:130` | 15 | Core | lib hits are comments | `tower_rank_up_test` (7 of 14) | Medium |
| `storyChartProvider`, `worldLegPathProvider`, `worldLegPathForScenes` | `lib/providers/travel_history_provider.dart:32,41`, `lib/data/world_leg_path.dart:206` | 28 | Core | providers read by no widget | `travel_history_test`, `world_leg_path_test`, `alster_one_place_test` | Medium |
| `RegionStrips.stripOf/positionOfNode/positionOfStop` | `lib/data/region_strip.dart:235-262` | 18 | Core | | `region_strip_test` (5 of 9) | Low |
| `CityPlanRecord.districtAt`, `pointInPolygonOffsets` | `lib/data/city_plan_record.dart:258,545` | 22 | Maps | | `city_plan_record_test`, `town_services_test` | Low |
| `storyEmptyLands`, `storyArchipelagoLands` | `lib/data/chart_story.dart:1452,1523` | 26 | Maps | | `chart_sphere_world_test` | Low |

### 1c. Simulators that live in `lib/` but only tests run (probably by design: the owner decides)

| What | Where | Lines | Owner | Note |
|---|---|---|---|---|
| The Tower bot (`playTowerRun`, `playTowerBatch`, `towerBot*`, 38 symbols) | `lib/data/tower/tower_bot.dart` (whole file; nothing in `lib/` imports it) | 1,169 of 1,245 | Core | Used by 40 test files. Release builds tree-shake it, so the cost is reading and analysis time, not the APK. Could move to `test/support/` |
| The bot's records and hooks | `lib/data/tower/tower_records.dart` (imported only by the bot) | 315 | Core | same |
| `simulatePlaythroughs`, `SimRunSummary` | `lib/screens/playthrough_simulator/sim_engine.dart:2600,2664` | 220 | Core | the plan already says keep |

### 1d. Every unreachable symbol outside the simulators (97)

`@vFT` = annotated `@visibleForTesting` (kept as a test lens on purpose).

| Where | Name | Kind | Lines | Owner | @vFT | Tests that name it |
|---|---|---|---|---|---|---|
| `lib/combat/duo_techniques.dart:81` | `DuoTechnique.involves` | method | 3 | Core |  | dice_rules_test.dart, vica_test.dart |
| `lib/combat/fight_tips.dart:59` | `allFightTipIds` | var | 11 | Core |  | fight_tips_test.dart |
| `lib/combat/ship_battle.dart:480` | `ShipBattleRules.classic` | static | 13 | Core |  | ship_battle_balance_test.dart, ship_battle_fixes_test.dart, ship_battle_test.dart +1 |
| `lib/combat/skill_vfx.dart:105` | `authorableVfxIds` | var | 6 | UX |  | combat_vfx_test.dart |
| `lib/combat/specialisations.dart:105` | `isMainSpec` | function | 4 | Core | yes | spec_variants_test.dart, specialisations_test.dart, weak_links_test.dart |
| `lib/data/ally_acknowledgments.dart:808` | `acknowledgedNodeIds` | var | 10 | Core |  | french_address_test.dart, narration_test.dart |
| `lib/data/chapter_goals.dart:103` | `ChapterFightFacts.weaknessStruck` | getter | 3 | Core |  | chapter_goals_test.dart |
| `lib/data/chart_story.dart:1452` | `storyEmptyLands` | var | 11 | Maps |  | chart_sphere_world_test.dart |
| `lib/data/chart_story.dart:1523` | `storyArchipelagoLands` | var | 15 | Maps |  | chart_sphere_world_test.dart |
| `lib/data/city_camera.dart:70` | `CityChartCamera.shots` | getter | 5 | Maps |  | city_camera_test.dart, district_places_view_test.dart, epilogue_map_screen_test.dart +134 |
| `lib/data/city_plan_record.dart:258` | `CityPlanRecord.districtAt` | method | 10 | Maps |  | city_plan_record_test.dart, town_services_test.dart, tool/city_plans/town_service_pins.dart |
| `lib/data/city_plan_record.dart:545` | `pointInPolygonOffsets` | function | 12 | Maps |  | city_plan_record_test.dart, town_services_test.dart |
| `lib/data/companion_remarks.dart:582` | `RemarkBook.choiceKeys` | getter | 3 | Core |  | companion_remarks_test.dart |
| `lib/data/companion_remarks.dart:585` | `RemarkBook.choiceLinesOf` | method | 7 | Core |  | companion_remarks_test.dart |
| `lib/data/description_text.dart:83` | `unresolvedPlaceholdersIn` | function | 29 | Core |  | text_placeholders_test.dart |
| `lib/data/expedition_kinds.dart:592` | `kindSceneKeys` | function | 10 | Core | yes | expedition_kinds_test.dart |
| `lib/data/origin_stories.dart:1051` | `originMarkRaces` | var | 3 | Core |  | origin_stories_test.dart |
| `lib/data/origin_stories.dart:1054` | `originCallingProfessions` | var | 4 | Core |  | origin_stories_test.dart |
| `lib/data/politics_events.dart:991` | `eventVariantFor` | function | 10 | Core | yes | politics_events_test.dart, throne_test.dart |
| `lib/data/politics_events.dart:1001` | `eventDue` | function | 18 | Core | yes | clan_power_moves_test.dart, politics_events_test.dart |
| `lib/data/region_strip.dart:235` | `RegionStrips.stripOf` | method | 3 | Core |  | region_strip_test.dart |
| `lib/data/region_strip.dart:248` | `RegionStrips.positionOfNode` | method | 8 | Core |  | region_strip_test.dart |
| `lib/data/region_strip.dart:256` | `RegionStrips.positionOfStop` | method | 7 | Core |  | region_strip_test.dart |
| `lib/data/sim_combat.dart:1121` | `SimFightOutcome.spellHealed` | getter | 4 | Core |  | qa_heal_rules_sim_test.dart, sim_heals_test.dart |
| `lib/data/stat_pick_text.dart:100` | `_statAbbrevKey` | function | 12 | Core |  | **none** |
| `lib/data/stat_pick_text.dart:137` | `statPickEffect` | function | 20 | Core | yes | stat_pick_preview_test.dart, stat_scale_test.dart |
| `lib/data/stat_pick_text.dart:189` | `statPreviewLabelKeys` | var | 21 | Core |  | stat_pick_preview_test.dart |
| `lib/data/sub_node_engine.dart:690` | `SubNodeEngine.resetFlavorMemory` | method | 4 | Core | yes | sub_node_engine_test.dart |
| `lib/data/text_placeholders.dart:50` | `unresolvedPlaceholders` | function | 6 | Core |  | text_placeholders_test.dart |
| `lib/data/tower/tower_coins.dart:543` | `towerShopMarksTotal` | var | 4 | Core |  | tower_coins_test.dart |
| `lib/data/tower/tower_dice.dart:97` | `towerMarkDieSeen` | function | 5 | Core |  | tower_dice_choice_test.dart |
| `lib/data/tower/tower_event_outcomes.dart:65` | `TowerChoiceOutcome` | class | 55 | Core |  | tower_check_plumbing_test.dart |
| `lib/data/tower/tower_event_outcomes.dart:120` | `towerChoiceOutcomesOf` | function | 101 | Core |  | tower_check_plumbing_test.dart, tower_event_modal_test.dart |
| `lib/data/tower/tower_event_outcomes.dart:221` | `towerOptionOutcomesOf` | function | 25 | Core |  | tower_event_modal_test.dart |
| `lib/data/tower/tower_events.dart:658` | `towerStoreKindOf` | function | 9 | Core |  | qa_tower_coin_screens_test.dart, qa_tower_coins_test.dart, tower_coin_sink_test.dart +10 |
| `lib/data/tower/tower_events.dart:767` | `towerStoreClanOf` | function | 9 | Core | yes | qa_tower_coins_test.dart, tower_coin_sink_test.dart, tower_events_test.dart +2 |
| `lib/data/tower/tower_events.dart:1099` | `towerParleyClanOf` | function | 17 | Core | yes | tower_events_test.dart, tower_parley_card_test.dart, tower_rules12_test.dart +1 |
| `lib/data/tower/tower_floors.dart:310` | `towerForgetFloors` | function | 3 | Core | yes | tower_floors_cache_test.dart |
| `lib/data/tower/tower_gear_choice.dart:158` | `towerBotGear` | function | 8 | Core |  | tower_rules7_test.dart |
| `lib/data/tower/tower_hero.dart:78` | `TowerData.tableNames` | static | 16 | Core |  | support/tower_data.dart, tower_dice_choice_test.dart |
| `lib/data/tower/tower_pouch.dart:93` | `towerPouchOathPaceAsBuilt` | var | 4 | Core |  | tower_pouch_test.dart |
| `lib/data/tower/tower_pouch.dart:447` | `TowerPouch.isGamble` | getter | 2 | Core |  | tower_pouch_test.dart |
| `lib/data/tower/tower_pouch.dart:731` | `towerGambleHintAt` | function | 20 | Core |  | tower_pouch_test.dart |
| `lib/data/tower/tower_progress.dart:272` | `TowerProgress.marksToBuyAll` | getter | 11 | Core |  | tower_coins_test.dart |
| `lib/data/tower/tower_progress.dart:297` | `TowerProgress.heatsOpen` | getter | 4 | Core |  | qa_tower_heat_test.dart, tower_heat_test.dart |
| `lib/data/tower/tower_progress.dart:480` | `towerAllUnlocked` | var | 4 | Core |  | qa_tower_audit_test.dart, qa_tower_coins_test.dart, qa_tower_dead_cards_test.dart +36 |
| `lib/data/tower/tower_rare_cards.dart:123` | `towerRareCardIds` | var | 8 | Core |  | qa_tower_audit_test.dart, tower_rules10_test.dart, ux_tower_rare_faces_test.dart |
| `lib/data/tower/tower_rare_cards.dart:377` | `towerIsFillerLoot` | function | 8 | Core |  | **none** |
| `lib/data/tower/tower_rare_cards.dart:478` | `towerBotRareChoice` | function | 27 | Core |  | support/tower_sweep.dart |
| `lib/data/tower/tower_rare_cards.dart:505` | `towerBotFuseWorth` | function | 35 | Core |  | **none** |
| `lib/data/tower/tower_rare_cards.dart:540` | `towerBotGamblesFreely` | function | 3 | Core |  | **none** |
| `lib/data/tower/tower_recap.dart:355` | `towerRecapHintIds` | var | 7 | Core |  | tower_recap_test.dart |
| `lib/data/tower/tower_rewards.dart:130` | `towerRankUpFor` | function | 15 | Core |  | tower_rank_up_test.dart |
| `lib/data/tower/tower_run.dart:485` | `TowerRun.oathsLeft` | getter | 3 | Core |  | qa_tower_screens_152_test.dart, tower_clan_offers_test.dart, tower_oaths_test.dart +3 |
| `lib/data/tower/tower_run.dart:1699` | `towerOathDue` | function | 10 | Core |  | tower_clan_offers_test.dart |
| `lib/data/tower/tower_run.dart:1843` | `towerLeadingClan` | function | 20 | Core |  | leading_clan_test.dart, qa_tower_clan_offers_test.dart |
| `lib/data/tower/tower_run.dart:1863` | `_towerLeadingClanMinStanding` | var | 5 | Core |  | **none** |
| `lib/data/training.dart:22` | `trainingStats` | var | 12 | Core |  | stat_picks_test.dart, training_test.dart |
| `lib/data/world_leg_path.dart:206` | `worldLegPathForScenes` | function | 11 | Core |  | alster_one_place_test.dart, saltmouth_one_place_test.dart, world_leg_path_test.dart |
| `lib/providers/session_skills_combat.dart:378` | `_SkillsCombatActions.markChapterChestGiven` | method | 9 | Core |  | chapter_goals_test.dart |
| `lib/providers/travel_history_provider.dart:32` | `storyChartProvider` | var | 9 | Core |  | travel_history_test.dart, world_leg_path_test.dart |
| `lib/providers/travel_history_provider.dart:41` | `worldLegPathProvider` | var | 8 | Core |  | world_leg_path_test.dart |
| `lib/screens/land_crossing_screen.dart:310` | `_LandCrossingScreenState.debugTravelling` | getter | 3 | Core/UX (shared screen) | yes | crossing_strip_path_test.dart |
| `lib/screens/land_crossing_screen.dart:313` | `_LandCrossingScreenState.debugLeaveDay` | method | 4 | Core/UX (shared screen) | yes | crossing_strip_path_test.dart |
| `lib/screens/story_node_editor_screen.dart:396` | `debugEditorRoundTrip` | function | 8 | Core/UX (shared screen) | yes | harbour_test.dart, story_editor_roundtrip_test.dart |
| `lib/screens/tower/ink/ink_dice.dart:10` | `inkDieSkinLit` | var | 3 | UX |  | **none** |
| `lib/screens/tower/ink/ink_kit.dart:373` | `InkSplashPainter` | class | 36 | UX |  | **none** |
| `lib/screens/tower/ink/ink_season_settle.dart:68` | `InkSeasonSettleState.knocking` | getter | 3 | UX |  | ux_ink_wear_test.dart, ux_tower_settle_test.dart |
| `lib/screens/tower/ink/ink_seed.dart:35` | `inkContrast` | function | 14 | UX |  | ux_ink_wear_test.dart |
| `lib/screens/tower/ink/ink_snowfall.dart:60` | `SnowField.edgeCount` | getter | 3 | UX |  | ux_snowfall_test.dart |
| `lib/screens/tower/ink/ink_weather.dart:498` | `InkWeatherPieceState.snowField` | getter | 2 | UX |  | ux_snowfall_test.dart |
| `lib/screens/tower/ink/ink_weather.dart:601` | `InkWeatherPieceState.knocking` | getter | 2 | UX |  | ux_ink_wear_test.dart, ux_tower_settle_test.dart |
| `lib/screens/tower/ink/ink_weather.dart:758` | `InkSkyPainter.capBounds` | method | 5 | UX |  | ux_ink_wear_test.dart |
| `lib/screens/tower/tower_card_art.dart:45` | `towerCardsDir` | var | 1 | UX (shared screen) |  | qa_tower_card_keys_test.dart, ux_tower_card_art_test.dart |
| `lib/screens/tower/tower_card_art.dart:53` | `towerCardStamp` | var | 3 | UX (shared screen) |  | qa_tower_card_keys_test.dart, ux_tower_card_art_test.dart |
| `lib/screens/tower/tower_dice_panel.dart:22` | `TowerDicePanel` | class | 20 | UX (shared screen) |  | ux_tower_dice_panel_test.dart, ux_tower_ink_pr2_shots_test.dart |
| `lib/screens/tower/tower_dice_panel.dart:42` | `_TowerDicePanelState` | class | 176 | UX (shared screen) |  | **none** |
| `lib/screens/tower/tower_dice_panel.dart:218` | `_InkDie` | class | 57 | UX (shared screen) |  | **none** |
| `lib/screens/tower/tower_peaceful_cards.dart:45` | `towerNpcNames` | var | 14 | UX (shared screen) |  | tower_npc_figures_test.dart, ux_tower_art_wiring_test.dart |
| `lib/screens/tower/tower_providers.dart:408` | `TowerController.markDieSeen` | method | 10 | UX (shared screen) |  | tower_dice_choice_test.dart |
| `lib/utils/slow_frames.dart:62` | `SlowFrameMeter.running` | getter | 3 | UX |  | slow_frames_test.dart |
| `lib/widgets/chart_map_painter.dart:867` | `ChartMapPainter.debugSkinCount` | getter | 8 | Maps | yes | chart_sphere_test.dart |
| `lib/widgets/city_chart/city_chart_view.dart:531` | `_CityChartViewState.debugNames` | method | 18 | Maps | yes | town_chart_names_test.dart |
| `lib/widgets/city_chart/city_chart_view.dart:549` | `_CityChartViewState.debugBanner` | method | 8 | Maps | yes | town_chart_names_test.dart |
| `lib/widgets/city_chart/city_chart_view.dart:557` | `_CityChartViewState.debugPinCentre` | method | 15 | Maps | yes | city_chart_live_test.dart, city_chart_pins_test.dart, city_chart_test.dart |
| `lib/widgets/die_3d.dart:115` | `dieResetQuality` | function | 7 | UX | yes | qa_dice_all_solid_test.dart, ux_die_same_look_test.dart |
| `lib/widgets/die_art.dart:59` | `paintDieHalo` | function | 21 | UX |  | **none** |
| `lib/widgets/journey_world_map.dart:36` | `journeyGlobeOf` | function | 8 | Maps | yes | journey_levels_test.dart, map_ladder_test.dart, map_readability_test.dart +1 |
| `lib/widgets/poly_die.dart:71` | `_Facet.centroid` | getter | 13 | UX |  | **none** |
| `lib/widgets/poly_die.dart:194` | `_cornersOf` | function | 13 | UX |  | **none** |
| `lib/widgets/poly_die.dart:207` | `_solids` | var | 5 | UX |  | **none** |
| `lib/widgets/poly_die.dart:219` | `PolyDie` | class | 131 | UX |  | dice_loadout_test.dart, poly_die_test.dart, qa_dice_all_solid_test.dart +6 |
| `lib/widgets/poly_die.dart:350` | `_FrontSpot` | typedef | 2 | UX |  | **none** |
| `lib/widgets/poly_die.dart:352` | `_PolyDiePainter` | class | 249 | UX |  | **none** |
| `lib/widgets/side_view/desert_kit.dart:150` | `hasWalkSprite` | function | 4 | UX |  | walk_party_view_test.dart |
| `lib/widgets/side_view/world_camera.dart:72` | `WorldCamera.seams` | getter | 4 | UX |  | world_camera_test.dart |
| `lib/widgets/side_view/world_camera.dart:93` | `WorldCamera.windowAt` | method | 7 | UX |  | world_camera_test.dart |

`docs/qa/code-cleanup/test-only-symbols.md` is stale (generated at v1.649): it lists none of `PolyDie`, `TowerDicePanel`, `towerChoiceOutcomesOf`, `towerLeadingClan`, `towerRankUpFor`.

## 2. Feature switches

All boolean switches: `grep -rnE "const bool \w+ = (false|true);" lib`. 28 found, 7 are `false`. Each is read through a getter `xOn => xOverride ?? xLive` and copied into the `TowerRun` when a climb begins.

| Switch | Where | Off since | Can the player turn it on? | Code behind it | Owner | Verdict |
|---|---|---|---|---|---|---|
| `towerPoolTrimLive` | `lib/data/tower/tower_rare_cards.dart:453` | v2.10.86, 1 December (never on) | **No** (no provider, no Settings row; `towerPoolTrimOverride` is set only by 1 test) | the set `towerPoolTrim` (`:402`, about 50 lines) and one line in `tower_hero.dart:626` | Core | Dead in the build. The comment says "measured, they are rare, not filler": a decided no; remove or keep as a note |
| `towerPouchBetterGiftFirst` | `lib/data/tower/tower_pouch.dart:131` | v2.10.62, 1 December (never on) | **No** | about 10 lines at `:960-970` | Core | Dead in the build ("the user's call") |
| `towerPouchGearCard` | `lib/data/tower/tower_pouch.dart:228` | v2.10.72, 1 December | **No** (plain const, not even an override) | the gear weight of a clan pouch (`:1049`); `gearCard()` stays reachable as a fallback | Core | A constant, not a switch |
| `towerRiskyGambleLive` | `lib/data/tower/tower_rules4.dart:91` | v2.10.127, 3 December | Yes: Settings row, `towerRiskyGambleProvider` | 5 sites, 3 files | Core | Alive (a trial waiting for the user) |
| `towerPresenceLive` | `lib/data/tower/tower_presence.dart:18` | v2.10.130, 3 December | Yes: `towerPresenceProvider` | file of 35 lines + 6 sites | Core | Alive (trial). Its string `tower_presence_line` is unread |
| `towerCoinSinkLive` | `lib/data/tower/tower_coin_sink.dart:27` | v2.10.131, 3 December | Yes: `towerCoinSinkProvider` | file of 149 lines + 6 sites | Core | Alive (trial) |
| `towerClanRankLive` | `lib/data/tower/tower_clan_rank.dart:23` | v2.10.160, 4 December | **Partly**: see below | `tower_clan_rank.dart` (110), `tower_clan_rank_view.dart` (418) | Core + UX | **Probable bug** |

**Probable bug, High (Core, with UX).** The Settings row `tower_clan_rank_setting` (`lib/screens/settings_screen.dart:570`) sets `towerClanRankProvider`, and `TowerController.start` reads it (`tower_providers.dart:300,559`). But two screens read the constant getter instead of the provider:
- `lib/screens/tower/tower_start_screen.dart:118` `if (towerClanRankOn && progress != null)`: the oath sheet (`showTowerSwornSheet`) before a climb;
- `lib/screens/tower/tower_marks_shop.dart:35` `if (towerClanRankOn) 'tower_clans_tab'`: the Clans tab (`TowerClansTab`).
`towerClanRankOn` is `towerClanRankOverride ?? towerClanRankLive`, the override is `@visibleForTesting` and set only in `test/` (`grep -rn "towerClanRankOverride\s*=" lib` = 0). So with the trial switched on in Settings the climb keeps its ranks (the end card and the event card show them, `run.clanRank`), but the player never sees the Clans tab nor the oath choice that v2.10.164 ("clan rank screens") shipped. The tests pass because they set the override. Either intended (screens hidden until the trial goes live) or a miss: Core should say.

Other trials off by default but switchable in Settings (alive): `towerAutoFirstRollProvider`, `towerFastRoundsProvider` (`lib/providers/combat_settings_provider.dart:59,66`).

## 3. Unused strings (`lib/l10n/app_strings.dart`, 4,508 keys)

Method (`strs.py`, `strs2.py`, `strs3.py`): a key is used if it appears quoted anywhere in `lib/` (including the code at the end of `app_strings.dart` itself), `assets/**/*.json`, or matches an interpolated literal **as a whole** (`'ship_range_${x}_hint'` matches `ship_range_*_hint`, not every `*_hint`). The five unprefixed builders (`'${x}_desc'`, `_label`, `_f`, `_fr`, `_ii`) were checked by hand.

Why the repo tool says 14 and this says 39: `tool/qa_unused_strings.py:56` treats any suffix seen after an interpolation (`*_hint`, `*_title`, `*_line`, `*_tip`, `*_prefix`...) as covering every key with that ending, which hides 29 keys. And 4 of its 14 are wrong: `affix_venomous_f`, `affix_armored_f`, `affix_skittish_f`, `affix_frenzied_f` are built by `'${affixLabelKey(affix)}_f'` (`lib/combat/enemy_title.dart:18`). **Do not delete those four.** Fixing the scanner is QA's.

Proven unread (39 keys, 159 lines). Evidence for each: `grep -rnF "<key>" lib test tool assets | grep -v app_strings.dart` = 0 lines. Owner: Cleanup removes; the wording is Narrative's. Priority Low, except the first ten.

| Where | Key | Lines |
|---|---|---|
| `app_strings.dart:267` | `temple_neutral_line` | 6 |
| `app_strings.dart:528` | `sofar_strip_title` | 4 |
| `app_strings.dart:1901` | `tower_event_bargain_broker_taken` | 4 |
| `app_strings.dart:1905` | `tower_event_bargain_broker_refused` | 4 |
| `app_strings.dart:1939` | `tower_event_bargain_ember_taken` | 4 |
| `app_strings.dart:1943` | `tower_event_bargain_ember_refused` | 4 |
| `app_strings.dart:1977` | `tower_event_bargain_croupier_taken` | 4 |
| `app_strings.dart:1981` | `tower_event_bargain_croupier_refused` | 4 |
| `app_strings.dart:2015` | `tower_event_bargain_smith_taken` | 4 |
| `app_strings.dart:2019` | `tower_event_bargain_smith_refused` | 4 |
| `app_strings.dart:2054` | `tower_event_bargain_courtier_taken` | 4 |
| `app_strings.dart:2058` | `tower_event_bargain_courtier_refused` | 4 |
| `app_strings.dart:3421` | `tower_dice_title` | 4 |
| `app_strings.dart:4671` | `forged_prefix` | 1 |
| `app_strings.dart:4984` | `quest_complete_prefix` | 4 |
| `app_strings.dart:6231` | `skills_ready` | 4 |
| `app_strings.dart:6235` | `skills_none_ready` | 4 |
| `app_strings.dart:6780` | `leave_settlement_hint` | 4 |
| `app_strings.dart:6821` | `this_item_header` | 4 |
| `app_strings.dart:6945` | `character_sheet_title` | 4 |
| `app_strings.dart:7074` | `pick_race_hint` | 4 |
| `app_strings.dart:7078` | `pick_profession_hint` | 4 |
| `app_strings.dart:7086` | `your_character_waiting` | 5 |
| `app_strings.dart:7332` | `inventory_slots_hint` | 4 |
| `app_strings.dart:7583` | `no_skill_faces` | 5 |
| `app_strings.dart:7602` | `drop_skill_here` | 4 |
| `app_strings.dart:8599` | `block_active_prefix` | 4 |
| `app_strings.dart:8701` | `tower_presence_line` | 5 |
| `app_strings.dart:9490` | `mana_and_spells_title` | 4 |
| `app_strings.dart:9788` | `ai_prompt_hint` | 5 |
| `app_strings.dart:10711` | `vs_equipped_suffix` | 4 |
| `app_strings.dart:12153` | `turn_order_tip` | 4 |
| `app_strings.dart:12722` | `shelter_tip` | 6 |
| `app_strings.dart:12750` | `effect_popin_sub_plain` | 4 |
| `app_strings.dart:13397` | `aligned_bonus_suffix` | 4 |
| `app_strings.dart:13774` | `ready_in_prefix` | 1 |
| `app_strings.dart:14867` | `chapter_short_prefix` | 4 |
| `app_strings.dart:15983` | `sign_choose_hint` | 4 |
| `app_strings.dart:16734` | `offer_hint` | 5 |

The ten `tower_event_bargain_<dealer>_taken/_refused` lines (40 lines of written EN/FR text, one pair per dealer) are never shown: `lib/screens/tower/tower_event_card.dart:684-685` always shows the generic `tower_event_bargain_taken` / `_refused`. **Probably an unwired feature, not dead text: Narrative and UX decide (Medium).**

Read only by a test (5): 

| Where | Key | Lines |
|---|---|---|
| `app_strings.dart:87` | `journey_level_place` | 1 |
| `app_strings.dart:7144` | `elements_hint` | 4 |
| `app_strings.dart:7352` | `stat_pick_rare` | 1 |
| `app_strings.dart:12587` | `boss_enraged_mark` | 1 |
| `app_strings.dart:12588` | `boss_enraged_tip` | 5 |

(`journey_level_place` appears in a test only as a widget `Key` expected to be absent; `stat_pick_rare` only as a smoke-case label: both are dead as strings.)

Left alone, plausible run-time keys (21): `tower_standing_toast_*` (6), `watch_0..3`, `context_*_mark` (5), `epilogue_how_*` (3), `patron_kind_*` (3).

## 4. Assets (1,634 files, 13 MB; 120 pubspec entries)

Method (`assets.py`): exact path or file name in `lib/` or gamedata, then the interpolated path literals of `lib/` as patterns, then by hand for the generic loaders (`assets/visuals/$path.png`, `FrameImages`, the id-keyed icon folders, the doll manifest).

- **Unused pictures: none found.** The repo tool's 116 "no mention" are false positives: `assets/ui/frames/env/*` (90 files) are built by `'${env.file}_${part}_${variant % 3}'` (`lib/theme/frame_style.dart:382`; 10 sets x 3 parts x 3 variants all exist), `assets/visuals/heroes/doll/*` (200) are read from the asset manifest (`lib/widgets/hero_doll.dart:41`), `assets/icons/chests/*_open|_closed.png` by `chestAssetPath`. Icons keyed by id (`assets/icons/skills` 157, `items` 137, `enemies` 70, `shops` 14): every file is a gamedata id, a borrowed id or a quoted id in code.
- **Pubspec entries pointing at nothing useful (Low, UX + Manager):** `pubspec.yaml:170` and `:172`, `.../walking_angel/west/` and `.../walking_evil/west/`: each folder holds only a `.gitkeep`; code uses only `walking_angel/east` and `walking_evil/east` (`lib/tutorial/guide_tour.dart:269-270`).
- **Seven declared folders that hold only a `README.md`** (Low, Core/UX): `assets/visuals/enemies/`, `enemy_ships/`, `items/`, `quests/`, `ship_parts/`, `ships/`, `skills/`. They exist for the Data tab's `visualAsset` field, which only `races.json` and `professions.json` fill. 17 `README.md` and 2 `.gitkeep` ship in the APK because a folder entry bundles every file (about 12 KB; cosmetic).
- **No pubspec entry points at a missing path** (`missing []`).
- **Not shipped, still under `assets/` (known from the plan, still true): 54 source pictures** in `assets/visuals/companion/dog_companion_animations/` (`Fight_-_Attack/rotations` 8, `Sitting_down/rotations` 7, `Make_it_with_angel_w/rotations` 7, `Make_it_with_demon_w/rotations` 7, `Fight_-_Attack/animations/Bark/{east,north,south,west}` 24), about 50 KB. Owner Art/UX: move to `art/`. `assets/fonts/GLYPHS.json` is read only by `test/font_glyphs_test.dart` and is rightly not shipped. `assets/narration/en`, `fr` are empty (`.gitkeep`).

## 5. Gamedata

Method (`gd.py`): for every record, who names its id: another record, the story graph, a quoted literal in `lib/`; then the generic routes read in code.

- **Skills (162): 0 unreachable.** 97 are in a tree, a merge, a race, a profession or a die. Of the 65 others, 24 are enemy moves (`skillMoves` in `enemies.json`) and 41 carry a data route of their own: `fusionOf` (10, the Tower's fuse cards), `subclanId` (10), `hiddenClan`/`hiddenFlags` (10), `ascendsSkillID`, `unlockedViaMergeOnly`, or an alignment bound; `infernal_pact`, which nothing names, is offered by `requiredAlignmentMax` (`lib/data/offers.dart:677`, `skill_tree.dart:114`). I read the field names, not each rule that consumes them.
- **Items (134): 0.** All but 3 are in a shop, a loot table, a quest or a zone; `elite_trophy` and `boss_trophy` are granted in code (`fight_rewards.dart`, `sea_beasts.dart`), `greaves_iron` by `lootChapter: 3` (`loot_box.dart:381`) and its forge recipe.
- **Enemies (78): 0.** The 16 that no zone, quest, NPC or scene names: 8 `*_turned` (list in `combat_engine.dart:657`), `kroll_the_branded` (`tower_tables.dart`), `inquisition_legate` (`story_choice_flow.dart`), and 6 clan hunters picked by `hunterClan`/`hunterTier` (`lib/data/rival_hunters.dart:89`).
- **Dice (36), spells (17): 0** (clan dice by their `clan` field, `lib/combat/clan_dice.dart`).
- `tool/qa_xref_audit.py`: 43 tables, 2,330 ids, 2,655 references, 0 dangling. `tool/qa_unused_fields.py`: 0 unread fields.
- **Probably dead data (Low, Core):** `assets/gamedata/factions.json` key `_newKinds`: a 3.9 KB design note stored as a record, skipped by the parser (`lib/data/factions/clan_data.dart:86`), shipped and parsed at every load. Belongs in `docs/`.
- Not judged: tables that are read whole (signs, titles, ship parts, ship looks, detour scenes, land events, politics events): a record there is reachable by a rule, not by a name.

## 6. Tests (962 files, 5,465 tests in `/tmp/claude-0/l152/full3.json`: 5,273 passed, 192 skipped, 0 failed, 1,865 s)

- **Tests of dead code** (delete with the code, or move the assertion onto the live path): `leading_clan_test.dart` (all 3 tests), `poly_die_test.dart` (6 of 9), `ux_tower_dice_panel_test.dart`, `tower_check_plumbing_test.dart` (6 of 10), `tower_rank_up_test.dart` (7 of 14), `stat_pick_preview_test.dart`, `region_strip_test.dart` (5 of 9), `text_placeholders_test.dart` (3 of 7). 96 test files name at least one test-only symbol. Owner: the code's owner; Medium.
- **Skipped on every CI run: 68 files, 183 tests** (all `ux_*_shots_test.dart` and the like: `skip: shots == null`, picture generators that run only with an environment variable), plus 9 tests in 7 other files (`qa_tower_heat_ladder_test` full ladder, `sim_batch_test`). They are not broken, but nothing checks that they still compile against the screens they draw except the analyzer, and each still costs a file load on CI (68 loads). The plan (3a) already names the four `ux_skills_*_mock_test` files as 1,500 repeated lines. Owner UX; suggestion: one generator entry point, or a folder CI does not list. Low.
- **Identical test bodies (2):** `ux_journey_moves_shot_test.dart:49` = `ux_white_wells_shot_test.dart:46` (65 lines); `land_crossing_test.dart:184` = `:224` (19 lines, same test name twice in one file: "the second leg, the Sleeper to the White Wells, is drawn and crossed"). Owner UX / Core; Low.
- **Subsumed tests (4):** `chapter_one_test.dart` repeats, for chapter 1 only, four rules that `story_rules_test.dart` checks on every chapter with the same body ("a choice is a short line...", "a lock is one line, never a paragraph" at `:129`, "a lock the story already decided...", "every choice does something..."). Owner Narrative/QA; Low.
- No test is skipped unconditionally (`grep -rnE "skip: true|@Skip" test` = 0) and no commented-out `test(`.

## 7. Dependencies

`pubspec.yaml`: `audioplayers` (1 lib file), `flutter_riverpod` (254), `flutter_tts` (1), `graphview` (1: `lib/screens/story_graph_screen.dart`, a debug screen), `http` (3), `open_filex` (3), `path_provider` (4), `shared_preferences` (29); dev: `flutter_lints`, `flutter_test`. **None unused.** `graphview` serves one debug screen only (Low: Manager).

## Improvements

### Largest files in `lib/` (54 over 1,000 lines; 778 files, 284,600 lines)

| Lines | File | Owner |
|---|---|---|
| 17,833 | `lib/l10n/app_strings.dart` (was 13,700 at v1.611) | all |
| 2,819 | `lib/screens/playthrough_simulator/sim_engine.dart` | Core |
| 2,550 | `lib/widgets/chart_map_painter.dart` | Maps |
| 2,392 | `lib/screens/journey_screen.dart` (was 6,710; now split in parts) | Core/UX |
| 2,135 | `lib/data/offers.dart` | Core |
| 2,106 | `lib/combat/ship_battle.dart` | Core |
| 1,926 | `lib/screens/voyage_screen.dart` | Core/UX |
| 1,869 | `lib/data/tower/tower_run.dart` | Core |
| 1,829 | `lib/widgets/sea_battlefield.dart` | UX |
| 1,823 | `lib/data/tower/tower_tables.dart` | Core |
| 1,820 | `lib/widgets/offer_dialog.dart` | UX |
| 1,800 | `lib/providers/player_session_model.dart` | Core |
| 1,793 | `lib/screens/fight/fight_view.dart` | Core/UX |
| 1,747 | `lib/screens/journey/journey_maps.dart` | Maps/UX |
| 1,709 | `lib/screens/clans_politics_screen.dart` | Core/UX |
| 1,646 | `lib/data/signs.dart` | Core |
| 1,537 | `lib/data/chart_story.dart` (data) | Maps |
| 1,536 | `lib/screens/race_profession_screen.dart` | Core/UX |
| 1,524 | `lib/data/tower/tower_events.dart` | Core |
| 1,439 | `lib/screens/tower/tower_offer_view.dart` | UX |

### Functions over 150 lines: 120 in `lib/` (70 of them `build`, 8 `paint`); the top 40

```
 1786 lib/screens/journey_screen.dart:604 build
  856 lib/screens/story_player_screen.dart:259 build
  783 lib/screens/journey/journey_maps.dart:579 build
  733 lib/screens/settings_screen.dart:62 build
  654 lib/screens/shop_detail_screen.dart:61 build
  611 lib/screens/journey/journey_city.dart:107 build
  544 lib/widgets/journey_place.dart:74 paint
  507 lib/screens/fight/fight_rounds.dart:218 _confirmRoll
  489 lib/widgets/chart_map_painter.dart:2056 paint
  486 lib/screens/fight/fight_enemy_turn.dart:341 _takeEnemyTurn
  470 lib/data/sim_combat/sim_fight_party_turn.dart:180 _heroTurn
  468 lib/widgets/die_art.dart:80 paintDieArt
  440 lib/screens/story_player/story_hub.dart:49 build
  438 lib/screens/tower/tower_floor_screen.dart:399 build
  438 lib/screens/playthrough_simulator/sim_batch_card.dart:118 build
  434 lib/screens/inventory_screen.dart:354 build
  432 lib/data/room_plan.dart:275 _lay
  418 lib/screens/race_profession_screen.dart:1032 build
  407 lib/screens/world_map_screen.dart:300 build
  399 lib/widgets/fight_board.dart:57 paint
  375 lib/screens/home_shell.dart:107 build
  367 lib/widgets/forge_sheet.dart:189 build
  358 lib/screens/play_screen.dart:59 build
  353 lib/screens/fight/fight_rewards.dart:85 _settleWin
  350 lib/screens/camp_screen.dart:66 build
  345 lib/screens/fight/fight_tower_panels.dart:15 _buildTowerPanels
  343 lib/screens/story_node_editor_screen.dart:689 build
  330 lib/screens/tower/tower_floor_screen.dart:904 build
  330 lib/data/sim_combat/sim_fight_enemy_turn.dart:112 _enemyTurn
  323 lib/screens/fight/fight_view.dart:10 _buildSetup
  315 lib/screens/harbor_screen.dart:184 build
  308 lib/screens/race_profession_screen.dart:159 _buildPicker
  305 lib/screens/fight_lab_screen.dart:407 build
  303 lib/widgets/room_plan_painter.dart:157 _furniture
  303 lib/screens/land_crossing_screen.dart:682 build
  293 lib/widgets/offer_dialog.dart:1228 build
  285 lib/widgets/chart_map_painter.dart:1770 _names
  284 lib/widgets/skills_radar_card.dart:51 build
  278 lib/widgets/city_chart/city_chart_painter.dart:137 paint
  274 lib/screens/dice_loadout_screen.dart:119 _buildBody
```
(`tool/qa_size.py --funcs 150`, all rows in `/tmp/claude-0/-home-user-NarrativeApp/84491416-0bd1-56b3-939c-5ed3b5e40689/scratchpad/size150.txt`. The script undercounts, as the plan says.)

### Performance risks (read, not profiled)

| # | What | Where | Owner | Priority |
|---|---|---|---|---|
| P1 | A 1,786-line `build` with 39 `ref.watch` calls that watches the **whole** `playerSessionProvider` and `storyPlayProvider`: any change of gold, health or a flag rebuilds the whole Journey | `lib/screens/journey_screen.dart:604-2390` (`:609-610`) | Core/UX | **High** |
| P2 | The same shape: an 856-line `build`, 30 `ref.watch` | `lib/screens/story_player_screen.dart:259` | Core/UX | Medium |
| P3 | `playerSessionProvider` watched whole 91 times in 64 files, with `.select` 58 times (of 1,198 `ref.watch`, 86 use `.select`). Worst: `character_screen.dart` (7), `play_screen.dart` (5), `offer_dialog.dart` (4) | `grep -rnE "ref\.watch\(playerSessionProvider\)" lib` | Core/UX | Medium |
| P4 | `shouldRepaint => true` on the world chart, whose `paint` is 489 lines: every rebuild of its parent repaints the map | `lib/widgets/chart_map_painter.dart:2548` (also `sea_battlefield.dart:1827`, `side_view/side_view.dart:183`; the four effect painters are animated and fine) | Maps, UX | Medium |
| P5 | Gamedata is decoded on the UI thread: `json.decode` of each table in `GameDbRepository.load` (`lib/gamedata/game_db_repository.dart:44`); only the story (1.6 MB) and the city plans (386 KB) use `compute`. `expedition_steps.json` 293 KB, `npcs.json` 211 KB, `companion_remarks.json` 205 KB, `detour_scenes.json` 193 KB are parsed on the main isolate at first use | Core | Low to Medium |
| P6 | The Tower's data provider reads `training_paths.json`, `relations.json`, `skill_trees.json` with its own `rootBundle.loadString` + `jsonDecode`, beside the `gameDbProvider` that already caches tables (and `training_provider.dart:13` reads the same file again) | `lib/screens/tower/tower_providers.dart:76-87` | Core | Low |
| P7 | Typewriter: `Timer.periodic(16 ms)` + `setState` for the whole bubble (the plan's open item, still there) | `lib/widgets/companion_remark_bubble.dart:149` | UX | Low |
| P8 | `addListener(() => setState(() {}))` on a controller: the whole state rebuilds each tick | `lib/screens/journey/journey_maps.dart:294` (inside a 783-line `build`), `lib/screens/intro_screen.dart:89`, `lib/widgets/forge_moment.dart:164` | Maps/UX | Medium for the first |
| | Done since the plan: C4 (`chapter_loop_provider.dart` now selects through `_storyPlaceProvider`). `prefer_const_constructors` is enforced by the analyzer. Counts for context: `Opacity(` 110, `saveLayer` 6, `IntrinsicHeight/Width` 17, `RepaintBoundary` 25, `MediaQuery.of(context)` 71 | | | |

### Error handling

65 `catch` in `lib/`, 51 of them `catch (_)`, and no `debugPrint`/`print` anywhere in `lib/`: a failure leaves no trace except in the one place that reports (`game_db_repository.dart:32`, `FlutterError.reportError`, added for issue #696). Eight bodies are empty (`grep -rnE "catch\s*\([^)]*\)\s*\{\s*\}" lib`):

| Where | What is swallowed | Owner | Priority |
|---|---|---|---|
| `lib/providers/player_session_provider.dart:258` | a corrupt saved "new game defaults" JSON: falls back to the bundled one silently | Core | Medium (report it like #696) |
| `lib/screens/tower/tower_floor_screen.dart:183` | reading the arrival prefs | UX | Low |
| `lib/screens/race_profession_screen.dart:89`, `:480` | reading and saving the last hero choice | UX | Low |
| `lib/widgets/inventory_parts.dart:163`, `:170` | saving and reading the inventory view | UX | Low |
| `lib/widgets/hero_doll.dart:152`, `lib/screens/intro_screen.dart:47` | prefs | UX | Low |

Files with the most `catch`: `save_game_provider.dart` (3), `place_pools_provider.dart` (3), `settings_screen.dart` (3), `narration_recording_dialogs.dart` (3).

### TODO / FIXME / HACK
None in `lib/`, `test/` or `tool/` (`grep -rnE "\b(TODO|FIXME|HACK|XXX)\b"`; the one hit is pixel art in `tool/gen_hunter_icons.py`).

### Lints
`analysis_options.yaml` disables nothing: it includes `flutter_lints` and turns 22 more rules on. Suppressions by comment: **9 in `lib/`** (`deprecated_member_use` x7: `story_node_editor_screen.dart:738,894,924,945`, `game_db_record_editor_screen.dart:298,323`, `settings_screen.dart:192`; `ignore_for_file: prefer_const_constructors` x2 on the generated `chart_worlds.dart`, `chart_story.dart`) and **39 in `test/`** (`avoid_print` x33, the rest single). The seven `deprecated_member_use` will break on a Flutter upgrade (Manager/UX; Low).

### The 20 slowest test files (`full3.json`, sum of test time)

| s | Tests | File |
|---|---|---|
| 54.8 | 19 | `boss_balance_test` |
| 42.2 | 2 | `qa_tower_heat_ladder_test` (one test of 41.7 s) |
| 36.3 | 9 | `tower_auto_roll_test` |
| 35.0 | 1 | `ux_tower_targeting_test` |
| 34.1 | 1 | `clash_balance_test` |
| 30.8 | 7 | `tower_climb_test` |
| 27.9 | 1 | `sim_coverage_test` |
| 27.2 | 1 | `qa_heal_rules_fight_test` |
| 27.1 | 1 | `qa_tower_ink_screens_test` |
| 26.8 | 1 | `qa_tower_boss_win_test` |
| 25.7 | 1 | `qa_smoke_l3_test` |
| 25.6 | 6 | `ux_tower_panel_layouts_test` |
| 24.9 | 5 | `ux_tower_cards_test` |
| 24.6 | 1 | `qa_tower_app_kill_test` |
| 24.5 | 13 | `new_game_start_test` |
| 24.2 | 4 | `qa_chapter_goals_flow_test` |
| 23.5 | 1 | `ux_clan_offer_cards_shots_test` |
| 23.4 | 16 | `fight_backdrop_test` |
| 22.3 | 2 | `qa_tower_resume_no_reroll_test` |
| 22.0 | 1 | `fight_echo_silence_test` |

Sum of all test time 3,709 s for a 1,865 s wall run. `test/shard_weights.json` holds about 755 weights for 962 test files: about 200 files run at the median weight (refresh is QA's).

## What was not done

- `flutter analyze` and the test suite were not run (read-only audit; the L3 of 2.10.152 reports both clean).
- Dead **members with a shared name**, unused fields and unused enum values: the name-based scans cannot see them. An analyzer pass with `unreachable_from_main` on a throwaway entry point would.
- Nothing was profiled: the performance rows are read from the code.
- Gamedata tables read whole (signs, titles, ship parts, events) were not checked rule by rule.
- The 21 string keys with a plausible run-time prefix and the 1,360 keys the repo tool calls "possibly dynamic" beyond my 39 were matched by pattern, not traced.
- Duplicated code blocks (`tool/qa_duplicates.py`) were not rerun: the plan's waves 3a/3b cover them.
