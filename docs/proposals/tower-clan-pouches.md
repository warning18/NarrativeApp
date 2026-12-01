# Tower: clan pouches on the Level Up (ruleset 7), and balance knobs

Core. Design and simulator numbers only: nothing here is built. The
prototype was local (ruleset 7 on top of `claude/core-rules6`), and only this
doc is committed.

It covers:

- the user's change to the card-types proposal (`docs/proposals/tower-card-types.md`,
  variant B): the Level Up table becomes **clan pouches**;
- the manager's five extra items from QA's ruleset-6 re-sweep, measured as
  **balance knobs for ruleset 7** that do not depend on the pouch screen.

How it was measured: `playTowerRun`, events on (`towerEventsLive`), coins on,
seeds 1 to 2,000 for every row, unless a row says otherwise. "all" means every
unlock and "none" means no unlocks. Heat 0 unless a row says otherwise.
"top" is the share of climbs that win floor 30. One row of 2,000 climbs has a
noise of about ±0.7 pt at a top of 12%, so gaps under about 1.5 pts are noise.

The ruleset-6 baseline reproduces the plan's numbers exactly: top 12.05 (all),
6.05 (all, Heat 3), 0.4 (none).

## Recommendation

**Ship the pouch as ruleset 7 with the weights below, the stat-card rule below
and the knobs K1–K4. Measured together ("K + pouch"), they keep the top within
±1 pt of ruleset 6 and narrow the callings.** Two parts are not solved and are
listed under Risks: the clan spread inside some callings (a branch problem,
not a weights one), and the "best skill first" variant, which needs its own
calling pass.

### The pouch weights

Each pouch deals 3 cards. Each card is drawn as a skill, a stat or gear by the
clan's weights. Fourth card adds a 4th card to each pouch.

| Clan | Skill % | Stat % | Gear % | Its two stats | Gear slot bias (×3) | Spells in its skill share |
|---|---|---|---|---|---|---|
| Dominion (fire, front line) | 50 | 20 | 30 | STR, INT | Weapon | yes |
| Vigil (the watch) | **25** | 30 | **45** | CON, PER | Top, Head, Bottom | no |
| Compact (the forge) | 25 | 15 | 60 | STR, CON | every slot | no |
| Mire (poison, wilds) | **40** | 25 | **35** | DEX, WIS | Foot | no |
| Crows (shadow, storm, long shot) | 45 | 15 | 40 | DEX, LCK | Weapon | yes |
| Penitents (devotion, wards) | **35** | 35 | **30** | WIS, CON | Top, Head | yes |

Bold numbers were changed from my first draft (Vigil 30/30/40, Mire 60/25/15,
Penitents 45/35/20). The change moved no cell by more than the noise; see
measurement 1.

The other rules, as prototyped:

- **Which pouches.** With 3 clans or fewer in the pool, all of them. With more,
  3 drawn, each weighted 2 + standing (0 to 8), so a courted clan comes back
  about 4 times as often as a stranger.
- **Skill cards.** The first skill card is the clan's gift (`towerClanSkillsFor`,
  depth by standing as today). The next is a skill from the Tower's pool at the
  floor's rarity, in the clan's name. A clan that sponsors nothing for the hero
  deals pool skills in its name. In a magic clan (Dominion, Crows, Penitents),
  a skill card is a spell of the hero's calling one time in 3.
- **At least one skill card** while the clan has a gift for the hero.
- **Gear cards.** At the floor's chest tier (the loot table's roll), weighted
  to the calling's scaling stat as today, and ×3 on the clan's slots. Worn
  when better, as loot gear.
- **The clan's die.** At standing 5 or more, 25% of the time, it takes one
  card of the pouch, unless the hero owns it.
- **Taking a card** is the clan's gift: standing and ripple as today.
- **The oath** stays its own step. **Reroll** redraws the opened pouch. The
  Level Up loses rules 4's gamble and Training cards: the stat card replaces
  Training. The loot table is unchanged.

### The stat card: cap 4 a climb, outside the climb's nudge cap

- At most **4** clan stat cards a climb.
- Each counts toward the **per-stat** nudge cap (3 a stat on rules 3+), but
  **not** toward the climb cap (6). Skill nudges fill the climb cap of 6 by
  mid-climb, so a card held to it is dead from then on. Rules 4's Training
  card was outside both caps.
- When a stat is capped, its card is redealt as a skill or gear card.

### The knobs (ruleset 7, independent of the pouch)

| # | Knob | Value |
|---|---|---|
| K1 | Survival scale on floors 6–10 (`towerSurvivalScale` override) | 2.1, 2.1, 2.1, 2.1, 1.8 → **2.0, 2.0, 1.95, 1.9, 1.7** |
| K2 | Floor-10 boss, per calling (on top of the peak scale) | rogue **×.90**, ranger **×.84** (×.92 with "best skill first") |
| K3 | Elf on floors 1–4: foes' damage ×**.85** (`damageFor`, by race) | elf only |
| K4 | Bot: a spell before a skill while the hero knows fewer than 2 spells | bot only |
| K5 | Bot: refuse a bargain when the cut would leave it under 50% health | bot only, not measured |

### Final numbers, all together ("K + pouch")

| | ruleset 6 | **K + pouch** | K only (no pouch) |
|---|---|---|---|
| top, none | 0.4 | **0.5** | 0.45 |
| top, all | 12.05 | **12.15** | 13.55 |
| top, all, Heat 3 | 6.05 | **6.9** | 6.8 |
| none: climbs ending before floor 10 | 62.9% | **55.9%** | 56.2% |
| none: ending on floor 8 / 9 / 10 | 16.1 / 15.8 / 16.1 | **13.7 / 14.5 / 14.2** | 14.3 / 13.1 / 13.5 |
| sworn (all) / median oath floor | 64% / 15 | **82% / 11** | 71% / 15 |

| Calling, all, Heat 0 (Heat 3) | ruleset 6 | **K + pouch** |
|---|---|---|
| cleric | 14.6 | **12.85 (5.85)** |
| mage | 10.6 | **9.7 (6.1)** |
| ranger | 9.8 | **13.35 (8.65)** |
| rogue | 11.95 | **12.1 (6.2)** |
| warrior | 12.25 | **11.05 (5.1)** |
| spread | 4.8 pts | **3.65 pts (3.55 pts)** |

If the knobs ship **without** the pouch, the every-unlock top rises by about
+1.5 (13.55). Then use K1 on floors 8–10 only (1.9, 1.85, 1.6: +1.0 alone,
measured), or hold K2 for the ranger, and re-measure.

## Measurement 1: clan balance per calling

The bot is forced to open one clan's pouch whenever it is offered, with every
unlock, at Heat 0 and the first-draft weights. The pouch bot: a damage-stat
card first (as rules 4's bot takes Training), then a skill or rank-up (ties go
to the clan with the higher standing), the clan's die, a gear upgrade, a spell.

Top % forced per clan, the free pick, and the free pick's share by clan:

| calling | r6 | free | Dom | Vig | Com | Mire | Crows | Pen | free share Dom/Vig/Com/Mire/Crows/Pen |
|---|---|---|---|---|---|---|---|---|---|
| cleric | 14.6 | 12.6 | 13.55 | 11.95 | 11.45 | 12.25 | 15.15 | **17.0** | 26/20/12/16/13/13 |
| mage | 10.6 | 8.0 | 8.0 | 9.45 | 8.9 | 9.7 | 7.75 | 9.3 | 27/13/11/16/21/13 |
| ranger | 9.8 | 8.9 | 10.65 | 9.35 | 12.75 | **6.15** | 7.8 | 10.75 | 10/13/20/26/21/10 |
| rogue | 11.95 | 10.1 | 11.1 | 10.9 | 9.75 | 9.75 | 11.9 | **7.9** | 10/14/11/28/23/14 |
| warrior | 12.25 | 10.9 | 13.2 | 9.8 | 9.0 | 11.75 | 11.85 | 13.05 | 26/16/25/14/10/9 |

- **The target is not met** in four callings: cleric (Penitents +1.85 over the
  next clan, 5.5 pts over the last), ranger (Mire 6.6 pts under Compact),
  rogue (Penitents 4 pts under) and warrior (Dominion and Penitents 4 pts over
  Compact). The mage is within 2 pts.
- **A clan that sponsors nothing still works.** The warrior forced into Crows
  or Penitents, and the mage into Vigil or Mire, each sit mid-pack. They live
  on pool skills, gear (forced Compact: about 1 gear card a climb), stat cards
  and spells.
- **The cause is the branches, not the weights.** With the clan's gifts
  replaced by pool skills of the floor's rarity:
  - ranger + Mire goes from 6.15 to **11.4**;
  - rogue + Penitents from 7.9 to **12.2**;
  - warrior + Vigil from 9.8 to **14.7**;
  - warrior + Dominion from 13.2 to 16.7;
  - cleric + Penitents stays near 15.75.

  The weak cells are the gift branches: ranger_wilds, rogue_trickster,
  warrior_warlord and warrior_bulwark. Their skills are weaker than what the
  Tower's pool deals at that floor. A gift one step deeper on its branch
  (depth +1) changed nothing (ranger + Mire 6.2).
- **The weights barely matter to the bot.** It takes a skill whenever a pouch
  holds one, and the rule of at least one skill card makes that almost always.
  The retuned weights (Vigil, Mire, Penitents) moved every cell by less than
  1 pt. Without the rule of at least one skill card, the cells moved by noise
  too.
- **"Best skill first"** sorts a pouch's skill cards by `simSkillScore`, so
  that its first skill card is the better of the gift and the pool skill. With
  K1–K4 it closes most cells:

  | cell | gift first | best skill first |
  |---|---|---|
  | ranger + Mire | 9.0 | 14.85 |
  | rogue + Penitents | 9.2 | 13.7 |
  | warrior + Vigil | 9.6 | 16.9 |
  | warrior + Compact | 9.7 | 16.4 |
  | warrior + Dominion | 11.3 | 15.1 |
  | cleric + Penitents | 18.2 | 18.5 |
  | ranger + Compact | 20.3 | 19.35 |

  The cost: the every-unlock top goes from 12.15 to 15.45. With every foe
  from floor 11 ×1.03 and the ranger's boss at ×.92 it comes back to 11.55
  (Heat 3: 7.05, none: 0.6). The callings then spread over 5.55 pts (ranger
  14.6, mage 9.05). That needs a calling pass, so this variant is the
  follow-up and not the recommendation.

A bot that picks its skill by `simSkillScore` (a careful player) wins far more
in every cell: warrior 24.1 free, 17–19 forced. Its clan spread is 2 to
5 pts. The bot's skill choice matters more than any pouch weight.

## Measurement 2: the stat card cap

Every unlock, Heat 0, and a bot that takes the damage-stat card first.

| stat-card rule | stat cards taken a climb | top |
|---|---|---|
| no stat cards (cap 0) | 0 | 9.85 |
| cap 2, in the climb cap | 0.65 | 10.65 |
| cap 4, in the climb cap | 0.67 | 11.2 |
| cap 6, in the climb cap | 0.67 | 11.2 |
| cap 2, outside the climb cap | 0.71 | 10.95 |
| **cap 4, outside the climb cap** | **0.75** | **11.7** |
| cap 6, outside the climb cap | 0.75 | 11.7 |
| skill-first bot, cap 4, outside | 0 | 11.15 |

- The bot takes 0.5 to 1.0 stat cards a climb: 0.9 for the warrior, 0.5 for
  the mage and the cleric, whose clans deal few INT cards.
- The cap of 4 never binds. Cap 2 starts to bind. Ruleset 6's Training card
  gave 0.58 points a climb, outside the caps.
- Counting the cards in the climb cap costs 0.5 pt of top, because skill
  nudges fill that cap first.
- A bot that takes skills first (the user's order read literally) never takes
  a stat card. Its top is 0.5 to 0.9 lower.

## Measurement 3: the oath

| | sworn (all) | median oath floor | sworn (none) | median (none) |
|---|---|---|---|---|
| ruleset 6 | 64.2% | 15 | 13.0% | 15 |
| pouch, first draft | 77.9% | 11 | 38.7% | 9 |
| **K + pouch** | **82.4%** | **11** | 37.7% | 9 |
| pouch, Heat 3 | 69.8% → 74.2% (K) | 11 | | |

- The oath comes about 4 floors earlier and 15 to 25 pts more often.
- The reason: the bot opens the highest-standing pouch, standing weights the
  pouch draw, and every card taken is a gift. Standing now gathers on one clan
  instead of scattering as ruleset 6's random clan card did.
- With no unlocks (3 clans), Dominion takes 75 to 80% of the picks: its spells
  and STR/INT stat cards.
- An earlier oath is the point of courting, and it did not lift the top. If
  the user wants floor 13 to 15 back, the standing weight 2 + standing can
  drop to 4 + standing (not measured).

## Measurement 4: top and callings against ruleset 6

| | ruleset 6 | pouch, first draft, skill-first bot | pouch, stat-first bot | **K + pouch (final)** |
|---|---|---|---|---|
| top, none | 0.4 | 0.3 | 0.35 | **0.5** |
| top, all | 12.05 | 10.75 | 11.2 | **12.15** |
| top, all, Heat 3 | 6.05 | 5.9 | 5.35 | **6.9** |
| calling spread, all, Heat 0 | 4.8 | 4.7 (cleric 12.8, mage 8.1) | 4.6 | **3.65** |

Without the knobs, the pouch alone costs about 1 pt of top: rules 4's Training
and gamble cards leave the Level Up. The stat card outside the climb cap and
K1 make that point back.

## The manager's five items (balance knobs)

Every row is ruleset 7 with the pouch off (ruleset 6's tables), unless marked.

**1. The wall on floors 8–10 (none).** K1 lowers the curve on floors 6–10.

| curve on floors 6–10 | none: end on 8 / 9 / 10 | none: before floor 10 | top, all | top, none |
|---|---|---|---|---|
| ruleset 6: 2.1, 2.1, 2.1, 2.1, 1.8 | 16.1 / 15.8 / 16.1 | 62.9% | 12.05 | 0.4 |
| **K1: 2.0, 2.0, 1.95, 1.9, 1.7** | **14.2 / 13.2 / 14.2** | **57.0%** | **13.05** | 0.5 |
| 2.0, 1.95, 1.85, 1.8, 1.65 | 12.3 / 12.9 / 14.0 | 54.9% | 13.45 | 0.6 |
| floors 8–10 only: 1.9, 1.85, 1.6 | 13.3 / 11.8 / 13.4 | 56.2% | 13.05 | 0.65 |

K1 keeps the every-unlock top at +1.0 alone, and +0.1 with the pouch. The
deeper curve cuts deaths before floor 10 further, but goes past +1 with every
unlock.

**2. The floor-10 boss for the rogue and the ranger (#1241).** K2 adds a factor
on the floor-10 boss only, on top of ruleset 6's peak scale.

| | ends on floor 10, Heat 0 / Heat 3 | top, Heat 0 / Heat 3 |
|---|---|---|
| rogue ×1.0 | 6.7 / 17.4 | 11.95 / 5.5 |
| **rogue ×.90** | **4.5 / 12.9** | **12.35 / 5.55** |
| rogue ×.84 | 2.9 / 9.8 | 12.05 / 5.95 |
| ranger ×1.0 | 11.9 / 22.6 | 9.8 / 5.4 |
| ranger ×.90 | 7.4 / 17.0 | 10.1 / 5.8 |
| **ranger ×.84** | **2.8 / 13.9** | **11.2 / 5.9** |

With K + pouch, the floor-10 boss ends 3.5% (10.8% at Heat 3) of rogue climbs
and 1.8% (7.8%) of ranger climbs. The callings table above has the spread:
4.8 → 3.65 pts.

QA's 3.6% rogue top is an average over Heat and unlocks. At Heat 0 with every
unlock, the rogue already wins 11.95% on ruleset 6.

**3. The elf with no unlocks.** Elf forced, none, ending before floor 5:

| | elf before floor 5 |
|---|---|
| ruleset 6 | 14.3% (19.6% in the mixed batch) |
| **K3: foes' damage ×.85 on floors 1–4** | **8.6%** |
| foes' damage ×.75 | 5.5% |

The other peoples, mixed batch: voidkin 5.2, dwarf 8.0, human 9.0, orc 11.8.
At ×.85 the elf sits in that band. With K + pouch in the mixed batch the elf
falls from 19.6% to 13.7% (about 400 climbs, noisy). The top is unchanged
(0.4 to 0.45).

**4. Spells.** The bot ignores spells today. On the pouch, its free pick took
0 spells in 10,000 climbs, and on ruleset 6, 1 in 2,000. It only took a spell
when a forced pouch held nothing better.

- **Rule K4:** a spell before a skill while the hero knows fewer than 2.
- With it, warrior, rogue and ranger climbs take about 1.8 spells each. Over
  all callings it is 1.1 a climb, and the top goes +0.5 (10.75 → 11.25).
- The mage and the cleric start with 2 spells or more, so they take none. To
  test their spells, use "fewer than 3" for them.
- The rule pulls picks to the magic clans: Dominion and Crows each get 25 to
  28% of the picks, Vigil and Compact 9 to 10%. Vigil's and Compact's gear and
  stat cards are worth less to a bot that values neither much.

**5. Coins and bargains (not measured).**

- The bot takes 100% of bargains, so the refuse path is never played.
- Rule K5: the bot refuses a bargain when its health cut would leave it under
  50% of max health. That makes the refuse path run in the sweep, and it costs
  nothing to the balance tables above, which keep today's bot for bargains.
- 55% of coins left unspent is a bot habit too. It buys one reroll a table at
  most and never banishes. A coins pass belongs with the loot pouches (Purse,
  Gamble).

## Risks

- **Clan spread inside a calling (not met).** Up to about 6 pts for the ranger
  and 5 for the cleric. It comes from four weak gift branches (wilds,
  trickster, warlord, bulwark) and the cleric's Devotion. Fix it in the skill
  data, or with "best skill first" and a calling pass. The pouch weights cannot
  fix it.
- **The bot is the measure.** A careful player (skill by score) wins about
  twice as often, so the top bands are for the bot, as before. The pouch
  makes the player's skill choice matter more than ruleset 6 did.
- **Gear on the Level Up barely shows in the sim.** The bot takes a gear card
  only when a pouch has no skill. Players may value Vigil and Compact more than
  the bot does.
- **The oath comes earlier** (median floor 11, 82% sworn). It is a feel change
  the user should see.
- **Noise.** Each cell is 2,000 climbs (±0.7 pt). The clan grid is 30 cells, so
  one or two "gaps" of 1.5 pts are expected by chance alone.
- **Not measured:** Heat 1–2 and 4–5, perks one by one, Fourth card and Keen
  eye in the pouch, and a player who takes gear over a rank-up.

## What ruleset 7's code needs

**Data.** A new table, `towerClanPouchSpecs`, keyed by clan, with:

- `skill`, `stat` and `gear` weights;
- `stats`: two stat ids;
- `slots`: the set of `equipSlot` values the gear leans to;
- `magic`: whether the skill share includes spells.

It could live in `factions.json` as a `towerPouch` block, owned by Core, with
Narrative's wording for the hint. Constants: `towerPouchSlotBias` 3,
`towerPouchSpellShare` 1/3, `towerPouchDieChance` .25,
`towerPouchDieStanding` 5, `towerStatCardCap` 4,
`towerPouchStandingWeight` 2.

**API sketch** (in `tower_pouch.dart`, behind `rules >= 7`):

- `List<TowerPouch> towerPouchesOf(TowerRun run, TowerData data)`: the
  pouches of the Level Up table, each with its clan, standing and a hint
  (e.g. "skills · STR", "gear · weapon", "its die!"). The draw is stable on
  reload (`TowerStream.boon`, `towerLevelUpDraw`).
- `TowerRun towerOpenPouch(TowerRun run, TowerData data, int i)`: deals pouch
  i's cards to `run.offer` (`run.table` stays levelUp) and saves
  `run.pouch = clanId`.
- `towerPick`: a clan stat card is `TowerReward(statPick, id: stat, clan: clan)`.
  It is kept as dealt, not redirected to the stat-choice path. It counts in
  `pickedPoints` against the per-stat cap only (`towerNudgeOn`), and
  `towerApplyReward` gives it nothing itself. Gear and die cards carry the clan
  for the standing.
- `towerReroll`: on a pouch, redraws that pouch's cards. Before a pouch is
  opened, it redraws the pouches.
- Save and resume: `pouch` in `TowerRun` JSON (null at the pouch step). Older
  rules ignore it.
- The Level Up on ruleset 7 skips `towerDealRoundTwo`: no gamble and no
  Training card there. The loot table keeps them.

**Gamble switch** (the open question of the card-types proposal), as one
`const bool towerGambleFaceDownPouch`:

- true: the Gamble pouch on the loot holds 3 face-down cards, and Perception
  reads each;
- false: one face-down card among two face-up ones.

I lean to false. The Level Up no longer has a gamble, and one face-down card
keeps rules 4's numbers (the bot's gamble rule is unchanged). True triples the
Perception read and needs its own sim pass.

**Knobs K1–K3** live in `tower_tables.dart` as `towerR7SurvivalScale`
(floor → factor), `towerR7BossScale` (calling → factor on floor 10) and
`towerR7EarlyRaceDamage` (race → factor on floors 1–4, read in
`TowerFloor.damageFor`), each behind `rules >= 7`. Bot rules K4 and K5 go in
`tower_bot.dart`.
