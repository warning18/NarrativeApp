# Tower rules 10: rare rule cards, the fuse card, the filler cut

Core, 1 December 2026. The user approved R1 and R2 of
`docs/proposals/tower-round-core.md`, plus a new fuse card. All three are built
on branch `claude/core-rare-cards` (code: `lib/data/tower/tower_rare_cards.dart`,
tests: `test/tower_rules10_test.dart`). Each part has its own switch, and all
three are **off**, so nothing changes for the player yet.

## How it is switched

- `towerRulesMax` is now 10. `towerRulesLive` **stays 9**.
- `towerRareCardsLive`, `towerFuseCardLive` and `towerFillerCutLive` are all
  false. When a climb begins on rules 10 or later, it saves the state of each
  switch (`TowerRun.rareCards`, `fuseCards`, `fillerCut`, as `pouches` does),
  so the climb keeps the deal it started with. A save made before these
  fields existed reads all three as false.
- With all three off, rules 10 plays exactly like rules 9. A test checks this
  on whole climbs.
- **Why the live rules stay at 9 for now:** with every switch off, bumping
  the live rules would only change the number saved in each climb. The flip
  is one PR that sets `towerRulesLive = 10` together with the switches the
  user turns on. Because rules 10 is gated, a climb saved on rules 9 can never
  deal these cards, even after the flip.

## The four rare rule cards (R1)

These cards can appear on Level Up tables from floor 6 onwards. Each such
table has a 12% chance of adding one rare card **after** its three cards, until
the climb has taken one (one per climb). It is drawn on a new stream
(`TowerStream.rare`), after rules 4's gamble and stat-pick draws, so no other
draw moves. A reroll keeps the card on the table. A Twin gamble never gives
it. It is not banishable. It is not dealt on pouch tables (the pouches are
off). Taking it uses up that level's card, and it gives no nudge.

| id | Rule as built |
|---|---|
| `overflow` | Potions drunk because the bag is full (a loot bundle past `towerBagCapOf`) heal twice as much and give 1 coin each. |
| `spare_die` | At the start of each fight, the best die in the bag (by `simDieValue`) is rolled once, without rerolls, and its face is played before the hero's own die in round 1. Only dealt when the bag holds a die. |
| `grudge` | +1 to the calling's damage stat for each setback and each bargain taken during the climb, counting those before and after the card. This bonus is outside the nudge caps. |
| `hexborn` | A gamble's Wound or Spill becomes a Hex. A hexed floor's loot is one chest tier higher, and the floor pays +1 coin. Only on rules 4 and later. |

*Change from R1's text:* R1 only made Hex pay. Hex comes up on about 1.2% of
Level Up tables, so as written the card would almost never do anything.
Turning the bad outcomes into a Hex gives "a reason to take a gamble". With
Hexborn, the bot takes every gamble card.

**Bot rules:**
- Overflow: taken when the bag holds its cap minus one or more.
- Spare die: always taken.
- Grudge: taken once a setback or bargain has been taken, or up to floor 15.
- Hexborn: taken up to floor 20.

**Not yet in the app's fight:** Spare die works only in the headless fight
(`simulateSimFight` with `spareFaces`). Before its switch is turned on, the
app's fight (Core's `fight_rounds.dart`) needs the same opening roll, and UX
needs to show it.

## The fuse card

- **When it is dealt:** the hero holds both input skills of a
  `skill_merges.json` recipe and has not learned its result. From floor 6, 30%
  of Level Up tables then deal one more card, at the end of the table, after
  any rare card.
- **What it does:** it applies the Skillwright's own rule
  (`PlayerSessionNotifier.mergeSkills`). Both input skills are removed, their
  ranks are lost, the result is learned at rank 1, and the die's skills are
  placed again. The inputs and the result are never dealt again.
- **At most once per recipe:** after the fuse, the result is learned and the
  inputs are gone. A fuse card that was refused can come back on a later table.
- **The bot** takes it when the fused die is worth more, measured with
  `simDieValue` at the skills' ranks.
- **Which heroes can fuse:**

  | Recipe | Who |
  |---|---|
  | Arcane convergence | Elf mage (holds both inputs from the start) |
  | Wrath of dawn | Cleric (after taking Smite) |
  | Unbreakable will | Human (after taking Second wind) |
  | Venomous ambush | Rogue (after taking Poison blade) |
  | Blazing shadow | Mage (after taking Fireball and Shadow step) |
  | Bastion of stone | Dwarf warrior |

## The filler cut (R2)

The loot table is dealt as it is today. Then its filler cards are taken off
it, so some tables show two cards instead of three. No draw moves. The filler
is:

- **Dead bundles:** `p0a1`, `p2a1` and `p3a1`. Each was taken about 0.3% of
  the time it was offered. `p1a1` and `p4a1` are taken 20% of the time, so
  they stay.
- **Seven pieces of gear:** the seven gear pieces listed in R2.

The skill trim (`towerPoolTrim`) has 43 skills, offered fewer than 10 times in
2,000 climbs. It is built but switched **off** (`towerPoolTrimLive`). The
measurement shows these skills are rare, not filler:
- They were offered 1,189 times in 16,000 climbs and taken 34% of the time.
  The average skill card is taken 24% of the time.
- With the trim on, the warrior's top falls by about 1.5 points, because it
  loses Execute and Writ banner.

Rank-ups are not cut, because a rank-up raises a skill already on the die.

**Rejected variant (`towerFillerRefill`, kept as a constant, false):** never
draw the filler, so live cards fill its places and every table keeps three
cards. It costs about +2 points of top with every unlock (10.4% against
8.4%), because the table then holds more gear worth taking. This is the main
finding: in this design, removing dead cards adds power unless the empty
places stay empty.

## Measurements

The bot played rules 10. Each case is Heat 0 and Heat 3 pooled, seeds 1 to
4,000 at each Heat, so 8,000 climbs per case. Tops are in %. The spread is the
difference between the best and worst calling's top.

**Every unlock:**

| Case | Top | Heat 0 / 3 | Median floor | Cleric | Mage | Ranger | Rogue | Warrior | Spread |
|---|---|---|---|---|---|---|---|---|---|
| All off | 8.39 | 11.95 / 4.83 | 17 | 9.64 | 8.16 | 8.48 | 7.61 | 8.15 | 2.02 |
| Rare cards | 8.61 | 12.62 / 4.60 | 17 | 10.37 | 8.48 | 8.67 | 8.09 | 7.59 | 2.79 |
| Fuse | 8.54 | 12.18 / 4.90 | 17 | 9.91 | 8.67 | 8.48 | 7.61 | 8.15 | 2.29 |
| Filler cut | 8.30 | 11.75 / 4.85 | 17 | 9.91 | 8.10 | 8.55 | 7.25 | 7.84 | 2.65 |
| Filler cut + skill trim | 8.18 | 11.68 / 4.67 | 17 | 9.71 | 8.35 | 8.48 | 8.15 | 6.28 | 3.42 |
| All three | 8.64 | 12.43 / 4.85 | 17 | 10.71 | 8.80 | 8.42 | 7.79 | 7.65 | 3.06 |

**No unlocks:**

| Case | Top | Median floor |
|---|---|---|
| All off | 0.17 | 9 |
| Rare cards | 0.15 | 9 |
| Fuse | 0.19 | 9 |
| Filler cut | 0.17 | 9 |
| All three | 0.19 | 9 |

**Death floors, every unlock** (share of climbs that died on floors 1-5,
6-10, 11-15, 16-20, 21-25 and 26-30): All off 1.5 / 23.3 / 19.7 / 25.3 /
10.2 / 11.6. All three 1.5 / 23.0 / 20.8 / 25.1 / 10.2 / 10.7. No band moved
by more than about 1 point.

With 8,000 climbs, one standard error on the top is about 0.3 points, and on a
single calling's top about 0.7 points.

### Each card (every unlock, rare-cards switch alone)

| Card | Climbs dealt it | Tables | Taken | Median floor taken |
|---|---|---|---|---|
| Overflow | 9.1% | 730 | 89% | 10 |
| Spare die | 8.7% | 694 | 100% | 10 |
| Grudge | 7.6% | 605 | 95% | 10 |
| Hexborn | 9.0% | 719 | 93% | 10 |

- 34% of climbs see a rare card, and the bot takes one in 32% of climbs.
- **No unlocks:** 10.8% of climbs see one. Overflow is taken 61% of the time.
- **Top, took against dealt and refused:**
  - Overflow 13.4% against 7.2%.
  - Grudge 18.2% against 18.8%.
  - Spare die 17.7%; it was never refused.
  - Hexborn 9.4% against 31.5%. The refusals are climbs already past floor 20,
    so this is a survivorship effect.
- **How to read these tops:** climbs that are dealt a card reached floor 6 or
  higher, so their top (14.7%) beats climbs never dealt one (5.5%). The
  card's own effect is the change in the overall top: **+0.22**.

### The fuse card (every unlock, fuse switch alone)

| Recipe | Climbs dealt it | Tables | Taken |
|---|---|---|---|
| Arcane convergence | 2.3% | 182 | 99% |
| Wrath of dawn | 1.4% | 108 | 96% |
| Unbreakable will | 0.8% | 62 | 97% |
| Venomous ambush | 0.5% | 45 | 83% |
| Blazing shadow | 0.06% | 5 | — |
| Bastion of stone | 0.05% | 4 | — |

- 5% of climbs see a fuse card.
- **No unlocks:** 1.4% of climbs see one.
- **Effect on the top:** +0.15.

### The filler cut (every unlock)

| | Off | Cut |
|---|---|---|
| Loot cards per table | 3.00 | 2.63 |
| Share of loot offers taken | 33.3% | 38.0% |
| Dead loot offers (cards taken under 5% of the time) | 14.5% | 4.0% (0% by the cut's own pick rates) |
| Distinct loot ids | 106 | 96 |

- **Effect on the top:** -0.09 with every unlock, 0.00 with none. It is
  neutral.
- **Still dead on the Level Up tables:** the four spells (each offered about
  4,200 times and never taken) and three dice. These are the bot's spell
  caveat from R2, not filler.

### Targets

| Target | Result |
|---|---|
| Rare cards plus fuse: top +1.5 at most | +0.25 (all three together) |
| Filler cut: about neutral | -0.09 |

## What UX and Narrative need before a switch is turned on

**UX:**
- A face for a rare card and for the fuse card (`TowerRewardKind.rare` and
  `fuse`). Today they use the plain styled card with Core's draft words.
- A loot table of two cards, from the filler cut.
- Spare die's opening roll in the app's fight. This one also needs Core.

**Narrative:** the keys below are already in `app_strings.dart`, with Core's
English and French drafts. Narrative writes the final text.
- `tower_kind_rare`
- `tower_rare_{overflow,spare_die,grudge,hexborn}_{name,text}`
- `tower_kind_fuse`
- `tower_fuse_text`, which takes `{a}` and `{b}` (the two skills' names). The
  fuse card's name is the result skill's name.

**Proof that nothing changes now:** batches with all switches off are
byte-identical to `origin/main` for rules 8 and 9, at Heat 0 and 3
(`qa_tower_sim_test.dart` batch, `TOWER_SEEDS=1000`, compared with `cmp`).
