# The Tower on the bot: a sweep of 57,600 climbs, and what it found (v2.10.54, rules 5)

QA, asked by the Manager for the user's "generate multiple playthroughs, test the bugs and propose improvements for the Tower". No `lib/` edit. The driver is `test/qa_tower_sweep_test.dart` (inert without `TOWER_SWEEP_OUT`), the tables come from `python3 tool/qa_tower_sweep_report.py` (the full output is `tower-sweep-2.10.54/report.md`; the careers' raw rows are `careers.json`).

## What was run

- **57,600 climbs** on the live ruleset (rules 5, events 2, coins on, `playTowerRun`): seeds 1 to 600 x Heat 0 to 5 (Embers, Smoke, Flame, Pyre, Ash) x no unlocks and every unlock x eight ways to take cards: `greedy` (the bot's own, the balance reference), `random` (one time in ten none), `first`, `last`, `refuse` (never takes a card), and `die`, `spell`, `gamble` (take that kind whenever dealt). The calling cycles through those open (warrior, rogue, mage with no unlocks; cleric and ranger too with every unlock), the people is drawn by the seed.
- At every choice the driver checked the run: no exception or stuck climb (a 1,500-choice cap), coins, health, potions and floor in range, no check or gear step still pending, no table with the same gift twice, every card taken is really the hero's, a gamble reveals what was under it, and on every 8th seed the run is saved and read back (same JSON, same hero, same offer).
- **Careers**: 40 players with nothing, climbing at Heat 0 and 40 climbing the Heat as it opens, buying the cheapest unlock, then the perks, then the trims as the marks come (`careers.json`).
- A **check that the numbers are the game's**: the same sweep reproduces Core's rules-5 baseline (`docs/simulation/tower-early-floors.md`, 2,000 seeds) within the noise of 600 seeds:

| | none f10 / f20 / top | every unlock f10 / f20 / top | Heat 3, every unlock f10 / f20 / top |
|---|---|---|---|
| Core, rules 5 as built | 30.3 / 3.55 / 0.20 | 80.2 / 43.3 / 9.15 | 74.0 / 28.9 / 3.90 |
| this sweep (greedy, 600 seeds) | 28.3 / 3.5 / 0.2 | 78.5 / 43.0 / 9.3 | 71.3 / 27.0 / 4.3 |

## Bugs

**None found in the engine.** In 57,600 climbs (and 7,200 of them saved and read back at every choice) there was no exception, no stuck or impossible state, no negative coin, no health above the maximum, no pending gear or check left behind, no table with a repeated gift (the v2.10.18 fix holds), no reward taken and not granted, no run that read back differently, no gamble whose reveal differed from its draw, and the gambles' outcomes follow their weights (loot: gilded 32.4%, twin 25.8%, hoard 10.7%, dud 11.2%, wound 12.2%, spill 7.7% against 35 / 25 / 10 / 10 / 12 / 8; Level Up: bright 33.0%, twin 30.4%, dud 15.0%, wound 11.8%, hex 10.0% against 35 / 30 / 15 / 12 / 8). Every floor event (check, rival, shortcut, parley) is held, none never appears.

Not covered, for want of a hook (below): fight lengths, what each store sold, and a check's result (the next fight clears it before a choice sees it). The **real-screen** side was tried with the playthrough driver (`qa_tower_playthrough_test`, 412 x 860 to 320 x 568): it passed the new Level Up and loot tables and the checks; it stopped at the new gear step ("Equip the Bronze Cutlass?"), which is a driver gap not an app bug and is fixed in the driver (`tower_gear_replace_yes`); its runs end on floors 2 to 4 (a hero with no unlocks), so it cannot reach the late game. A pick of callings and peoples that are locked at creation stops it too. See "What QA needs".

The balance findings below are the real problems; three are filed as `qa` issues for Core: **#1240** (the elf), **#1241** (rogue and ranger on the floor-10 boss, the mage on floors 1 to 3), **#1242** (floor 4 for a new player).

## Numbers

**By Heat** (greedy, 600 climbs a cell):

| | top won | median floor | reach 20 |
|---|---|---|---|
| Heat 0, every unlock / none | 9.3% / 0.2% | 17 / 8 | 43.0% / 3.5% |
| Heat 1 Embers | 4.2% / 0.2% | 14 / 7 | 32.0% / 2.2% |
| Heat 2 Smoke | 4.2% / 0.2% | 12 / 7 | 29.3% / 1.3% |
| Heat 3 Flame | 4.3% / 0.0% | 11 / 7 | 27.0% / 1.0% |
| Heat 4 Pyre | 1.7% / 0.0% | 11 / 7 | 24.7% / 0.7% |
| Heat 5 Ash | 1.3% / 0.0% | 11 / 7 | 20.5% / 0.3% |

Marks a climb (every unlock): 26 at Heat 0, 41 at Heat 5 (the x2.25 is mostly eaten by shorter climbs). Coins earned a climb: 43 at Heat 0, 27 at Heat 5 (won climbs: about 94).

**By calling** (every unlock, Heat 0 to 5): cleric top 5.6% / reach 20 38.6%, mage 4.9% / 27.8%, ranger 4.6% / 28.8%, warrior 4.6% / 27.8%, **rogue 1.2% / 24.2%**. **By people**: human 9.8%, voidkin 8.4%, orc 6.0%, dwarf 3.1%, **elf 0.4%** top; reach 20: human 42%, orc 42%, voidkin 40%, dwarf 25%, elf 14%.

**Where they die** (greedy, Heat 0): with every unlock the boss of floor 20 (11.0% of climbs; claimant_morrow), floor 9 (10.2%), the boss of floor 10 (9.5%), the top boss (7.3%), the warden of floor 15 (7.2%); with no unlocks floor 8 (15.3%), floor 4 (13.7%), floor 9 (12.5%), the boss of 10 (11.8%), the warden of 5 (10.0%). The killers across all heats: inquisition_soldier 1,093, inquisition_legate 1,046, angel_sentinel 916, white_soldier 494, claimant_morrow 357, demon_imp 332; frenzied (1,694), armored (1,101) and venomous (1,072) are the affixes on the floors that ended a climb; 7.6% of deaths on an ambush floor and 14.3% on an Elite floor. Half of the deaths (49 to 54%) are before floor 10 at every Heat.

**Cards and gambles** (greedy): the Level Up table's **die and spell cards are taken 0 times in 10,860 and 10,547 deals**, its rank-ups 51.8%, skills 43.2%, stat picks 100%, gambles 10.1% (only a good outcome, the hero reads the back); the loot table's gear 28.9%, bundle 33.3%, purse 39.1%, gamble 61.0%; oaths 97.7%. Policies (every unlock, Heat 0, top won): greedy 9.3%, **spell 10.3%**, gamble 7.5%, **die 2.8%**, first 2.5%, random 1.0%, last 0.8%, refuse 0.0% (reach 20: 43, 45, 41, 36, 24, 21, 18, 0.5%).

**Coins**: earned 42.8 a climb, **left unspent 23.4 (55%)**; a won climb earns 94 and leaves 51 unspent.

**Events** (greedy): a check on 1.2 floors a climb, a shortcut 0.6, a parley 0.5, a rival 0.4; a rival is outrun 43.3% of the time; a shortcut is taken only with the health, so it never fails where a choice can see it; a failed check drops the hero 0.3 to 0.4 times a climb.

**Careers** (a player with nothing, the cheapest unlock first, Heat 0 / climbing the Heat): the first unlock on climb 1, the whole tree of ten (210 marks) on climb **14** (12 to 16), the whole shop of 665 marks (tree, eight perks, five trims) on climb **31** (27 to 33) / 29, the first win of the top on climb 19 for the 32 of 40 players who won before the shop was complete. A climb pays 23 marks on average over a career. The v2.10.0 note said about 18 climbs (Heat 0) and 15 (climbing the Heat) for the shop: rules 5 has about doubled it.

## Top five balance findings

1. **The elf is broken with unlocks** (#1240): top 0.4%, reach 20 14% against 40 to 42% for human, orc, voidkin. Its max health with every unlock is 39 / 21 / 34 (warrior / mage / rogue) against 68 / 43 / 57 for the human: the v2.9.4 trim (.01 of max health per unlock) overshoots now that rules 2 to 5 lean on health. The dwarf (55 / 36 / 48; top 3.1%) is half way there.
2. **Heat's steps are not a ladder**: Embers alone halves the top (9.3% to 4.2%), then Smoke and Flame leave the top where it is (4.2%, 4.3%) and only reach 20 and the median fall (43 / 32 / 29 / 27% and 17 / 14 / 12 / 11), then Pyre and Ash take it to 1.7% and 1.3%. The top is a cliff: a x1.05 on the foes is enough to halve it. Smoke (one affix more on wardens and bosses) and Flame (healing 15% to 5%, more Elites) cost the player a few floors but not the win; if each Heat is meant to feel harder, the curses before Pyre are the ones to look at, and a Heat's top rate would be the tuning number.
3. **The opening is a wall for a new player** (#1242): 13.7% of no-unlock climbs end on floor 4 (3.0% on floor 3, 4.3% on floor 2), then 15.3% on floor 8; 72% end before floor 10; a new mage dies before floor 5 in 30% of climbs, a rogue 25%, a warrior 14%. The 25% health back and the forced ambush stop at floor 3, and floor 4 is where the soldier arrives. Mage and rogue need a gentler first floors (#1241).
4. **The Level Up table's die and spell cards are dead cards for the bot, and a trap if taken**: 0 of about 21,000 deals taken; forced, the die cuts the top from 9.3% to 2.8% (reach 20: 43% to 36%) because it costs the skill or rank-up beside it; the spell is no better than the bot's own pick (10.3% against 9.3%, inside the noise of 600 seeds). Either give those two cards a reason to be taken (a die that is an upgrade, a spell that tops up) or draw a skill or a rank-up in their place: today a third of a Level Up table is a card nobody should take.
5. **Coins have too few sinks**: 55% of the coins earned are never spent (23 of 43 a climb; 51 of 94 in a won one). The bot buys the salve, the bundle, the boon and one reroll when no skill is dealt, never banishes; a player who rerolls and banishes will spend more, but the income is twice the use: either more to buy (a stall that sells a second boon, a banish that is cheaper after the first) or about 40% fewer coins on the floors.

Also worth knowing: the **rogue** reaches the top in 1.2% (others 4.6 to 5.6%), because the boss of floor 10 ends 14.6% of rogue and 17.9% of ranger climbs (cleric 2.5%) (#1241); the **mage's first three floors** end 9.2% of its climbs with every unlock (others under 2%). The first-win bonus and the careers show that the shop is still reachable (about 30 climbs), and that the first win comes late (climb 19): the wall of the early floors is paid in time, not in lost progress.

## Against the last numbers

Core's rules-5 baseline holds (table above, within the noise of 600 seeds). v2.9.0's Heat note (top 26 / 18 / 15 / 12 / 11 / 7% over Heat 0 to 5) is from before rules 2 to 5: the top is now 9.3 / 4.2 / 4.2 / 4.3 / 1.7 / 1.3%, a third of it at Heat 0 and flat from Heat 1 to 3, and the v2.10.0 note's 26.5% (every unlock, Heat 0) is the one that rules 4 and 5 deliberately took down to 9%. The cleric (13 to 24% after v2.8.5) is now the strongest calling.

## What QA needs (no lib/ edit made)

- **From Core, a fight hook**: `playTowerRun` could take an `onFight(run, floor, outcome, healthLost)` callback (or `TowerRun` keep the last fight's rounds and health lost): the average fight length by band and the damage a floor costs cannot be read without it.
- **From Core, an event hook**: the same for the stores (what a merchant sold, a bargain taken) and a check's result, which the next fight clears before a choice sees it (`onEvent(run, result)`).
- **From UX or QA's own follow-up** (a driver change, QA's): the real-screen playthrough takes a seeded run on rules 5 with every unlock, so a late floor can be reached on the real screens; today it ends on floors 2 to 4.
- To repeat: `TOWER_SWEEP_OUT=sweep.jsonl TOWER_SWEEP_COUNT=600 TOWER_SWEEP_HEATS=0,1,2,3,4,5 flutter test test/qa_tower_sweep_test.dart --plain-name "the Tower sweep"` (about 8 minutes), `TOWER_CAREER_OUT=careers.json flutter test test/qa_tower_sweep_test.dart --plain-name "the Tower careers"`, then `python3 tool/qa_tower_sweep_report.py sweep.jsonl`.
