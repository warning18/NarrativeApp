# Tower: duplicate variables, copied logic and where it is slow (QA audit, 19 December 2026)

Asked by the Manager for the user ("check for duplicate variables and try to optimize the code, Tower only"). Main at `4a7aea96` (v2.10.386).
**Docs only: nothing in `lib/` was edited.** Each finding has its file:line, the owner by `CLAUDE.md`, a proposed fix and its risk. "Neutral" = no
behaviour, number, string or layout changes (Cleanup can take it, with the tests named); "Not neutral" = the owner decides.

## Scope and method

156 files, 48,651 lines: `lib/screens/tower/` (+ `ink/`), `lib/data/tower/`, `lib/providers/tower_*`, `lib/combat/starters_by_floor.dart`, plus the Tower's fight
paths (`lib/screens/fight/fight_tower_panels.dart`, the Fury / Drawer code of `fight_dice_rules.dart` and its copy in `lib/data/sim_combat/`). Four passes, the scripts in
[tower-dup-audit/](tower-dup-audit/) (run from the repo root after `bash tower_files.sh > /tmp/tower_files.txt`):

1. **verbatim and structural clones** (`clones.py`, `clones_structural.py`): windows of 7-10 lines, identifiers and literals blanked in the second;
2. **names declared at the top level in two or more Tower files** (`same_names.py`): 12 names;
3. **declared and never used** (`unused.py`): 3 names used nowhere, 19 used only by tests; a class-field pass (public `final` fields never read by `.name`): **0**;
4. **by hand**: every hit above read in place; the rules gates, the live switches, the image loaders, the painters, the repaint boundaries, and a timing of the data calls a build makes.

Not done: no profile on a device (no GPU here), so every "slow" item below is a reading of the code, marked *to measure*; no change was tried.

## Verdict

The Tower code is clean at the level of copied blocks (the largest verbatim clone is 17 lines) and has **no dead field and almost no dead function** (Cleanup already did its waves). What costs
is not copying, it is **parallel structure kept by hand**: five hand-maintained lists of one run's 93 fields, 130 rules gates, 41 settled switches, nine copies of one text style, the same
"decode an asset" three lines in 22 files, and the fight's rules written twice (the screen's and the simulator's). Numbers that decide: nothing here is a frame-time problem measured; the
data calls a build makes take 1-50 us each (table in 7).

## 1. Copied logic in the data (owner **Core**; Cleanup for the neutral ones)

| # | Finding | Where | Fix | Risk |
|---|---|---|---|---|
| 1 | `_prerequisiteMet` is the same 4 lines in two files; `_allows` (pouch) = `_restrictionAllows` (rewards); and a **third, different `_allows`** (list-based) with the same name sits in rewards. Three helpers, one name twice | `tower_pouch.dart:1125,1130`; `tower_rewards.dart:214,765,769` | one public `towerRestrictionAllows`, `towerPrerequisiteMet` in `tower_rewards.dart` (or a `tower_pool.dart`), rename the list one `_allowsAny` | Neutral. Tests: `qa_tower_audit_test`, `tower_rewards_test`, the pouch tests |
| 2 | The "skill the hero could be given" predicate (rarity step, offerable, not unlocked, calling, race, prerequisite) is written twice: `inPool` and an inline copy in the pouch | `tower_rewards.dart:319-327` and `tower_pouch.dart:905-920` | `towerSkillInPool(view, key, value, step)` used by both | Neutral if the order of the checks is kept (the draws consume nothing) |
| 3 | `cardOf` (a skill card, or its rank-up when the die has no face, none twice on the table) is the same function in the pouch and in the rewards | `tower_pouch.dart:~935-960` (a closure) and `tower_rewards.dart:~485-510` | one function over a table | Neutral, test the offers: `tower_pouch_*`, `qa_tower_*` offer guards |
| 4 | The weighted pick `_pickWeighted` is written **three times**: pouch (with a zero-total guard), levelup_loot (no guard), stranger (inline, `towerSealedGear`, the loop only) | `tower_pouch.dart:834`; `tower_levelup_loot.dart:450`; `tower_stranger.dart:167-173` | one `towerPickWeighted` with the pouch's guard | **Not strictly neutral**: with a total of 0 the guarded version draws `nextInt`, the others `nextDouble`; weights are positive so the guard never runs, but prove it with the pouch/loot pins |
| 5 | `_faceNamed` twice: one copies the face (`{...face}`), the other returns the map cast, one takes a `String`, the other `Object?` | `tower_mastery.dart:191`; `tower_tables.dart:1591` | one helper, the copying one | Neutral if no caller mutates (read both callers: mastery:178, tables:1580) |
| 6 | The clan-gift loop (suitors, `gift`, `poolSkill`, `cardOf`) twice in one function, for the level-up and for the loot; the tail twice again | `tower_rewards.dart:475-491 ~ 584-604` and `520-535 ~ 551-568` | one inner function with the `levelUp` difference as a parameter | Neutral if the draw order is kept; the Tower's pins (`qa_tower_live_pin_test`, `tower_careful_pin_test`) catch a change |
| 7 | The simulator bot buys a boon, picks the best card, takes it and rolls the die, **twice** (the stall and the coin sink), and "hone the best Attack face" twice | `tower_bot.dart:724-737 ~ 752-764`; `828-840` | `_botBoon(run)` and `_botHone(run)` | Neutral if every `random` use stays in order; check with the pin tests |
| 8 | The two lists of the rerolled offer ("the oaths stay, first"), `lastEvent: TowerEventResult(... merchant ...)` twice | `tower_coins.dart:180-187 ~ 203-210`; `tower_events.dart:760-772 ~ 1038-1050` | one builder | Neutral |
| 9 | `TowerRun.fromJson` reads a map or a list of the json **36 times** in the same 3-line shapes (20 `... as Map?) ?? const {}).entries` and 16 `as List?) ?? const []`) | `tower_run.dart:205-1080` | `_intMap(json['x'])`, `_floorMap(...)`, `_strList(...)`: 8 helpers | Neutral; guard: the save round-trip (`tower_save_test`, the L3 read-back) |

## 2. Same name, different thing (a trap rather than a copy)

| # | Finding | Where | Fix | Risk |
|---|---|---|---|---|
| 10 | **`towerBandOf` is two functions**: 0-based in the data (0/1/2), **1-based** on the screens (1/2/3). A caller that imports the wrong one is off by one, silently | `tower_fresh.dart:33`; `tower_backdrop.dart:13` (the screen's has 8 callers there) | rename the screen's `towerPlateBandOf` (or return `band + 1` from a wrapper) | Neutral by rename; the compiler finds every caller. Owner UX for the screen's, Core for the data's |
| 11 | **`towerDiscoveryOn` is two switches**: a getter over `Live`/`Override` in the data, and a plain mutable `bool towerDiscoveryOn = true` in the screens. A test that turns one off leaves the other on; `tower_floor_screen.dart` imports both (one as `core`) | `data/tower/tower_discovery.dart:32`; `screens/tower/tower_discovery.dart:32` | one switch (the screens read the data's) | Neutral for the app; the tests that set the screens' flag (`ux_tower_discovery_test`) must set the other |
| 12 | `_hash` is two different hash functions, `_abbr` is the same table twice, `_d`/`_p` and `_display`/`_prose` are the same helpers under four names (see 14) | `ink_snowfall.dart:83` / `tower_sky_overlay.dart:45`; `tower_blood_picker.dart:35` / `tower_die_sheet.dart:17` | `_abbr` to one public const; rename the two hashes | Neutral (a hash change would change the snowfall: only rename) |

## 3. Copied values and constants

| # | Finding | Where | Fix | Risk |
|---|---|---|---|---|
| 13 | **The floor bands (1-10, 11-20, 21-30) are rewritten in 11 places** besides the two `towerBandOf`: `floor <= 10 ? ... : floor <= 20 ? ...` | `tower_gentle_start.dart:39-41`, `tower_weather.dart:82,156`, `tower_rare_cards.dart:494`, `tower_tables.dart:742`, `ink_seasons.dart:51`, `tower_floor_header.dart:33`, `tower_floor_screen.dart:1350`, `tower_look.dart:42` (and a `floorNow <= 10 ? 0.4 : <= 20 ? 0.7 : 1.0` in `tower_look.dart:131`) | one `towerBandOf` (data) and each caller indexes a list with it | Neutral by construction if the edges stay 10/20; a test that walks floors 1-30 for each caller pins it |
| 14 | **Nine files redeclare the same two TextStyle helpers** (`_prose`, `_display`; `_p`, `_d` in two), differing only by `height` (1.05, 1.1, 1.2, 1.25); and **119 inline `fontFamily: InkFonts.` TextStyles** in the Tower screens (`tower_map_scrap` 8, `tower_place_skill` 7, `tower_marks_shop` 6 ...) | `tower_bookmarks.dart:51`, `tower_gear_replace.dart:24`, `tower_ink_tabs.dart:36`, `tower_inventory.dart:45`, `tower_oath_moment.dart:22`, `tower_rules4_views.dart:29`, `tower_spells_view.dart:25`, `tower_styled_card.dart:143`, `tower_tarot_card.dart:105` | `inkProse(size, color, {height, weight})`, `inkDisplay(...)` in `ink_palette.dart`, keep each file's height as an argument | Neutral (layout identical if the heights are passed); owner **UX** |
| 15 | The number **10** (the first boss) is eight separate constants: `towerOathsOpenFloor`, `towerEarlyEmbersFloor`, `towerCheapMerchantFloorMax`, `towerBlowCapLastFloor`, `towerMageManaFloorMax`, `towerR7BossFloor`, `towerSurvivalUpperFloor`, `towerR15SmokeBossFloor`, `towerLootEveryEarlyFloors` | `tower_discovery.dart:36`, `tower_early.dart:16,20`, `tower_gentle_start.dart:20`, `tower_pace.dart:25`, `tower_tables.dart:223,402,1876,2070` | **leave them**: each is a tuning knob that happens to be 10 today; list them in one place (a comment table) so a change of the boss floor finds them | n/a |
| 16 | The settled-switch pattern `const bool xLive` + `@visibleForTesting bool? xOverride` + `bool get xOn` is written **by hand 58 times** (41 are `const ... = true`, i.e. settled): 70 override hooks in 36 files. **Two have no override anywhere**: pure dead flags | `tower_weather.dart` `towerWeatherRulesLive`, `tower_pouch.dart:73` `_towerLootPouchLive` | remove the two flags (keep the behaviour); list the other 39 settled ones for a retire pass: remove the switch, keep the sweep's `Override` only where `qa_tower_sweep_test` sets it | Neutral for the 2; the rest is **Core's decision** (the overrides are the sweep's levers) |

## 4. Parallel structure kept by hand

| # | Finding | Where | Fix | Risk |
|---|---|---|---|---|
| 17 | **`TowerRun` is 93 fields written five times** (declaration, constructor, `fromJson` 205-1080 = 875 lines, `copyWith` 1083-1300, `toJson` 1303-1500): a new field is five edits and a missed one is a lost save. The file is 2,176 lines | `tower_run.dart` | split into `tower_run.dart` (the class), `tower_run_json.dart` (`part`), `tower_run_copy.dart`; later generate `copyWith`/`json` (a new dependency: Core's call) | The split: neutral. Generation: not neutral (a build step); the save round-trip tests and the L3 read-back guard it |
| 18 | **The fight's rules exist twice**: the screen's (`fight_dice_rules.dart`, `fight_enemy_turn.dart`) and the simulator's (`sim_fight_party_turn.dart`, `sim_fight_enemy_turn.dart`): the Fury heavy blow (`fight_dice_rules.dart:910-930` vs `sim_fight_party_turn.dart:464-490`, the Lantern Vanguard line in both), the foes' Fury feed (`fight_enemy_turn.dart:744-747` vs `sim_fight_enemy_turn.dart:443-478`), the Flurry, the Ash Well multiplier. QA found the Rime floor schedule out of step once (Drawer review 3) | as listed | pure functions in `lib/combat/` (`furyAfterFace(...)`) that both call; the constants are already shared (`furyHeavyMultiplier`) | Not neutral: sim numbers would move if the copies differed. Do it with a parity test (one fight played both ways) |
| 19 | **Rules gating: 130 `rules >= / < N` branches, 22 threshold constants** (`towerCarverRules` 22, `towerQuietEarlyRules` 22, `towerUpperFoeRules` 21 ... `towerSurvivalRules` 3). A saved climb plays on the rules it started on, so each retired rule is code kept for old saves | `tower_tables.dart:168-2092`, `tower_weather.dart:69,218`, `tower_doors.dart:41,135`, `tower_stranger.dart:41`, `tower_events.dart:974`, `tower_floors.dart:86` ... | **Decision, not a refactor**: bump an old save to the live rules at a floor boundary or on the end screen, then drop every gate at or below the oldest rule still saved | Not neutral (old climbs change; the sim's `rules` knob and a dozen pins use them) |
| 20 | Oversized files: `tower_run.dart` 2,176, `tower_tables.dart` 2,105, `tower_floor_screen.dart` 1,932, `tower_events.dart` 1,920, `tower_offer_view.dart` 1,543, `tower_bot.dart` 1,455, `tower_pouch.dart` 1,133, `ink_weather.dart` 896, `tower_levelup_loot.dart` 856 | as listed | `tower_tables.dart` by topic (heat, loot, boons, shops); `tower_floor_screen.dart`'s one `_TowerFloorScreenState` (lines 137-1268) and its **~630-line `build`** (633-1268) into the existing step widgets | Neutral if only moved; each split in its own PR |

## 5. Asset loading and drawing (owner **UX**)

| # | Finding | Where | Fix | Risk |
|---|---|---|---|---|
| 21 | **The three lines "load the asset, make a codec, take the first frame" are in 22 files**, 8 in the Tower (`tower_bonfire.dart:160,279` x2, `ink_sprites.dart:107,126`, `ink_images.dart:44`, `ink_seasons.dart:32`, `tower_pantheon.dart:102`, `tower_tattoo_back.dart:35`); `side_sprite.dart:59` already has a helper (`_decode`, private) | as listed (+14 in `lib/widgets`) | one `decodeAsset(AssetBundle, String)` in `lib/utils/`, the caches stay where they are | Neutral. Owner UX (widgets) |
| 22 | The bonfire stage repaints **every frame, forever** (`_c.repeat()`, `tower_bonfire.dart:318`) though the fire has 8 frames at 150 ms and the hero sits still; each paint builds `Paint`s, a blurred `MaskFilter` and two radial-gradient shaders (467-550) | `tower_bonfire.dart:318,339-420,467` | repaint only when the frame number changes (a `ValueNotifier<int>` of the frame; the painter keeps the paints and the shaders as fields) | Neutral visually; *to measure* on a device |
| 23 | **No `RepaintBoundary` around the continuous animations**: only 8 in the Tower screens (`ink_*` and none in `tower_backdrop.dart`, `tower_bonfire.dart`, `tower_sky_overlay.dart`, `tower_halo.dart`, `tower_foe_banner.dart`). A ticker that repaints dirties the nearest boundary above it, which on the floor page is the whole page | `tower_backdrop.dart:213` (the stage), `tower_look.dart:144` (the sky overlay), `tower_halo.dart:66`, `tower_foe_banner.dart:212` | wrap the stage, the sky overlay, each halo and the banner | Neutral visually. **To measure** with the repaint rainbow or the DevTools raster time; if the page is already isolated by the route the gain is nil |
| 24 | Several `showModalBottomSheet` calls repeat `isScrollControlled: true, constraints: maxHeight * 0.78` | `tower_die_sheet.dart:41`, `tower_map_scrap.dart:39` | `showTowerSheet(context, child)` | Neutral; small |

## 6. Dead or near-dead

- **Unused anywhere**: `towerSkillFaceFits` (`tower_skill_face.dart:218`), `towerCheckAlertStill` (`tower_check_roll.dart:33`), `towerGiftKind` (`tower_offer_view.dart:200`). Cleanup, neutral.
- **Used only by tests** (19): `playTowerBatch` (`tower_bot.dart:1085`), `towerShopMarksTotal` (`tower_coins.dart:544`), `towerStoreClanOf` (`tower_events.dart:826`), `towerFloorEventKindAt` (`:1008`), `towerCalmMovedOf` (`:1301`), `towerParleyClanOf` (`:1440`), `towerForgetFloors` (`tower_floors.dart:400`), `towerMarketStalls` (`tower_market.dart:35`), `towerPouchOathPaceAsBuilt` (`tower_pouch.dart:93`), `towerGambleHintAt` (`:731`), `towerRecapHintIds` (`tower_recap.dart:392`), `towerOathDue` (`tower_run.dart:1968`), `towerLeadingClan` (`:2140`), `towerDieAssignmentsOf` (`tower_skill_face.dart:479`), `inkContrast` (`ink_seed.dart:35`), `towerCardsDir` and `towerCardStamp` (`tower_card_art.dart:45,53`), `towerMerchantKeeper` (`tower_merchant_keeper.dart:19`), `towerNpcNames` (`tower_peaceful_cards.dart:45`). Keep if the test is the point; otherwise move to `test/support/`.
- **Dead fields: none** (class fields read by nobody: 0).

## 7. Is it slow? (measured where it could be)

Timed in a scratch test (not committed) on a fresh floor-15 climb, average of 300 calls: `towerFloorOf` **1-2 us** (the floors are built once and kept, `tower_floors.dart:344`), `towerHeroOf` **31-48 us** (called from 22 places in 12 screens), `towerStandingOf` 5-8 us, `run.toJson` 6-25 us, `fromJson(toJson)` 18-32 us, `copyWith` 3 us. So the data calls of a build are **not a frame-time problem** (even 22 `towerHeroOf` in one frame is about 1 ms on this machine; a phone is several times slower, so a
late climb with a full bag is worth one real measurement). What can matter is **how much a build redoes**: `_TowerFloorBody` watches the whole run (`tower_floor_screen.dart:634-635`) and rebuilds its 630-line `build` on any change of the run; `_FloorIntro` recomputes `towerDiceOf` per build (`:1358`) and the floor screen watches the localized enemies twice (`:342`, `:1349`). A `ref.watch(towerProvider.select(...))` per section would cut it; **to measure**.

## 8. Proposed order

1. **Cleanup, neutral, one PR**: 1, 2 (with 3), 5, 8, 12, 24, the 3 unused functions, the 2 dead flags (16).
2. **UX, one PR**: 14, 21 (with 10), 22-23 (to measure first), the screen's `towerBandOf` rename and 13 for the screens.
3. **Core, behind pins**: 4, 6, 7, 9, 11, 13 (data), then 17 (the split), 18 (parity first).
4. **A decision from the user, via the Manager**: 19 (retire old rules) and the other 39 settled switches (16).

QA will add a guard when each lands: one that walks floors 1-30 through every band reader (13), one that saves and reloads a run with every field set (17, 9).
