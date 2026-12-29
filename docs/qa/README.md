# QA log

**Last L3: 2.10.498** (short, Tower and Green Descent, with the players' second round, 2026-12-25; [report](l3-2.10.498.md)). Before it: 2.10.433 (Tower and Green Descent, 2026-12-23; [report](l3-2.10.433.md), [what the Descent has of the Tower](tower-descent-parity-2.10.433.md)). Before it: [2.10.411](l3-2.10.411.md) (Tower, 2026-12-22), [2.10.365](l3-2.10.365.md) (Tower, 2026-12-18), [2.10.338](l3-2.10.338.md) (Tower, 2026-12-13), [2.10.152](l3-2.10.152.md) (Tower, 2026-12-04). Before it: [2.10.101](l3-2.10.101.md) (Tower, 2026-12-02, head `34b76215`), [2.1.1](l3-2.1.1.md) (2026-11-24, head `70888c2a`). Before it: [1.996.0](l3-1.996.md), [1.888.0](l3-1.888.0.md), [1.696.0](l3-1.696.0.md), [1.654.0](l3-1.654.0.md) (no simulator batch) and [1.501.0](l3-1.501.0.md). Next L3 on request, before a release the user shares, or after a big refactor. See "QA levels" in `CLAUDE.md` for what each level covers.

Whole-game audit (Story/Tower unification, dead code, security) at v2.10.165: [audit-2.10.165.md](audit-2.10.165.md).

Suite time at v1.499.0 (839 s, 3,086 tests) and where it goes: [suite-time-1.499.0.md](suite-time-1.499.0.md).

The Tower's win caps (new player, careful mage and cleric) and how to read them: [tower-caps-rules33.md](tower-caps-rules33.md).

The five new oaths played before the user's decision (rules 38, not merged): [oaths-v2.md](oaths-v2.md).

The baselines taken ahead of the L3s: [1.270.0](l3-prep-1.270.0.md), [1.285.0](l3-prep-1.285.0.md), [1.473.0](l3-prep-1.473.0.md).

Full-regression (L3) passes, newest first. The detail of each is in its own
file in this folder.

| Version | Date | Result | Suite time | Report |
|---|---|---|---|---|
| 2.10.498 (`856b01199`, short: Tower and Green Descent, with bars) | 2026-12-25 | Ten findings: #1920 (High: the heavy blow told leaves out the Tide), #1917, #1918, #1919, and more on #1744, #1747, #1764, #1863, #1909. Suite not run locally (CI). Simulator 82,000 climbs: 0 problems; Tower all unlocks 24.3% at Heat 0, 9.9% at Heat 3; new player 3.2%; Descent 32.5% and 19.9%. Five test players: no crash. | not measured | [l3-2.10.498.md](l3-2.10.498.md) |
| 2.10.433 (`e160f9a11`, Tower and Green Descent) | 2026-12-23 | Fourteen findings: #1758 (Critical: Continue the climb under the Descent's card; fixed in 2.10.435), #1756 (Core, High: four calling bars off in the Descent), #1759 (fixed in 2.10.435), #1770 and #1771 (Core, High: a store and a Level Up lost in the Descent), #1757, #1760, #1761, #1763 to #1766, #1768, #1772. Suite 6,073 passed, 208 skipped, 0 failed (CI). Simulator 102,000 climbs: 0 problems; win % H0-H5 15.6 / 10.2 / 7.7 / 5.6 / 3.0 / 0.7; the Descent, Heat 0: 14.2 to 46.1 by calling. Eight long walks: three descents and one climb won. | not measured (CI only) | [l3-2.10.433.md](l3-2.10.433.md) |
| 2.10.411 (`d63b0eb3`, Tower only) | 2026-12-22 | Eight findings: #1725 (UX, High: the oath cannot be refused on a 640 px tall phone), #1726 (UX: the raw key `discover_spells` on the floor), #1727 (UX: three foes lose their names), #1728 (UX/Art: the Green Descent's fights), #1729 (UX/Core/Narrative: the rare merchants), #1730 (UX: English die faces in French), #1731 (UX: dark calling bars, small phones), #1732 (Core: the mage wins 22%). Suite 6,047 passed, 207 skipped, 0 failed (CI). Simulator 84,000 climbs: 0 problems; win % H0-H5 15.3 / 9.9 / 7.5 / 5.6 / 3.0 / 0.7. Real walks now on the live layout; those of 2.10.338 and 2.10.365 ran on an older one. | not measured (CI only) | [l3-2.10.411.md](l3-2.10.411.md) |
| 2.10.365 (`32458140`, Tower only) | 2026-12-18 | Pass, three reading findings: #1669 (UX: the Strand Colossus covers the foe's name and bar), #1670 (UX: the mage's spell and passive strips need a swipe), #1671 (Core/UX: a Mana face says +2, the meter pours 1). Suite 5,923 passed, 205 skipped, 0 failed; format and analyze clean. Simulator 40,000 climbs: 0 problems; win % H0-H5 12.7 / 8.1 / 5.5 / 4.5 / 2.5 / 0.3; warrior (Carver) 11.1% / 2.6% as the bot plays it, 17.3% / 4.9% when it rerolls for Fury; mage (Drawer) 17.5% / 7.1%. 5 real walks, 29 pictures, 20 animated bosses: no break. | 2,995 s (full suite, shared machine) | [l3-2.10.365.md](l3-2.10.365.md) |
| 2.10.338 (`64d3d780`, Tower only) | 2026-12-13 | Pass, three findings: #1616 (Core, Medium: the Stranger's map scrap lists events the landing never holds, 64% of its lines), #1617 (Core, balance: wins about half of 2.10.152's, a fresh warrior a third behind the mage, floor 10 a wall), #1618 (UX, Low: Back leaves the floor from under a pop-in). Suite 5,850 passed, 205 skipped, 0 failed; format and analyze clean. Simulator 40,000 climbs (rules 22, every calling, Heat 0-5 and a fresh account): 0 problems; no ambush or rival on floors 1-3. 11 real walks through the screens (resume, Back, boss floors, death, end screen): no flow break. | 2,869 s (full suite, shared machine) | [l3-2.10.338.md](l3-2.10.338.md) |
| 2.10.152 (Tower only) | 2026-12-04 | Pass, three findings, all UX/Art screens: #1376 (arrival pop-in overflows in FR at Heat 5 and with many rows), #1377 (no Shrine/Cache door pictures; main v2.10.156 added them), #1378 (cut text at 360 FR, doll, Courtier button). Whole suite three times (5,464 tests), 0 failed, no flaky test; format and analyze clean. Simulator 45,000 climbs per configuration: the fresher trials neutral, callings tighter (spread 1.7 pts), no new death spike. Audit: 0 problems. | 1,865-2,149 s a run (whole suite) | [l3-2.10.152.md](l3-2.10.152.md) |
| 2.10.101 (`34b76215`, Tower only) | 2026-12-02 | Pass, three findings: #1316 (UX, Low: mid-word breaks at 320 FR 1.3× in the pouch hints, Confirm/Change buttons and gear step), #1317 (Core: with the doors on floor 8 is a death spike, 3.7% to 6.9% of climbs; doors are off), #1318 (Cleanup: 3 unused strings). Tower and fight tests three times (926 tests), 0 failed, no flaky test; `dart format` clean, `flutter analyze` no issues. Simulator 45,000 climbs per configuration (live, weather, doors, both): ladder whole, Ash out of reach, weather a little easier, doors and weather tighten the calling spread. Data audit: 0 problems. Saves: resume at every pick, rules 1-13, old saves: 0 problems. | 680-694 s a run (Tower and fight files) | [l3-2.10.101.md](l3-2.10.101.md) |
| 2.1.1 (`70888c2a`) | 2026-11-24 | Pass, one Low finding for UX (#1139: Tower level-up stat names break mid-word at 1.3× on 320 dp, app-bar titles cut). The 1.996 findings (#1098, #1099, #1101) are fixed. `dart format` clean, `flutter analyze` no issues, full suite 4,430 tests three times, 0 failed, no flaky test. Simulator (800 runs): encounter win 78.4% (same), spread 5.0. Cross-reference audit: 0 problems. 9 screen configurations and the whole ink Tower at 320 FR 1.3×, 360, 412: no overflow, no stuck screen. | 1,473 / 1,516 / 1,482 s (sharded, serial) | [l3-2.1.1.md](l3-2.1.1.md) |
| 1.996.0 (`c2cfc18f`) | 2026-11-23 | Pass, four Low findings (#1098 to #1101: three layout points for UX at 1.3× text and on a long boss name, one spelling for Narrative); no blocker, crash or lost progress. `dart format` clean, `flutter analyze` no issues, full suite 4,358 tests (v1.992, twice, same result for every test) and 4,366 (v1.996), 0 failed, no flaky test. Simulator (800 runs): encounter win 78.4% (74.4), attempt 48.0% (43.6), spread 4.7 (5.4), late bosses closer to the curve. Cross-reference audit: 0 problems. Screens at 412, 360, 320 in EN and FR, 1× and 1.3×. | 1,413 / 1,411 / 1,487 s (sharded, serial) | [l3-1.996.md](l3-1.996.md) |
| 1.888.0 (`56d2d756`) | 2026-11-10 | Pass, five findings (#891 to #895): the late bosses and chapters 6 to 8 are harder than at 1.696 and a run earns 25% less gold (Core and the user, #895); small-phone layout points for UX-2; 12 American spellings for Narrative. `dart format` clean, `flutter analyze` no issues, full suite 4,053 tests, 0 failed, 3 skipped (UX's permanent skips). Simulator (800 runs, same method as 1.696, the 1.696 code re-run on the same seeds): 800 of 800 reach the ending in at most 383 steps, encounter win 74.4% (75.5), profession spread 5.4 (7.9), Tower bands all in range, floors 20 and 25 walls. Cross-reference audit: 0 problems; EN/FR pairs and bold counts clean. Screens read at 412, 360 and 320 px in English and French: no overflow. | 1,397 s (23 min 17 s) (one process) | [l3-1.888.0.md](l3-1.888.0.md) |
| 1.696.0 (`0d5f71e5`) | 2026-11-03 | Pass, one finding for UX (#688: the fight's dice board is a 20 px strip at 320 x 568) and three observations for Core and the user. `dart format` clean, `flutter analyze` no issues, full suite 3,852 tests, 0 failed, 0 skipped. Simulator (800 runs, same method as 1.501): bosses on the curve (mean 48.7%, every boss within 6 points), but the ordinary fights are easier (encounter win 75.5% against 66.8%) and the mage leads (spread 7.9 against 1.9). Cross-reference audit of all gamedata: 0 problems. 21 screens and widgets read at 412, 360 and 320 px in English and French. Guards added for the user's feedback of v1.665 to v1.696. | 1,426 s (23 min 46 s) (one process) | [l3-1.696.0.md](l3-1.696.0.md) |
| 1.654.0 (`1a59f62e`) | 2026-10-30 | Pass, two small findings (#650, #651). `dart format` clean, `flutter analyze` no issues, full suite 3,793 tests passed, 0 skipped. Cross-reference audit of all gamedata (45 tables, 2,857 references, the story graph's 1,156 choices): 0 problems. 13 new screens and widgets read at 412, 360 and 320 px in English and French: no overflow. No simulator batch (the user's standing instruction); the band tests in the suite pass and Core's #645 moved no band. | 21m39s (one process) | [l3-1.654.0.md](l3-1.654.0.md) |
| 1.473.0 (`c19b9d0`, #407) | 2026-10-17 | Pass, partial screen read. `dart format` clean, `flutter analyze` no issues, full suite 2,941 tests passed (942 s). Simulator: encounter win 69.2% on 800 runs (the difficulty review's 70% aim; attempt win 36.1% against 45.0% at 1.285.0 by design), class gap closed, bosses won 59% on average (above the curve). 0 scenes unreachable; exploring runs reach 96.8% of 440. Six new gamedata tables audited: 0 problems. One finding for UX (the story text's room on a small phone). v1.474 to v1.477 landed during it. | 15m42s | [l3-1.473.0.md](l3-1.473.0.md) |
| 1.285.0 (`5a416c6`, #215) | 2026-10-14 | Pass. `dart format` clean, `flutter analyze` no issues, full suite 2351 passed, 0 skipped. Simulator compared with 1.274.0: no regression (800-run check 45.0% against 39.8%, the rise being the boss curve). 0 scenes statically unreachable; exploring runs reach 97% of 426 scenes. 40 guards added (full map, harbour and crossing). No finding on `main`. | 16m32s | [l3-1.285.0.md](l3-1.285.0.md) |
| 1.274.0 (`b0218e6`, #202) | 2026-10-13 | Pass. `dart format` clean, `flutter analyze` no issues (14 s), full suite 2216 passed, 10 skipped (the layout guards waiting for #203). 100-run and 800-run simulator batches compared with the 1.270.0 baseline and 1.264.0: no regression (800-run check 39.8% against 40.0% at 1.270.0; 36.7% at 1.264.0, the rise being chapter 5, #196). 0 scenes statically unreachable; exploring runs reach 96% of 426 scenes. No finding on `main`; four on PRs under review. | 14m50s | [l3-1.274.0.md](l3-1.274.0.md) |
| 1.264.0 (`ef2e38b`, #186) | 2026-10-12 | Pass. `dart format` clean, `flutter analyze` no issues (15 s), full suite 2141 tests all passed. 100-run simulator batch compared with 1.256.0: no regression (800-run check 36.7% attempt win against 37%). 0 scenes statically unreachable; exploring runs reach 97% of 415 scenes. Cross-reference audit clean. One issue filed (#182) and fixed (#184) during the cycle. | 14m32s | [l3-1.264.0.md](l3-1.264.0.md) |
| 1.254.0 (`76c8773`) | 2026-10-12 | Pass (first baseline). `dart format` clean, `flutter analyze` no issues (31 s), full suite 2113 tests all passed. Cross-reference audit found no dangling skill, tree, merge, enemy-move, loot or effect references, and every skill has French text. No issues filed. | 14m44s | this file |

Notes from the 1.254.0 baseline:

- The reports in `docs/simulation/` then dated from 1.228.0 (regenerated on
  1.256.0 in #176).
- The guards added with it: `test/qa_strings_test.dart` (string table and
  `tr()` keys), `test/qa_data_refs_test.dart` (gamedata cross-references),
  and `test/qa_story_fr_test.dart` (French typography of the story graph's
  bare `fr` keys, which `french_data_lint_test` does not read).

## What a yes rests on

A rule is checked through the app's own start, never only in the simulator.
From 2.10.470 to 2.10.539 the simulator and every test played the Green
Descent's new rules while no player had them: the app began a descent another
way. Before a written yes on a rule or a number:

1. Begin a new game through the app (`TowerController.start`, or the menu), save
   it, open the app again, and read the rule on that run.
   `test/qa_app_start_is_sim_start_test.dart` holds the app's game to the
   simulator's, field by field.
2. See it once on the real screens, begun from the menu: the page, the fight,
   the store or the end it changes, in French at 384x832 and in English at
   360x640.
3. Then the simulator, on the same seeds, for the wins and the caps.
4. Open a game saved on the version before: it keeps its rules and finishes.
5. Run the tests the change can break: those of the screens and rules it
   touches, and those `python3 docs/qa/touched_tests.py <base> <head>` lists
   (a word on a plate broke one on 2.10.541 that the first list missed). On the
   head itself: a new head, even a small one, needs its own yes.

`python3 docs/qa/reach.py .` lists what no screen can reach (only the
simulator, only the tests): read its new names at each L3.

## CI shards

CI splits the suite across four runners by file time, not by name:
`tool/shard_tests.py` assigns the files (heaviest first, to the lightest
shard) from `test/shard_weights.json`, and fails if a file is dropped or
doubled. A new file needs no entry (it counts as the median file). Refresh the
weights now and then, with `flutter test --reporter json > report.json` and
`tool/shard_weights_from_report.py report.json`.

**The simulator tests and pull requests.** Four files play whole simulated
runs (`boss_balance`, `clash_balance`, `sim_coverage`, `adapt_gap`: about 160 s).
A pull request that changes none of the paths in `tool/sim_gate.txt` (the
combat, data, gamedata, models and providers code, the simulator screen, the
gamedata and story assets, the simulator tests and their helpers, the CI files)
cannot move what they measure, so CI leaves them out and splits the other files
again; main, and any pull request that touches a listed path, run the whole
suite. `test/qa_sim_gate_test.dart` holds the list: every `lib/` file the four
tests read must be under a trigger. To run them anyway, `flutter test
test/boss_balance_test.dart test/clash_balance_test.dart
test/sim_coverage_test.dart test/adapt_gap_test.dart`.

## Picture folders

The pictures of a finished test are deleted (git history keeps them): `hand-test-1.846/` (15 MB), `smoke/` (2.1 MB) and the picture folders of the L3 reports 1.473.0, 1.489.0, 1.501.0 and 1.654.0 (the reports' picture links no longer resolve; `git log -- docs/qa/<folder>` finds them). Kept: `hand-test-1.863/` (until the user has finished testing it), `l3-1.696.0/` (the last L3) and `village-hubs-1.851/` (cited by `docs/proposals/town-chart-framing-and-labels.md`). The next hand-test PR deletes the previous folder.
