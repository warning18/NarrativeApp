# Tower round: cleanup proposals (main at v2.10.58)

Scope: `lib/screens/tower/`, `lib/data/tower/`, the Tower's assets and strings. Cleanup's scope only (dead code, unused strings and assets, lint, names used in one file). Old rulesets 1 to 5 are untouched: nothing here changes a rule, a number or a string's text. Written as a docs-only note; no code.

## What was run

On current main: `tool/qa_unused.py`, `qa_unused_strings.py`, `qa_unused_assets.py`, `qa_duplicates.py`, `qa_docs_stale.py`, and a throwaway `flutter analyze lib/screens/tower lib/data/tower` with extra lints (the file was restored afterwards). Everything below was checked by hand against `lib/`, `test/`, `tool/`, `assets/` and `docs/`, including names built at run time.

The analyzer's default warnings on the Tower files: 0. `flutter analyze` on the whole repo: clean.

## Findings

| # | What | Proof | Size | Risk | Player notices |
|---|---|---|---|---|---|
| 1 | **Four unused strings**: `tower_spoils_loot_took`, `tower_spoils_loot_none`, `tower_spoils_continue`, `tower_end_fell` (EN + FR, about 16 lines of `app_strings.dart`). `tower_end_fell` is also named in `docs/simulation/tower-coins.md:375`, which would lose the name. | The scanner lists them as read nowhere; no quoted use and no run-time builder in `lib/`, `test/`, `tool/`; the doc line is the only other hit | about 16 lines | none | nothing |
| 2 | **Ten old Tower plates**: `assets/visuals/tower/tower_{band1,band2,band3,boss10,boss20,boss30,lose,win,ward15,ward25}.png` (about 150 KB). `assets/visuals/tower_ink/` holds the plates the game draws (`tower_backdrop.dart`, built from the same names). Four others in the old folder (`ward5`, `shop`, `parley`, `bargain`) are still read by `tower_card_art.dart:50-53`: keep. `art/pixellab-backgrounds/final-r3/README.md` names `tower_band1..3.png`: its line needs a word. | no reference in `lib/`, `test/`, `tool/`; the only hit is a docs shot test text (`docs/ux-shots/fight-plates/fight_shot_test.dart.txt`, not compiled); the files differ from the `tower_ink` ones, so they are older art | 10 files | low (a plate may be wanted by Art's next round: Art to sign off) | nothing |
| 3 | **Five wax seals**: `assets/visuals/tower_cards/seal_{1,2,3,4,5}dots.png`. Only `seal_blank.png` is read (`towerCardSealBlank`). The README of that folder describes them. | no name, stem or builder in code; `grep dots` finds no use | 5 files | low (Art may plan them) | nothing |
| 4 | **One dead getter**: `TowerParleyRecord.onOath` (`lib/data/tower/tower_records.dart:243`). | no caller in `lib/` or `test/` | 1 line | none | nothing |
| 5 | **Names only their own file uses (113 in the Tower)**, public today: `tower_tables.dart` 27, `tower_rules4.dart` 21, `tower_levelup_loot.dart` 15, `tower_coins.dart` 10, `tower_bot.dart` 9, `tower_events.dart` 8, `tower_rewards.dart` 5, `tower_hero.dart` 4, `tower_offer_view.dart` 4, `tower_gear_choice.dart` 3, and one each in 6 more files. Mostly the ruleset constants (`towerGamble*`, `towerHeat*`, `towerCoins*`, `towerSurvival*`, ...). | the analyzer makes the rename safe (a name used elsewhere would not compile). As in wave 2b, names that trip `library_private_types_in_public_api` or `unused_element_parameter` stay public. | about 110 renames in 16 files, around 150 lines changed | low, but it touches Core's data files and climbs in progress read these files: do it between climbs, or after a version freeze, so no branch conflicts | nothing |
| 6 | **Lint, 47 sites** in the Tower files: `avoid_redundant_argument_values` 21, `cascade_invocations` 15, `prefer_if_elements_to_conditional_expressions` 6, `prefer_expression_function_bodies` 5. Not enabled in `analysis_options.yaml` today; each is analyzer-proven and cosmetic. | throwaway analyze run | 47 sites | none | nothing |
| 7 | **Test-only helpers**: `towerDataFromAssets`, `playTowerBatch`, `towerOptionOutcomesOf`, `towerStoreClanOf`, `towerParleyClanOf`, `TowerProgress.marksToBuyAll` and `heatsOpen`, `towerRankUpFor`, `TowerRun.oathsLeft`, `towerOathDue`, `towerLeadingClan`, `inkContrast`, `SnowField.edgeCount`, `InkWeatherPieceState.snowField` and `knocking`, `InkSkyPainter.capBounds`, `towerCardsDir`, `towerCardStamp`, `towerNpcNames`. | the tests read live behaviour through them (same rule as wave 2: keep, or mark `@visibleForTesting` where it is not yet) | | | |
| 8 | **Two duplicated blocks**: `ink_storm.dart:167-195` vs `260-288` (a 29-line block twice) and `tower_tables.dart:646-711` (three near-equal 21-line table rows). | `qa_duplicates.py`, then read by eye | about -40 lines | medium (the ink storm is UX's look: needs pictures before and after) | nothing if done right |
| 9 | **Stale docs**: `docs/maps/tower/README.md` names `lib/screens/tower_cut_screen.dart`, `lib/widgets/tower_cut.dart` and `test/map_tower_cut_test.dart`, which do not exist. | `qa_docs_stale.py`, then `ls` | 3 lines | none | nothing |

## Proposed order

1. One wave-2 PR with 1, 4 and 9 (strings, getter, doc line): no owner conflict beyond Narrative's wording rule (no wording changes, only deletions) and Core's one getter.
2. Art signs off on 2 and 3, then one assets PR (15 files, under 200 KB) with the README lines fixed.
3. One wave-2b PR for 5, between climbs, one per area (`lib/data/tower/` first).
4. 6 (lint) only if the Manager wants the three rules enabled in `analysis_options.yaml`; the fix itself is mechanical.
5. 8 goes to UX and Core; 7 stays as it is.

Nothing here needs the simulator, and nothing changes a number, a rule or a visible pixel.

## Addendum: "no filler in the pool" (what is provably unreachable)

Method: static reachability on main v2.10.58. For every enum of `lib/data/tower/` and `lib/screens/tower/` I counted, per value, the places that build it and the places that only read it (a `case`, a `==`, a `switch` arm), then looked by hand at anything with no producer. Rulesets 1 to 5 stay: a branch that only a rules 1 to 4 climb reaches is **reachable** (old saves and climbs in progress) and is not listed.

| Pool | Result |
|---|---|
| `TowerRewardKind` (10 kinds: die, skill, spell, clanOath, rankUp, gear, bundle, purse, gamble, statPick) | all 10 are built by a generator in `tower_rewards.dart`, `tower_levelup_loot.dart` or `tower_rules4.dart`, and all 10 are read by a screen. No unused reward kind. |
| `TowerEventKind` and `TowerEventOption` (check, fight, takeShortcut, standardClimb, talk, accept, refuse, shop, leave) | every value is built in `towerEventOptionsOf` or by its event; every one has outcome lines in `towerOptionOutcomesOf`. No dead option. |
| `TowerStream` (the seeded streams: foes, affix, offer, fight, start, oath, pick, dieTrial) | each is drawn from in one place; none is unused. |
| `TowerBotCoins.stall` | no producer in `lib/`, but it is chosen by name from the `TOWER_BOT_COINS` environment variable in `test/qa_tower_sim_test.dart:137` and described in `docs/simulation/tower-coins.md:146, 275`. A simulator switch: **keep**. |
| Strings (see finding 1) | 4 keys no path reaches: `tower_spoils_loot_took`, `tower_spoils_loot_none`, `tower_spoils_continue`, `tower_end_fell`. The first three belong to the rules 1 spoils chest as it was designed; the spoils screen reads other keys (`tower_spoils_title`, `tower_spoils_none`, `tower_spoils_worn`). |
| Assets (findings 2 and 3) | 10 old plates in `assets/visuals/tower/` and 5 wax seals in `tower_cards/`. |
| Dead symbol (finding 4) | `TowerParleyRecord.onOath`. |

**What static analysis cannot show.** A card that exists and can be dealt, but that nobody ever takes (the user's example: the Level Up die slot), is not unreachable: it is reachable and unpicked. Only a simulation can say that. QA's sweeps already count it (`docs/qa/tower-sweep-2.10.56.md` reports, for instance, the spell card dealt 25,036 times and taken never by the bot, and the bargain always taken); I did not re-run them, and nothing in this note changes a table. If the user wants such a card removed or replaced, that is a rules decision for Core, not a cleanup.
