# Tower: the plan after QA's sweep (a small version now, then the pouch)

Core. Design only: nothing here is built. It folds QA's sweep of 57,600
climbs (`docs/qa/tower-sweep-2.10.54.md` on `claude/qa-sweep`, issues #1240,
#1241, #1242) into the next two steps of the Tower:

- **Now**: a small version with numbers only and no new screen.
- **Rules 6**: the pouch (Core's `docs/proposals/tower-card-types.md`,
  variant B), with the fixes that need it.

Every number below was measured on the real code. I made the knobs
changeable on a local copy and played the bot (`playTowerRun`, events 2,
coins on) over seeds 1 to 2,000. The rows marked "to measure" are estimates.

How to read the tables:

- **top**: share of climbs that win floor 30.
- **r20**: share that reach floor 20.
- **f4**: share of climbs that end on floor 4.
- **<5**: share that end before floor 5.
- **none** and **all**: no unlocks, or every unlock.
- Heat 0 unless a row says otherwise.

The baseline reproduces Core's rules-5 numbers exactly: none 30.3% reach
floor 10, 3.5% reach floor 20 and 0.2% win the top; all 80.2%, 43.3% and
9.15%.

## Now (small version): ruleset 6, numbers only

### Does it need a new ruleset?

**Yes.** Every item changes the hero's health or the foes. `towerHeroOf`
rebuilds the hero from the run each time, so a rules-5 climb already under
way would change halfway up. The Heat curses are not tied to any ruleset in
the code today (`towerHeatScaleOf` takes no rules), so they would change
for every climb at once. With `towerRulesLive = 6`:

- climbs already begun keep rules 5;
- QA's rules-5 sweep stays a fair baseline to compare against;
- the change is one `rules >= 6` check per knob.

In the code, the pouch then becomes **ruleset 7**. This doc still calls it
"Rules 6", as the card-types proposal does.

The other way is to hold these numbers and ship them with the pouch as one
Rules 6. That means one ruleset fewer, but the elf stays broken until the
pouch is built.

### N1. Elf and dwarf health with unlocks (#1240)

**The formula.** The health a people gets per unlock is:

`towerPeopleHealthPerUnlock[race]` (elf .01, dwarf .015, the others .03)
× `towerSurvivalHealthPerUnlockScale` 5.33 × the calling's share (warrior
.85, mage 1.15, rogue .75, cleric .90).

With all ten unlocks, a warrior's health factor is ×2.36 for a human, ×1.68
for a dwarf and ×1.45 for an elf.

The trim was set in v2.9.4, when an unlock gave a flat .03. Rules 3 then
multiplied every share by 5.33, which made the gap 5.33 times as wide: the
elf's .02 shortfall per unlock became .107. The trim now overshoots.

**The change.** Elf .025 and dwarf .025. Also human .025 (the new leader)
and orc .0325 (the new last). This lifts three peoples and trims one, which
goes past the user's earlier rule ("trim the two ahead, lift no one"), so it
needs the user's yes.

Top with every unlock, each people forced, 1,500 climbs each:

| people | rules 5 | elf .02, dwarf .025 | elf .025, dwarf .03 | no trim (.03) | **now package** |
|---|---|---|---|---|---|
| dwarf | 5.9 | 10.4 | 14.1 | 14.1 | **12.5** |
| elf | 2.5 | 7.7 | 9.9 | 13.1 | **11.1** |
| human | 13.5 | 13.5 | 13.5 | 13.5 | **11.5** |
| orc | 8.8 | 8.8 | 8.8 | 8.8 | **11.5** |
| voidkin | 12.0 | 12.0 | 12.0 | 12.0 | **12.9** |
| spread | 11.0 pts | | | | **1.8 pts** |

Over Heat 0 to 5 (2,000 climbs a Heat), the average top by people goes from
1.8–7.4% to **5.8–7.8%**. Reach-20 for the elf goes from 15.6% to 33.8%.

The early floors' damage factor follows the new health, as rules 5 intends.
`tower_rules5_test`'s ×1.35 to ×2.56 range must be re-read for ruleset 6.

### N2. The wall on the first floors (#1242, the mage's half of #1241)

The change:

- Floor 4 of the curve: 3.0 → **2.4**, as a ruleset-6 override, because
  `towerSurvivalScale` is shared with rules 3 to 5.
- A new knob, `towerEarlyCallingScale`, on floors 1 to 4: the foes ×**.80**
  for a mage and ×**.90** for a rogue.
- Floors 1 to 3 keep their ambush and their damage. The user asked for them
  to threaten.

| none (no unlocks) | rules 5 | floor 4 at 2.5 only | floor 4 at 2.5, 35% health back | **now package** |
|---|---|---|---|---|
| ends on floor 4 | 11.5% | 7.1% | 6.7% | **4.0%** |
| ends before floor 5 | 21.1% | 16.8% | 15.9% | **10.9%** |
| mage / rogue / warrior, before floor 5 | 33.1 / 17.5 / 13.4% | 29.7 / 12.0 / 9.1 | 28.5 / 11.3 / 8.5 | **18.7 / 6.1 / 8.3%** |
| reaches floor 10 / floor 20 / wins the top | 30.3 / 3.5 / 0.2% | 32.7 / 3.8 / 0.35 | 33.5 / 4.2 / 0.35 | **36.1 / 4.5 / 0.4%** |
| median floor | 8 | 8 | 8 | **9** |

The target, floor-4 deaths halved, is met: 11.5% → 4.0%.

- At Heat 3 with no unlocks, floor-4 deaths go from 12.9% to 4.2%.
- With every unlock, deaths before floor 5 go from 3.1% to 1.2% (the mage
  from 8.0% to 2.0%).
- QA's guard bands still hold: median 6 to 10, floor 20 between 2% and 8%,
  top with none at most 1%, top with all between 6% and 15%.

### N3. The callings and the floor-10 boss (rogue and ranger, #1241)

The change, on the warden and boss floors (`towerProfessionPeakScale`):

| calling | peak scale | was |
|---|---|---|
| rogue | **.94** | .98 |
| ranger | **.84** | .88 |
| cleric | **1.03** | 1.08 |

On top of that, the ranger's ordinary-floor scale (`towerSurvivalProfessionScale`)
goes from .96 to **1.00**: it was strong on ordinary floors and weak at
bosses. All of this applies from ruleset 6.

I also tried rogue .90 and ranger .82: the rogue overshot (top 13.5% at
Heat 0 against 10.1%).

| top with every unlock, average of Heat 0–5 (Heat 0 in brackets) | rules 5 | **now package** |
|---|---|---|
| cleric | 3.7 (7.0) | **7.1 (12.5)** |
| mage | 5.8 (11.2) | **8.0 (13.5)** |
| ranger | 4.9 (11.4) | **7.2 (12.1)** |
| rogue | 2.8 (7.9) | **6.3 (12.3)** |
| warrior | 4.2 (8.0) | **6.2 (9.8)** |
| spread | 3.0 pts, rogue last | **1.8 pts** |

The target, callings within about 2 points, is met.

Not fixed: the boss of floor 10 still ends 22% of ranger climbs from Heat 2
(it was 21%). The ranger makes it up later in the climb. See Rules 6, R6.

### N4. The Heat ladder

Each curse, old value → new:

| curse | knob | old | new |
|---|---|---|---|
| Embers | `towerHeatFoeScale` (every floor) | ×1.05 | ×**1.02** |
| Smoke | `towerHeatPeakAffixes` (extra affixes on wardens and bosses) | +1 | +**2** |
| Flame | `towerHeatEliteBonus` (more Elites, floor 11 up) | +.05 | +**.10** |
| Pyre | `towerHeatPyreFoeScale` (floor 11 up) | ×1.04 | ×**1.03** |
| Ash | `towerHeatAshFoeScale` (floor 11 up) | ×1.12 | ×**1.09** |

Every curse is read behind `rules >= 6`.

Top with every unlock, 2,000 climbs per Heat:

| Heat | 0 | 1 Embers | 2 Smoke | 3 Flame | 4 Pyre | 5 Ash |
|---|---|---|---|---|---|---|
| rules 5 (QA, 600 seeds) | 9.3 | 4.2 | 4.2 | 4.3 | 1.7 | 1.3 |
| rules 5 (2,000 seeds) | 9.15 | 5.6 | 4.8 | 3.9 | 1.35 | 0.9 |
| N1 alone (old curses) | 11.85 | 7.2 | 6.15 | 5.3 | 1.85 | 1.2 |
| **now package** | **12.05** | **10.2** | **8.05** | **6.1** | **3.9** | **1.45** |
| reach 20, now package | 49.4 | 46.0 | 42.4 | 36.5 | 33.4 | 27.1 |
| the manager's target | 9 | 7 | 5.5 | 4 | 2.5 | 1.5 |

- Each step now costs 1.9 to 2.5 points, an even ladder. Before, Embers cost
  3.5 points and Smoke and Flame barely moved the top.
- The whole ladder sits about 2 points above the target because Heat 0 rose
  (N1 lifts three peoples).
- If the user wants Heat 0 back near 9%, raise rules 4's late-floor factor
  (`towerRoundTwoUpperScale`) from 1.03 to about 1.05. Its note says +.03
  cost 2.6 points. To measure.

What each curse did alone (with N1):

| curse change | effect on the top |
|---|---|
| Embers 1.02 | Heat 1 from 7.2% to 9.15% |
| Smoke +2 affixes, Flame Elite +.15 | Heat 2 7.2%, Heat 3 4.9% |
| Flame Elite +.10 | Heat 3 5.35% |
| Pyre 1.03 | Heat 4 from 2.6% to 2.85% |
| Ash 1.09 | Heat 5 from 1.2% to 1.35–1.5% |

### N5. The Level Up table's die card (QA's finding 4)

**Why the bot never takes a die or a spell.** The Level Up table always
deals:

1. a clan's card first,
2. then a skill or a rank-up,
3. then a die or a spell.

`towerBotChoice` takes a clan's gift whenever one is on the table, so it
never gets as far as the third card. The value of the cards is a separate
question:

| policy, every unlock | top |
|---|---|
| greedy bot, rules 5 | 9.15 |
| always take the spell, rules 5 | **10.45** (+1.3) |
| always take the die, rules 5 | **5.0** (−4.15) |
| greedy bot, now package, Heat 0 / Heat 3 | 12.25 / 6.1 |
| always take the spell, now package, Heat 0 / Heat 3 | **14.65 / 7.3** (+2.4 / +1.2) |
| a second skill in the die-or-spell slot, Heat 0 (with N1) | 10.55, against 11.85: no gain for the bot, within the noise |

- **The spell is a good card that the bot undervalues.** It does better
  than the clan's gift.
- **The die is a trap.** It costs the skill or the gift beside it, and the
  bot's die trial keeps the old die most of the time anyway.

**The change now:** that slot deals a **spell** only. Dice leave the Level Up
table and come back in Rules 6's Arsenal pouch, as upgrades only. The
greedy bot never takes that slot, so this does not move the balance numbers
above. For a player, it removes the trap.

The bot's choice changes in Rules 6 (R2), because it moves the reference
tops.

### N6. Shop length (marks)

A new `towerMarksScale` = **1.25** on the marks a climb banks, rounded down
like Heat's factor. It applies wherever the marks are paid, so it needs no
ruleset: a climb under way banks the new rate when it ends.

QA's careers driver: 40 players climbing at Heat 0 and 40 climbing the Heat
as it opens, the median climb on which each step is reached:

| | full tree | whole shop (665 marks) | first win of the top | marks per climb |
|---|---|---|---|---|
| rules 5 (QA: 14 / 31 / 19) | 14 | 30.5 / 29 | 19.5 | 23 |
| now package, marks ×1 | 12 | 26.5 / 25 | 16.5 | 26 |
| **now package, marks ×1.25** | **10** | **22 / 21** | 16.5 | 31 |
| now, ×1.25, and coins into marks (R3) | 9 | 20 / 19 | 16.5 | 35 |
| now, ×1.5 | 8 | 18.5 / 17 | 15 | 37 |

×1.25 gets back most of what rules 5 doubled. ×1.5 hits the old note's 18
climbs, but empties the tree in 8 climbs. The user should choose.

### N7. QA's hooks (no balance effect)

These ship with N1 to N6, or before them. See "Hooks for QA".

### Summary of Now

| item | knobs (rules ≥ 6) | measured result |
|---|---|---|
| N1 people health | elf .01→.025, dwarf .015→.025, human .03→.025, orc .03→.0325 | top by people 11.1–12.9% (was 2.5–13.5%) |
| N2 early floors | floor 4 3.0→2.4; mage ×.80, rogue ×.90 on floors 1–4 | floor-4 deaths 11.5%→4.0%; mage before floor 5 33%→19% |
| N3 callings | peak: rogue .94, ranger .84, cleric 1.03; ranger ordinary floors 1.00 | spread over Heat 3.0→1.8 pts |
| N4 Heat | 1.02 / +2 affixes / Elite +.10 / 1.03 / 1.09 | 12.1 / 10.2 / 8.1 / 6.1 / 3.9 / 1.45% |
| N5 die card | the die-or-spell slot deals a spell | the greedy bot is unaffected; the trap is gone |
| N6 marks | ×1.25 (no ruleset) | shop 30.5→22 climbs |
| N7 hooks | `onFight`, `onEvent` | none |
| all together | | none 36.1 / 4.5 / 0.4%; all 85.0 / 49.4 / 12.05%; Heat 3 6.1% |

## Rules 6 (the pouch, ruleset 7 in the code)

| # | item | number change | sim check |
|---|---|---|---|
| R1 | **The pouch, variant B** (`tower-card-types.md`): three pouches drawn by band, then three cards | Band weights: floors 1–10 Gear/Supplies 2× the others, floors 11–20 even, floors 21–29 Skill/Arsenal/Clan 2×. Gamble and Training at 15% each, as today. | **To measure.** Top within ±1 pt of the Now package (12.05%, Heat 3 6.1%), r20 within ±2, none's floor-4 deaths ≤ 5%. If the 1–10 weights ease the wall, floor 4 goes back toward 2.6. |
| R2 | **The Arsenal pouch** | Dice shown only when they beat the die in play (the bot's 4-fight trial, or the faces' mean value), each card saying "+x against yours"; spells fill the rest. Drawn about 1 table in 3 from floor 11. **The bot** takes a spell over a clan's gift unless that clan is within 2 standing of its oath. | Measured: the spell is worth +1.2 to +2.4 points of top over the gift, and the forced die −4.15. The new bot lifts the reference about 2 points: retune with a foe factor of about 1.02. **To measure.** |
| R3 | **Coin sinks** | 1. At a climb's end, coins left become marks, 1 mark per 5 coins. 2. A second stall boon at 25 coins. 3. A banish costs 3 after the first (was 4). 4. Rerolling the pouch step costs 3, as today's reroll. | Measured: cutting income does not help. Warden 3→2 and boss 5→3 cut coins 13%; with smaller purses, 18%. Coins left fell from 26 to 22 and the spent share stayed 45%, because the bot buys less too. A boon at 10 coins: top +1.5, spent share still 45%. The fix is more to buy, not fewer coins. Coins into marks: shop −2 climbs (measured). Target of 70% spent: **to measure** with a bot that banishes and buys the second boon. |
| R4 | **The Heat ladder** | N4's curses kept. | Re-measure with the pouch. Same targets, 2,000 seeds per Heat. |
| R5 | **The early-floor curve** | N2 kept. | Re-measure with R1's band weights: floor-4 deaths ≤ 5%, mage before floor 5 ≤ 20%. |
| R6 | **Callings: the ranger at the floor-10 boss** | A floor-10-only factor for the ranger, about .90, or one affix less on `inquisition_legate` for it. The warrior is lowest at Heat 0 (9.8%): its peak scale about .95. | **To measure.** Ranger death share at floor 10 ≤ 15% at Heat 2+; callings within 2 points at every Heat. |
| R7 | **Heat 0 back to about 9%** (optional) | `towerRoundTwoUpperScale` 1.03 → 1.05 | **To measure.** About −2 points at every Heat. |

## Hooks for QA

These are callbacks on `playTowerRun` and `playTowerBatch`. They only read
the run: nothing is saved, the seeds stream is unchanged, and the balance
does not move.

```dart
/// One fight the bot played (tower_bot.dart), after towerAfterFight.
class TowerFightRecord {
  final int floor;            // the floor fought (a refight: the same floor)
  final bool won;
  final int rounds;           // SimFightOutcome.rounds
  final int healthBefore;     // hero.currentHealth entering the fight
  final int healthAfter;      // after the fight, before the floor's health back
  final int maxHealth;
  final int potionsUsed;      // SimFightOutcome.potionsUsed
  final bool ambush, elite, elitePack, shortcut, hexed;
  final TowerFloorKind kind;  // fight, warden, boss
  final List<String> foes;    // TowerFloor.enemyIds
  final List<List<EnemyAffix>> affixes;
}

/// A floor event the bot met, after it is settled.
sealed class TowerEventRecord { int get floor; }
class TowerCheckRecord extends TowerEventRecord {  // setback's check
  final String ability; final int dc, roll, modifier; final bool passed;
  final int fell;                                   // floors lost
}
class TowerStoreRecord extends TowerEventRecord {  // merchant or bargain
  final TowerEventKind kind; final List<String> bought;  // stock ids
  final int coinsBefore, coinsAfter; final bool bargainTaken;
}
class TowerParleyRecord extends TowerEventRecord { final bool talked, passed; }
class TowerShortcutRecord extends TowerEventRecord { final bool taken, won; }
class TowerRivalRecord extends TowerEventRecord { final bool outrun; }

TowerRun playTowerRun({
  ...,                                                  // as today
  void Function(TowerRun run, TowerFightRecord f)? onFight,
  void Function(TowerRun run, TowerEventRecord e)? onEvent,
});
```

- `onFight` is called in the bot's loop right after `towerAfterFight`, with
  the run after the fight. Die trials (`towerBotRollBest`) are not reported.
- `onEvent` is called from `towerResolveCheck` and `towerAfterEvent` (the
  check), `_botStore` (the store), `towerChooseParley`,
  `towerChooseShortcut` and the rival's resolution. A check's numbers come
  from the roll `towerAfterEvent` already makes. They are returned, not
  re-rolled.
- Cost: S, about 120 lines and a test that the hooks see every fight and
  event of a seeded climb, with the same run with or without hooks.
- I would not add a field to `TowerRun`: it would be saved and would need
  migrating.

## Order of work

| step | who | what | depends on |
|---|---|---|---|
| 1 | user | Yes or no on: N1's lifting and trimming of peoples (or elf and dwarf only); the marks factor (×1.25 or ×1.5); whether Heat 0 should come back near 9% (R7) | — |
| 2 | Core | Hooks (N7), in their own PR or the first commit of step 3 | — |
| 3 | Core | The small version: ruleset 6 with N1 to N5 behind `rules >= 6`, N6, a ruleset-6 baseline doc, the guard bands checked (they hold as measured) | step 1 |
| 4 | QA | Re-sweep on ruleset 6 with the hooks: fight lengths by band, stores, checks | step 3 |
| 5 | UX | The pouch screen, picture first (`tower-card-types.md`) | — (in parallel) |
| 6 | Core | Rules 6 = ruleset 7: R1 pouch, R2 Arsenal and bot, R3 coin sinks; then R4–R7 re-measured on it | steps 3 and 5 |
| 7 | QA | Re-sweep and careers on ruleset 7 | step 6 |

## Uncertainties

- **Noise.** A calling's cell is about 400 climbs (±1.6 points of top); a
  forced people is 1,500 (±0.8); a whole Heat is 2,000 (±0.7). The callings'
  "within 2 points" rests on averages over six Heats.
- **Heat 0 rose.** With every unlock the top goes from 9.15% to 12.05%,
  because N1 lifts three peoples. It is inside the guard band (6–15%) but
  above QA's Heat targets. R7 is the lever.
- **The die and spell findings rest on the bot.** The greedy bot never takes
  that slot, so N5's effect for a player is reasoned, not measured. The
  spell's value comes from forced-spell climbs.
- **Coins spent depends on the bot.** It buys the same things whatever it
  earns, so "spent" will not reach 70% without a bot that uses the new
  sinks.
- **The careers are small:** 40 players per mode, a median.
- **The prototype is not the build.** The mage and rogue factor on floors
  1–4 was a new local knob, and the floor-4 change replaced the shared
  table. The build must put both behind `rules >= 6` and re-run the
  baseline. The ranger's floor-10 wall is not fixed.
