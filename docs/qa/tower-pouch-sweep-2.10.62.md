# The Tower's pouches on the bot (v2.10.62, rules 7, pouches forced on)

QA, asked by the Manager before the pouches go live (`towerPouchLive` is false in the app; the sweep forces `towerPouchOverride` and `towerLootPouchOverride` on). No `lib/` edit. Full tables: `tower-pouch-sweep-2.10.62/report.md`, careers `tower-pouch-sweep-2.10.62/careers.json`. Repeat: `TOWER_SWEEP_POUCH=on` (or `clans`, `off`, `live`) with the usual `TOWER_SWEEP_*` variables, then `tool/qa_tower_sweep_report.py` (which now prints a "Pouches" section).

## What was run

- **50,400 climbs**, pouches on: seeds 1 to 600 x Heat 0 to 5 x seven ways to take cards (greedy, random, first, last, refuse, spell, gamble) x no unlocks / every unlock. The checks at every choice are the sweep's, plus the pouch's fields (the opened pouch, the pouches dealt).
- **6,000 greedy climbs** (seeds 1 to 2000, Heat 0, every unlock) three times: pouches **on** (the clans' and the loot's), **clans only**, **off** (rules 7's knobs, rules 6's tables): the comparison with Core's 23.35%.
- **120 careers** (a player with nothing buying the shop as the marks come).
- The sweep's `greedy` is now **the bot's own rule** (`sweepBotIndex`: the pouch's cards, the purse pouch, round two's, the loot table's, the clans', then K4's spell first). Before v2.10.62 it was a copy that lacked the pouch and K4 branches; the 2.10.56 report's "the bot never takes the spell card" was true of that rule, and K4 is the fix.

## Bugs

**None.** 50,400 climbs: no exception, no stuck climb, no impossible number, no pending gear or check, no run that read back differently (every 8th seed saved and read back at each choice, now also comparing coins, floor, health, potions, Heat and gifts), no reward taken and not granted. One false positive in the driver, fixed: two purse-pouch cards of the same kind (`purse`, no id) are sums, not a repeated gift; the gift key now includes the amount.

## The number Core measured: 23.35%

| greedy, every unlock, Heat 0, 2,000 seeds | top won | reach 20 | median floor |
|---|---|---|---|
| pouches on (clans and loot) | **23.05%** | 62.8% | 20 |
| clans' pouches only | 10.15% | 51.4% | 20 |
| off (rules 7's knobs, rules 6's tables) | 11.40% | 52.3% | 20 |

QA's 23.05% agrees with Core's 23.35% (the noise of 2,000 seeds is about 0.9 points). **The whole gain is the loot's pouches** (+12.9 points over the clans' alone); the clans' pouches on their own are worth nothing measurable (-1.2 against off, inside the noise).

## Against ruleset 6 (`tower-sweep-2.10.56.md`)

| | rules 6 (2.10.56) | rules 7, pouches on |
|---|---|---|
| Heat 0, every unlock: top / reach 20 | 10.8% / 46.5% | **22.7% / 62.3%** |
| Heat 1 / 2 / 3 / 4 / 5 (top) | 10.2 / 9.3 / 6.0 / 4.0 / 1.8% | **21.0 / 14.0 / 13.2 / 9.7 / 4.3%** |
| Heat 0, no unlocks: top / reach 20 | 0.2% / 3.8% | **2.2% / 12.8%** |
| no unlocks, Heat 0: ends before floor 5 / before floor 10 | 10.5% / 67% | **8.8% / 50.5%** |
| climbs a career needs for the whole shop / the first win | 22 / 13 | **18 / 10** |
| coins earned a climb (Heat 0, every unlock) / left unspent | 47 / 26 (55%) | **80 / 47 (58%)** |

By Heat the ladder holds (22.7, 21.0, 14.0, 13.2, 9.7, 4.3) but the steps are uneven: **Embers costs -1.7, Smoke -7.0, Flame -0.8, Pyre -3.5, Ash -5.4** (at 600 seeds a step under about 2 points is noise: Embers and Flame are nearly free).

## Where it dies and who wins

- **The wall is the boss of floor 20** now: 14.7% of every-unlock Heat 0 climbs end there (the claimant Morrow is the third killer overall, 743 deaths), then the top boss 8.5%, the warden of 15 8.0%, the warden of 25 5.5%. With no unlocks floors 8 to 10 still end 37% of climbs (12.0, 12.5, 12.7%).
- **By calling** (every unlock, all Heats, top / reach 20): cleric 17.8 / 63.2, mage 15.0 / 48.8, warrior 14.6 / 56.4, rogue 14.3 / 52.6, **ranger 9.0 / 44.3**. The floor-20 boss ends 20.6% of ranger climbs, 18.5% rogue, 17.6% cleric, 17.5% warrior, **8.3% mage**; the floor-10 boss no longer matters (6 to 10%).
- **By people** (top / reach 20): elf 16.1 / 47.3, orc 15.0 / 51.8, voidkin 14.6 / 61.2, dwarf 12.7 / 50.8, human 12.3 / 55.4. The spread is small (the elf outlier of 2.10.54 is gone); the elf has the best top and the worst reach 20 together.

## The pouches themselves (greedy bot, all Heats)

| pouch | dealt | opened | opened of dealt | what is taken |
|---|---|---|---|---|
| loot: **gear** | 88,181 | 48,478 | **55.0%** | gear 100% |
| loot: purse | 87,605 | 22,748 | 26.0% | purse 100% |
| loot: **supplies** | 88,099 | 14,165 | **16.1%** | bundle 100% |
| loot: gamble | 14,227 | 7,313 | 51.4% | gamble 85%, gear 15% |
| Level Up: dominion | 23,314 | 16,232 | **69.6%** | skill 39%, rank-up 25%, stat 18%, spell 17% |
| Level Up: mire | 21,559 | 5,892 | 27.3% | skill, stat pick, rank-up |
| Level Up: crows | 11,743 | 3,731 | 31.8% | skill, rank-up, spell |
| Level Up: vigil | 10,540 | 3,054 | 29.0% | rank-up, skill |
| Level Up: compact | 10,984 | 2,399 | 21.8% | skill, rank-up |
| Level Up: **penitents** | 21,004 | 1,740 | **8.3%** | spell, skill, rank-up |

- **Dominion is opened in 49% of all clan pouches opened, against 24% of the pouches dealt**; penitents is dealt 21% of the time and opened 5%.
- **The Gear pouch is the bot's first choice** (55% of the loot pouches dealt, the most opened by far) and a Gear pouch is "three pieces to choose from every floor": the +12.9 points are almost certainly that. **Supplies is opened 16%, penitents 8%**: either the bot's rank (`towerBotPouchRank`) never prefers them or they are weak. QA cannot say which with the hooks there are (below).
- **Dead cards**: the Level Up table's **gear card is dealt 30,667 times and taken 633 (2.1%)**; the die card is dealt 26 times, taken 0 (a stray); the spell card is now taken 4,380 of 8,127 (54%), so v2.10.62's K4 closed the 2.10.56 finding. No other card is dealt a lot and never taken (`qa_tower_dead_cards_test`, now with an empty list).
- **Taken by floors**: floors 1 to 10 the Level Up takes are skills (43%), stat picks (22%), spells (17%), rank-ups (16%); floors 21 to 30 rank-ups 72% (a build that has what it needs and only upgrades). On the loot table gear 65% early and purse 47% late.

## Length of a climb

Rounds a climb: median 120 (99 on rules 6), a win 186 (179). At 3 / 5 / 8 s a round (UX's 2.7 s floor, one reroll a round, the player's time): a win is 17 / 23 / 32 minutes, a death 10 / 13 / 18 (`tower-round-qa.md`). The pouches add the pouch screen's tap to every table (33,048 Level Up pouches and 92,704 loot pouches opened over 7,200 greedy climbs, one tap each): **about 17 more taps a climb** (17.5 pouches opened a climb); the minutes above do not include it.

## What QA needs from Core

1. **A way to force which pouch is opened.** The bot opens the pouch inside `playTowerRun` (`towerBotOpenPouch`); `choice` sees only the cards after. With a `pouchChoice` callback (or a policy argument) QA could run "always open Gear / never open Gear / always supplies / always penitents" and say which pouch is overpowered and which is dead, instead of reading the bot's preferences.
2. **A switch for the Gear pouch alone** (`towerGearPouchOverride`) so the ablation "loot pouches without Gear" can be run; it is the likeliest source of the +12.9.
3. Core's call, not QA's: whether a Heat 0 top of 23% (every unlock) is meant, given Heat 3 to 5 at 13 / 10 / 4%; the ladder is smooth from Heat 2.

## What changed in the tests with this

`test/support/tower_sweep.dart`: `greedy` is the bot's own rule (`sweepBotIndex`), the offers record the opened pouch and those dealt, the purse gift key includes the amount, the resume check compares more. `test/qa_tower_sweep_test.dart`: `TOWER_SWEEP_POUCH`. `test/qa_tower_sweep_slice_test.dart`: the 360-climb slice now also runs with the pouches on (about 7 s more). `test/qa_tower_dead_cards_test.dart`: the pinned list is empty (the spell card is taken since K4) and the spell card must stay taken. `tool/qa_tower_sweep_report.py`: the "Pouches" section.
