# The Tower: Core's round of proposals (December 2026)

This note is docs only and changes no code. It lists **new** items in Core's
part of the Tower: its rules, numbers, state, the bot, save and resume, and the
speed of the run logic. It leaves out work that is already planned or under
way: ruleset 7 (K1 to K5, clan pouches, oath pace, gamble layout), the buff to
the weak gift branches, QA's sweep findings and QA's hooks.

## How it was measured

Measurements were taken on `origin/main` (rules 6, events 2, Heat 0, bot coins
`full`):

- The batch, `TOWER_SEEDS=500 flutter test test/qa_tower_sim_test.dart --plain-name batch`,
  plays 2 × 500 climbs. It took **53 s** from start to end: 15 s of play, and
  the rest was compiling and loading.
- A throwaway profile test played 300 climbs without unlocks and 300 with
  every unlock, with counters added to `towerHeroOf` and `towerFloorsFor`.
  The profile test and the counters were reverted afterwards and are not
  committed.
- A throwaway pick-rate test played 2 × 1,000 climbs through the bot's own
  choice function. For each card it recorded whether the card was offered and
  whether it was picked, and for each fight its rounds, its floor and how it
  ended. This test was not committed either.

| | no unlocks | every unlock |
|---|---|---|
| Time per climb | 14 ms | 27 ms |
| `towerFloorsFor` calls per climb (each one builds all 30 floors) | 17.2 | 36.6 |
| `towerFloorsFor` share of the bot's time | **37%** | **40%** |
| `towerHeroOf` calls per climb / per fight | 44.7 / 5.0 | 95.9 / 5.2 |
| `towerHeroOf` share of the bot's time | 8% | 12% |
| Cache key characters built per `towerHeroOf` call | 1,773 | 5,906 |
| `towerHeroOf` from cold (empty cache), floor 29 | 6.7 ms | 4.7 ms |
| `towerHeroOf` when the cache already holds the run | 69 µs | 41 µs |
| Largest save during a climb | 2,798 B (floor 29) | 3,038 B (floor 29) |
| Save JSON decode, parse and encode | 245 µs | 155 µs |

## Ranked table

| # | Item | Size | Risk | Player notices |
|---|---|---|---|---|
| 1 | Build the 30 floors once per climb, through one entry point | S | low | nothing (the floor screen builds a little faster) |
| 2 | Fix Free hand and the reroll counter so both count per table, not per floor | S | low | yes: on rules 4 and later, the first reroll of the second table is free, as the card says |
| 3 | Make the save loader tolerant, so a bad field never silently loses a climb and its marks | S | low | nothing, unless a save breaks; then the climb survives |
| 4 | Make the live rules the default in `towerStart` and `playTowerRun` | M | medium (test numbers move) | nothing |
| 5 | Retire rules 1 to 5 with a load-time migration, then delete their branches | L | medium | only someone holding a climb from before v2.10.x: it ends, and its marks are banked |
| 6 | Delete the dead switches `towerOathInLevelUp`, `towerBotRerolls` and `towerGearChoiceLive` | S | low | nothing |
| 7 | Replace the growing string keys in `towerHeroOf` with a hash per floor | M | low | nothing |
| 8 | Stop the bot code under `lib/` from reading assets with `dart:io` | S | low | nothing |
| 9 | Make the reroll draw stream stop repeating after 14 rerolls | S | low | almost never |
| 10 | Save size: checked, nothing to do | none | none | nothing |

## The items

**1. Build the floors once per climb.** `towerFloorsFor`
(`tower_floors.dart:200`) builds all 30 floors on every call. `towerFloorOf`
(`tower_run.dart:894`) then reads only one of them. A climb makes 17 to 37 of
these calls, and they cost **37 to 40%** of the bot's time. Three call sites
also pass different arguments for the same run:

- `tower_run.dart:979` passes no `events` and no `rules`.
- `tower_events.dart:1003`, the shortcut preview, passes no `events`.
- `tower_events.dart:1134` and `tower_rules4.dart:460` pass all of them.

Today the differences do no harm, because the foe ids are drawn the same way
whatever the arguments. They will start to matter the first time a ruleset
changes which foes are drawn.

The fix has three parts:

- Add a `towerFloorsOfRun(run, data)`.
- Back it with a small cache keyed by `(seed, events, heat, rules)` and kept per
  `TowerData`, the way `_builtHeroes` is.
- Send all six call sites through it.

The bot would get about a third faster, CI would save time, and the floor
screen would stop building 30 floors for each `towerFloorOf` it calls during a
build (`tower_floor_screen.dart:463, 494, 661`).

**2. Count Free hand and the reroll counter per table.** On rules 4 and later,
the Free hand card says "the first reroll of each table is free on the lower
floors" (`app_strings.dart`, `tower_perk_free_hand_line_r4`). The code does not
do this:

- `towerFreeHandTableOf` (`tower_rules4.dart:448`) tests `run.rerolls[run.floor] == 0`,
  and `rerolls` is keyed by floor.
- On rules 2 and later, one floor deals a loot table and then one or more
  Level Up tables. Once the loot table has been rerolled for free, the Level Up
  table's first reroll costs 3 + 2 = **5 coins** instead of 0.
- The price step in `towerRerollPriceOf` (`tower_coins.dart:100`) is documented
  as "for each reroll already bought on this table", but it also climbs across
  the tables of one floor.
- `towerCanBanish` (`tower_coins.dart:174`) allows one banish per floor, while
  its comment says "one a table".
- The bot has the same blind spot. `_botReroll` (`tower_bot.dart:431`) skips
  the Level Up table whenever the floor's loot table was rerolled.

The fix is to key the counter by floor and table. One way is to keep the map's
shape and store `floor*8 + table.index`. That needs no migration: an old key
reads as the loot table. This change alters a rule, so it should ship behind
ruleset 7's gate or the next one, and the manager should decide which.

**3. Make the save loader tolerant.** `TowerSave.loadRun` (`tower_save.dart:30`)
catches any error and returns null. The provider then treats this as "no climb",
and the next `saveRun` writes over the old save. Any one of these failures
loses the climb in progress and its unbanked marks without a word to the
player:

- an unknown enum name, through `byName` on `status` (`tower_run.dart:149`),
  `table` (`:253`), `TowerReward.kind` (`tower_rewards.dart:29`) or
  `TowerEventResult.kind` (`tower_events.dart:195`);
- a key that fails `int.parse`;
- a missing `seed`, `race` or `profession`.

The likeliest cause is Cleanup or a later ruleset renaming or removing a reward
kind. The fix:

- Read each enum with a fallback, and drop a card whose kind is unknown.
- When parsing still fails, copy the raw string to `tower_run_unreadable` and
  bank `towerMarksOf(floor-1, 0)` before clearing the key.
- Add a `qa_` style test in Core's file that feeds the loader an unknown kind.

**4. Default to the live rules.** `towerStart` and `playTowerRun` default to
`rules: 1` and `events: 0` (`tower_bot.dart:169`, `tower_run.dart:840`).
**106 of the 154** calls in `test/` pass no `rules` argument, spread over
65 files, so they play rules 1 (stat picks, the spoils chest, boon floors), and
no new climb has played rules 1 since rules 2 shipped. These tests take time and
guard code that players never reach.

The fix is to make `rules` default to `towerRulesLive` and `events` to
`towerEventsLive`, or to make both required. Then rerun the affected files and
update the numbers that move. Some of those files are QA's and UX's
(`qa_tower_*`, `ux_tower_*`). Core changes the default; QA and UX settle their
own expected values, so this goes through the manager. Item 5 needs this one
first.

**5. Retire rules 1 to 5.** A climb lasts only until it ends, so rules 1 to 5
survive only in climbs left unfinished since before rules 6 shipped. The
branches that serve them are still large:

- 62 places in the code test the rules version (`rules >= 2`,
  `towerRoundTwoOf`, `towerSurvivalRules`, `towerRetuneRules`). They are
  spread over 12 files, 15 of them in `tower_tables.dart` alone.
- Rules 1 has its own code: the stat picks (`towerPendingPicks`,
  `towerStatPickOffer`, `towerTakeStatPick`, `_botStatPicks`), the spoils chest
  (`towerSpoilsFor`), boon floors, the tail of `towerAfterFight`
  (`tower_run.dart:976-1018`), the half of `towerHeroOf` that covers rules 1,
  the tail of `towerPick`, and the save migrations from v1.855 to v1.860 in
  `TowerRun.fromJson`.
- Each ruleset also keeps two copies of most numbers: the old value and the
  `towerRetune…` or `towerSurvival…` value.

The proposal:

- At load, end a climb whose rules are below `towerRulesLive - 1` as
  abandoned, bank its marks, and show one line explaining what happened.
- Delete rules 1 and 2 first (the largest share), then 3 to 5.
- Keep the `rules` parameter for 7 and later.

The cost is that `TOWER_RULES=1..5` comparisons in the sim are gone; to compare
against those rules, check out an old tag.

**6. Delete the dead switches.**

- `towerOathInLevelUp` is a `const false` (`tower_levelup_loot.dart:434`), and
  only rules 2 reads it.
- `towerBotRerolls` is a `const true` (`tower_bot.dart:469`).
- `towerGearChoiceLive` is a `const true`, with a test override behind it
  (`tower_gear_choice.dart:27,35`).

Each of these leaves a branch that never runs in the app. Remove them, and keep
the override only if a test still needs the pre-gear-choice path. This is
mechanical and changes no behaviour, so it could also go to Cleanup.

**7. Hash keys in `towerHeroOf`.** Each floor's cache key is the previous key
plus that floor's part (`tower_hero.dart:357-390`), so building the keys costs
O(n²) in the height climbed. A call that hits the cache still builds
1.8k to 5.9k characters, at 45 to 96 calls per climb. The fix is to keep an
`int` hash per floor, `Object.hash(prevHash, floor parts…)`, and compare the
stored parts only when two hashes match. It also needs a test that the replay
gives the same hero. The gain is part of the 8 to 12% that `towerHeroOf` takes.
This is low value; do it if item 1 is done and the bot is still slow.

**8. The bot under `lib/` reads files.** `tower_bot.dart` imports `dart:io`, and
`_assetClanTables` reads `assets/gamedata/*.json` from disk when
`towerBotChoice` is called without `clans` (`tower_bot.dart:740-748`). The app
never imports the bot, but anything that imported it later would break on the
web and on phones. The fix is to make `clans` required. Three test call sites
would change: `tower_rank_up_test.dart:275`, `tower_events_test.dart:1262` and
`qa_tower_events_report_test.dart:73`.

**9. The reroll stream repeats.** `_rerollDraw(floor, n) = floor*16 + min(n, 14)`
(`tower_coins.dart:85`). From the 15th reroll on a floor, every reroll uses the
same draw, so the table comes back the same, minus the cards being avoided. In
practice the price stops a player first: it rises 3, 5, 7… and reaches 31 coins
at the 15th reroll. A one-line note in the code, or a cap on rerolls per table
equal to the stream's width, closes the gap.

**10. Save size: nothing to do.** At floor 29 a save is about 3 KB, and the
`xp`, `loot` and `gearKept` maps keyed by floor make up most of it. Reading and
writing it takes under 0.25 ms. The `xp` map cannot be derived from the floor,
because an Elite from a shortcut pays more, so it stays.

---

## Roguelike checklist (Core's part)

This section uses the pick-rate test: 2 × 1,000 climbs on rules 6 and events 2,
one set without unlocks and one with every unlock. Unspent coins, daily climbs
and fixed seeds are out of scope.

| # | Item | Size | Risk | Player notices |
|---|---|---|---|---|
| R1 | Four rare rule-changing cards that combine | M each | medium (balance) | yes: new cards with new rules |
| R2 | Cut filler from the pools | S | low | fewer dead cards on the tables |
| R3 | A door choice every few floors (a new ruleset) | L | medium | yes: a fork in the climb |
| R4 | A death recap model | M | low | yes: "what killed you" and a hint |
| R5 | Climb length: measured, with two trims on the rules side | S–M | low | shorter climbs, fewer screens |
| R6 | A Heat record per calling | S | low | yes: a ladder for each calling, with no extra grind |

**R1. Rule-changing cards.** Every Level Up and loot card is flat today: a
skill, a rank-up, a stat point, a piece of gear, potions or coins. The proposal
adds four rare cards, at most one per climb and dealt only from floor 6, gated
on a new ruleset:

- **Overflow.** Potions drunk past the bag cap (`towerBagCapOf`) heal double
  and give 1 coin each. It combines with Deep pockets, the bundles, Purse's
  pedlar and the second-wind perk. It also turns the bundles players skip into
  a build.
- **Spare die.** At the start of each fight, the best die in the bag is rolled
  once and its face's skill fires. It combines with clan oath dice, start dice,
  the die choice and rank-ups on die skills, so a bag of dice becomes a reason
  to choose.
- **Grudge.** Each setback taken and each bargain taken gives +1 to the damage
  stat, outside the nudge caps. It combines with the setback checks, bargains,
  the Hex gamble and `towerSetbacksPerRun`, and makes the bad events part of a
  plan.
- **Hexborn.** A Hex gamble outcome also raises the next floor's loot table
  one chest tier, and the Hex floor pays one extra coin. It combines with the
  gamble card, Keen eye and Fourth card, and gives players a reason to take a
  gamble they would otherwise avoid.

For each card, the bot needs one rule to take it, the replay needs one save
field (the card goes in `levelUps` or `loot`, as today), and Narrative needs to
supply the wording.

**R2. Filler cut.** Evidence from the bot, over 2,000 climbs:

- **Bundles with an antidote are never wanted.** `p2a1` was picked 2 times out
  of 2,471 offers, `p3a1` 5 out of 1,329 and `p0a1` 6 out of 1,588. The same
  bundles without the antidote are picked 39 to 59% of the time. Fold the
  antidote into the a0 bundles, or drop the a1 entries.
- **Seven pieces of gear are offered often and almost never taken.**
  `hauberk_saltcrust` was picked 17 times out of 863 offers,
  `harborwatch_cutlass` 17 / 382, `helm_last_watch` 6 / 361,
  `dagger_t5` 6 / 350, `staff_t7` 8 / 267, `siphon_wand` 13 / 266 and
  `halo_lance` 8 / 174. They score no higher on `towerGearScore` than what is
  already worn at their tier. Either drop them from the Tower's loot or give
  each one a rule.
- **Skills and rank-ups the climb almost never deals.** 28 of the 134 skill ids
  and 34 of the 107 rank-up ids were offered fewer than 10 times in 2,000
  climbs. Examples: `ranger_horn_call`, `ranger_multi_shot`,
  `cleric_hallowed_sanctuary`, `cleric_tidal_wash`, `quick_heal`,
  `mending_touch`. They make the pool look large while adding nothing to a
  climb. List them in a `towerPoolTrim` set, or let them through the gates
  that hide them.
- **The Level Up gamble.** It is taken 13% of the time against 62% for the loot
  gamble, and is worth reviewing in ruleset 7's gamble layout. It is listed
  here only as evidence.
- **Caveat on spells.** The bot never took a spell (0 of about 8,000 offers),
  so the sim cannot say whether spells are filler. That finding belongs to QA's
  sweep and is not proposed again here.

**R3. Doors (redesigned, 1 December 2026).** Gated on ruleset 8. The user's
point: the climb already has choices (the floor events), so the doors are
built from them instead of stacked on top. A door is today's event chosen in
advance, plus two new kinds.

*Today, for reference* (`tower_events.dart`, `tower_tables.dart:919-1000`).
Every ordinary floor (not 5, 10, 15, 20, 25, 30) draws at random: a rival 10%,
a setback (the d20 skill test) 20%, a shortcut 15%, else from floor 2 a parley
15%, and on the landing a merchant 5% or a bargain 10%. A merchant always opens
after floors 10 and 20. The player meets them, but does not choose which.

*The four door kinds:*

- **Event** (today's events, chosen in advance). The door's face names the
  event behind it, one of: skill test, shortcut, parley or rival. Each plays
  exactly as today on the next floor, with its modal. A skill test taken
  through a door also pays on a pass (the next floor's loot one chest tier
  up), since the player chose the risk. A failed test falls as today.
- **Market** (today's stores). The merchant's stall or the bargain, drawn as
  today's landing store, opened on this landing.
- **Rest** (new). Heal 30% of max health (15% at Ash).
- **Elite** (new). The next floor is fought tougher (×1.35, like a shortcut's
  foe), for its loot one chest tier up, +2 coins and +1 XP.

*Answers for Maps and UX:*

- **Which floors fork.** Six forks, on the landing after floors 3, 7, 12, 17,
  22 and 27: the same every climb and at every Heat, never a warden or boss
  landing, and not the landings after 10 and 20, which keep their merchant.
- **How many doors.** Three, of three different kinds, drawn from the seed.
  There is always one Event door. The other two are drawn from Market, Rest
  and Elite, so every fork has a "safe" door and a "greedy" one.
- **A door never replaces a fight.** It sits between two floors: after winning
  floor N and its card, before floor N+1. On the rail it is a marker between
  two floor marks, not a floor. Two of today's events still move the climb as
  they do now, and the rail must show it: a parley passed skips floor N+1's
  fight (the floor counts as climbed), and a shortcut won skips k floors.
- **When doors are known.** The six fork markers show from floor 1. The three
  doors behind a marker are revealed on reaching that landing, with what each
  holds (which event; Elite's foes; merchant or bargain). After the choice the
  rail keeps an icon of the door taken.

*No double choice on a floor.* On ruleset 8 the random draw is switched off on
the fork floors and the floors after them (3/4, 7/8, 12/13, 17/18, 22/23,
27/28): no random event, no landing store. The only choice there is the door,
and on N+1 whatever its door holds. Other floors keep today's random draw, so a
climb keeps about as many events as now (about 8 on a winning climb), but about
6 of them are now chosen.

*Save.* `doors: List<String>`, the door taken at each fork in fork order (a
list, since JSON maps have string keys), with an unknown id read as rest.
`doorOffer: List<String>?`, the three doors while choosing. The doors are drawn
on their own index of the board stream, so no other draw moves.

*Bot.* Under 50% health it takes Rest if offered. Over 80% health, before a
non-gate floor, it takes Elite. With 15 coins or more it takes Market. Else it
takes the Event door if it is a shortcut or parley it would take today (today's
rules), else the first safe door.

*Check before shipping.* A sim pass with the doors on and off, behind
`towerDoorsLive`: the share of climbs reaching the top must stay within about
±1 point at Heat 0, and the count of events per climb is reported. UX needs a
door screen (`TowerDoorView`: the three door ids, what each holds, the
numbers). Maps needs the fork markers. Narrative needs the door names and
lines. Art needs four door icons (Event, Market, Rest, Elite).

**R4. Death recap.**

What a lost run keeps in its state today:

- `floor`, `heat`, `rules`, `seed` and `shortcut`. The fight is reproducible
  from these: `towerFloorOf` gives the foes, the affixes and the Elite.
- The whole build, which can be replayed with `towerHeroOf`: race, calling,
  clan and oath floor, dice and the die in play, gear worn, skills and tiers,
  spells, the Level Up cards and the bargains.

What it loses or never had:

- The run is deleted at `endRun` (`tower_save.dart:59`).
- `TowerProgress` keeps only `bestFloor`, `runs` and `wins`.
- No fight log exists. `SimFightOutcome` has no damage by source, and the app's
  fight result is not kept.

The proposal is a `TowerProgress.lastClimb` that holds:

- the ended `TowerRun` JSON, about 3 KB, from which the whole build can be
  replayed;
- a small `killer` record: the foe id, its affixes, the round, the hero's last
  three hits taken (`{source foe, skill or plain hit, damage}`), and the potions
  left. This one needs a field added to the fight's result, through
  `towerAfterFight(…, recap:)`.

The hint comes from a table the bot batch generates, committed as data: for
each floor band, the choice whose presence most lowers the death rate. The
candidates are an oath sworn by then, potions in the bag, a die chosen other
than the calling's, and the gear score.

Death spikes the sim already shows:

| Floor | 8 | 9 | 10 | 15 | 20 | 25 | 30 |
|---|---|---|---|---|---|---|---|
| Deaths without unlocks (of 1,000) | 171 | 159 | 152 | 25 | 21 | | |
| Deaths with every unlock (of 1,000) | 53 | 83 | 66 | 89 | 102 | 49 | 83 |

The recap would look the floor up in that table.

**R5. Climb length.**

| Measure | All climbs, no unlocks | All climbs, every unlock | Winning climbs |
|---|---|---|---|
| Fights (median) | 8 | 18 | 29 |
| Rounds per fight (mean) | 4.9 | 5.9 | about 6.2 |
| Rounds per climb (median) | 38 | 98 | 180 |
| Tables per climb (median) | 11 | 24 | 39 |

Winning climbs also go through about 8 floor events. The longest climb seen
took 267 rounds.

Assuming about 8 s a round, 10 s a table and 20 s an event, a winning climb
takes **about 33 to 40 minutes**. That is past 30 minutes, though QA's timing
of real play will decide. Two trims on the rules side, both of which leave the
balance unchanged:

- When the loot table holds no gear upgrade and the bag is full, take its card
  automatically (the bundle or the purse the bot takes anyway). This removes
  roughly one table in four on the upper floors.
- Fold the oath's own step (rules 3 and later) into the loot table as a fourth
  card on the floor where the oath is due. This removes one screen per climb.

Fights are about 60% of the time. A round cap or shorter boss fights would move
the balance, so they are left to ruleset 7's knobs.

**R6. A Heat record per calling.** `TowerProgress.heatWon` is a single number
for the whole account (`tower_progress.dart:67`). Once one calling has won at
Heat 3, the ladder shows nothing new for the other four. The proposal is a
`heatWonBy: Map<String, int>`, calling to the highest Heat won, defaulting to
the old `heatWon` for the calling of the last win. The Heat picker would show
each calling's step. Each calling then has its own ladder with no new currency
and no extra marks, so it adds goals without adding a grind. A Heat level stays
open account-wide as it is today, so nothing new gets locked.
