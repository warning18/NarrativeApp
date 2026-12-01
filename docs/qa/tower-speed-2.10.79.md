# How fast can a Tower climb be? (v2.10.79, rules 8, Heat 0)

The user's request, through the Manager: many playthroughs whose goal is to be quick, with the data to chart. No `lib/` edit. Raw rows are measured by the engine's own records; **the seconds are assumed** (list below) and can be changed without a new run: `python3 tool/qa_tower_speed_report.py speed_live.csv speed_on.csv --tap 0.8 --think 5 ...`. Charts: `tower-speed-2.10.79/summary.csv` (a row per pouches x unlocks x policy x outcome: win rate, floors, rounds, taps, screens, minutes median / p10 / p90 / mean, minutes with no reroll, minutes of play per win) and `wins.csv` (every won climb with its minutes, taps and screens); the full tables are `tower-speed-2.10.79/report.md`. Sweep: `test/qa_tower_speed_test.dart` (`TOWER_SPEED_OUT=x.csv TOWER_SPEED_POUCH=live|on|off`, `TOWER_SPEED_TRACE=<seed>:<unlocks>:<policy>` to print one climb).

## What was played

104,000 climbs: seeds 1 to 2,000 x no unlocks / every unlock x **13 policies** x the pouches as the app has them (**live**: off) and **on** (clans' and loot's, the bot's own pouch or the first one). Every unlock plays all five callings (400 climbs each by seed), no unlocks the three open ones (warrior, rogue, mage). The hero's fights are the bot's own and headless: **a policy changes only what happens outside the fights** (the cards, the rerolls and boons bought, the pouch opened); the bot's events (shortcuts, parleys, bargains, the stall) are its own rule and QA has no hook to skip them, so their cost is measured (below) but a "never open the stall" or "skip every parley" bot cannot be played. The dice (rerolls inside a fight, auto-landing) are likewise not simulated: they are in the time model, not in the outcomes.

Policies: **base** (the bot's own; rerolls of boon tables and boons bought at the stall on), **nore** (its cards, no table rerolls, no boon bought), **first** (the first card of every table, the first pouch), **speed** (the first card that is not a gamble or an oath, the first pouch, no rerolls: the "speed bot" of the request), **refuse** (no card ever), **skip_purse**, **skip_gamble**, **skip_statPick**, **skip_spell**, **skip_bundle**, **skip_gear** (the bot's own pick, but a table whose pick is that kind is refused), and the combinations **skip_purse+gamble**, **skip_purse+gamble+statPick** ("speed but still wins" candidates).

## The time model (assumptions, seconds)

Dice round at normal speed **2.7 s** (UX's measurement: the throw 1.7 + the dice at rest 0.45 + the resolve 0.45), **+2.25 s a reroll**, **one reroll a round** assumed (the "no reroll" column is the lower bound), every tap **0.8 s** and two taps a round (Roll Dice, Confirm); a fight costs Fight, Enter Battle and Victory Return (three taps), a floor read of 1.5 s and three screen changes of 0.4 s; a card table is **weighed in 5 s** (1.5 s for the speed policies), 2 taps to take, 1 to refuse; a pouch step 1 tap and 1 s; a stat pick, the gear step and a gamble's reveal 2 s each; a table reroll 1 tap and 1.2 s; events: a check 1.5 s and a tap, a shortcut 2 s and a tap, a parley 3 s and two taps (talk) or 2 s and a tap, a bargain 3 s and a tap, the stall 3 s plus two taps a purchase. Ground truth would be a stopwatch on a real phone: UX offered to time more of it.

## Headline numbers (every unlock, the bot's own run, 2,000 climbs)

| | win rate | climb, minutes median (p10-p90) | a win | a death | play per win |
|---|---|---|---|---|---|
| pouches live (off) | 11.4% | **17.8** (7.3-30.7) | **29.7** | 16.7 | 164 min |
| pouches on | 14.2% | **20.2** (9.4-32.8) | **31.4** | 18.8 | 147 min |
| no unlocks, live | 0.4% | **7.1** (3.0-13.7) | (26.3) | 7.1 | 1,994 min |
| no unlocks, pouches on | 0.3% | **8.6** (3.3-18.4) | (30.9) | 8.5 | 2,821 min |

A won climb is 21.9 to 41.1 minutes live (**median 29.7, p10 25.4, p90 34.4**) and 20.0 to 44.8 with pouches on (**median 31.4, p10 26.7, p90 36.4**), 183 rounds and 30 fights at the median; a death is 17 minutes and 100 rounds. **Where the 30 minutes of a win go: dice rounds 72% (21.4 min), the card tables 15% (4.6 min), the fight screens 8% (2.5 min), pouch steps 4% (1.2 min, pouches on), stat / gear / gamble steps 2%, events and the stall 1% each, table rerolls under 1%.** If the player never rerolls a die the same win is 18.7 minutes (19.8 on): a floor, and not a simulated outcome.

## What saves time, against what it costs in wins

| (live, every unlock) | win rate | climb median min | vs base | minutes of play per win |
|---|---|---|---|---|
| **base** | 11.4% | 17.8 | | **164** |
| nore (no table reroll, no boon) | 8.1% | 17.6 | -0.2 min, **-3.3 pts** | 227 |
| skip_purse | 8.1% | 17.6 | the same as nore: **the purse tables are free to refuse** | 227 |
| skip_gamble | 7.3% | 17.0 | -0.8 min, -4.1 pts | 241 |
| skip_statPick | 5.5% | 16.7 | -1.1 min, -5.9 pts | 316 |
| skip_spell | 5.0% | 15.4 | -2.4 min, -6.4 pts | 327 |
| skip_bundle | 5.0% | 14.7 | -3.1 min, -6.4 pts | 317 |
| **speed** (first sensible card, first pouch, no rerolls) | **1.0%** | 12.3 | -5.5 min, **-10.4 pts** | 1,334 |
| first (first card) | 1.8% | 12.5 | -5.3 min, -9.6 pts | 747 |
| skip_gear | 0.0% | 10.9 | -6.9 min, -11.4 pts | never won |
| refuse (no card) | 0.0% | 6.8 | -11.0 min | never won |

With pouches on the table has the same shape (base 14.2% and 147 minutes per win; speed 3.8%; first 4.7%; skip_gear 0.0%; skip_purse costs nothing against nore, 10.8% against 10.2%).

**The plain reading: no choice outside the fights makes a winning climb shorter by more than about a minute.** Every policy that lowers the median minutes does it by **dying earlier** (the "speed" bot's median climb is 5.5 minutes shorter because it loses; the minutes it saves on the wins it still gets are 0.9, 28.8 against 29.7). The expected **minutes of play per win rise** with every shortcut: 164 for the bot's own run, 227 for no rerolls, 747 to 1,334 for taking the first card. The rerolls and the boons bought at the stall are worth **+3.3 points of win rate for 0.2 minutes**: the best trade in the Tower. Things that cost nothing and could be skipped: the **Purse pouch / purse tables** (refusing them changes neither win rate nor, by more than 0.1 minute, the time) and, for the player, the weighing of the tables.

**The one saving that costs no win is the player's own reading time:** the same won climbs with the tables taken at a glance (1.5 s instead of 5 s) are **27.5 minutes live (28.9 on) instead of 29.7 (31.4)**, 2.2 to 2.5 minutes less. That is a UX lever (a clear "best card" cue) and not a rule.

## Shortcuts, and who wins fastest

Wins with **0 / 1 / 2 / 3+ shortcuts** taken: median 31.7 / 29.8 / 30.2 / 28.6 minutes (30 / 29 / 28 / 27 fights): **about 1 minute a shortcut** (a shortcut skips a floor or three; the bot takes them when it is healthy). By calling (every unlock, live; minutes of play per win): **mage 137** (a win in 27.0 minutes median, p10 24.1), rogue 149, cleric 155, warrior 184, ranger 208; with pouches on cleric 108, mage 128, rogue 148, warrior 154, **ranger 285**. The fastest wins belong to the mage and the cleric (fewest rounds, 151 to 182); the ranger's 175 to 180 rounds are as many as the warrior's but it wins least often (8.8% live, 7.0% on), which is what makes its minutes of play per win the longest.

## The fastest winning climbs found (every unlock)

1. **Seed 1605, pouches on, base, cleric (voidkin): 20.0 minutes**, 92 rounds, 23 fights, 491 taps, 105 screens. What made it fast: **two shortcuts** (floors 1 and 7: 7 floors and 7 fights saved), **six table rerolls and four boons bought** (the only cheap power), 3 parleys talked (2 passed), no fight over 11 rounds (the floor-5 warden 10, the floor-20 boss 11, the top 6), 34 tables all taken, 0 refused.
2. Seed 1210, pouches on, first, cleric (voidkin): 20.2 min, 101 rounds, 32 fights (it won with a cheap card each floor, a lucky one: the policy wins 4.7%).
3. **Seed 776, pouches live, base, mage (orc): 20.2 minutes**, 105 rounds, 24 fights, 475 taps (the mage wins in fewer rounds than any other calling).
Others at 20.5 to 20.9: clerics (voidkin, dwarf, elf) with the first-card policy.

The floor of a winning climb at these assumptions is **about 20 minutes** (92 rounds); 19 to 20 with no reroll at all.

## Not done, and what it would take

A "never open the stall", "skip every parley", "shortcut whenever offered" and "no rerolls in the fight" bot needs **a hook in the bot for the events and the dice** (a `skipEvents` policy argument; the fight's reroll choice), as `pouchChoice` was for the pouches; with it QA can run the policy the request describes. Until then the measured costs are: events 1% (0.4 min a win), the stall 1% (0.3 min), the parleys and shortcuts at the numbers above.
