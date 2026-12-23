# The Tower, simpler at the start, growing by floor (Core)

The user's direction, relayed by the manager on 22 December 2026:
- Don't explain more and don't reword; keep Vica's original style.
- Simplify the mechanics themselves, and let their complexity grow along the floors.
- **A proposal and measurements only. Nothing goes live before the user picks.**

This builds on `docs/proposals/tower-mechanics-core.md`, the playthrough of every
mechanic on main at v2.10.411, rules 23. All figures there come from the bot over
1,000 seeds × 5 callings × Heat 0 and 3.

Sections 1-3 (the load today, the class ladders, the shared ladder) come first.
Sections 4-6 (the two versions, the measurements, the steps) follow once measured.

---

## 1. The load today

### How it was counted

- **The fight's ideas** come from the code: what is on from which floor.
- **The climb's ideas** come from where 10,000 logged climbs first met each thing.
  These are the A batch's climbs with every unlock (`floor` = median first meeting,
  `p10` = the earliest tenth). A new player (no unlocks) meets them at the same floors
  or earlier.

| What | From floor | Source |
|---|---|---|
| Dice, faces, three rolls a turn, locking a die | 1 | fight_numbers.dart:8, die_locks.dart |
| Defend / block → the armour meter (carries through the fight) | 1 | armour_meter.dart:10-16 |
| Dodge, crit, block chance (passive, from stats) | 1 | stat_rules.dart:54-95 |
| The foe's own die and its shown move | 1 | foe_real_dice.dart; read +5 on floors 1-10, tower_gentle_start.dart:39 |
| Wind-ups (charge ×2, broken at 25 % / stun / weakness) | 1 | enemy_intent.dart:72-76, 130-141 |
| Statuses (Burn, Chill → freeze, Shock → stun) | 1 | element_stacks.dart, status_effect.dart |
| The calling's bar + its first starter | 1 | profession cores; starters_by_floor.dart:17-31 |
| Basic skills, and a skill sitting on a die face | 1 | tower_basic_skills.dart, tower_skill_face.dart |
| Weather (a sky that changes elements), field anomalies | 1 | tower_weather.dart:150-165; field_anomaly.dart:649 |
| A loot table: gear card, gear compare, the gear / supplies / purse pouches | 1 (p10 1) | logs |
| Coins: reroll a table (3, +2), banish a card (4) | 1 | tower_coins.dart:69-74; discovery leaves them open |
| A gamble card (face down, Perception hints) | median 10, **p10 1** | logs |
| A Level Up table: three clan pouches, skill / stat cards | 3 (p10 2) | logs |
| Spells as cards, rank-ups | 5-7 (p10 3) | logs |
| Bargains (six characters) | 3 (p10 3) | logs |
| Events: ability check, shortcut, parley | 6-11 (p10 2) | logs; peaceful from 2, tower_tables.dart:1304 |
| Ambushes, elites | 2 | tower_calm_first.dart:34; elite packs |
| Doors at a fork (Event, Market, Rest; Elite from the second fork) | after 3 | tower_doors.dart:61, 257 |
| Stores (salve, potions, boon), the Stranger, rare merchants | 3-7 | logs |
| Rivals (grudges) | 4 (median 11) | tower_grudges.dart:26 |
| Warden | 5 | tower_tables.dart:1041 |
| Second starter | 5 | starters_by_floor.dart:16 |
| Rare rule cards, the fuse card | 6 | tower_rare_cards.dart:131 |
| Boss, shop, third starter | 10 | starters_by_floor.dart:17 |
| Oaths (a new player: after floor 10 is won once) | 15 (p10 15) | tower_discovery.dart:36; pity oath |
| Upper bargains (Broker, Cup-Factor), upper foes | 11 | tower_fresh.dart:82; tower_floors.dart:233 |
| The smith's hones | 21 | tower_coin_sink.dart:46 |

The class kits, by floor (from the code):
- **Carver, Bastion** (carver_bastion.dart:47-56): Tower Face and Shoulder In 2,
  Bastion Slam 3, Brace 5, Overbuilt 8, Bedrock 12, Ram 16, Unbroken 22.
- **Drawer, Rime** (drawer_rime.dart:227-238):
  - spells: Cold Snap 2, Still Air 3, Ice Lance 7, Glacier 8;
  - passives: Brittle 5, Rime Bite 12, Glass Shards 16, Absolute Zero 22.
- **Inker, Kindler, Tracker**: their three starters only (floors 1, 5, 10).

### New ideas per floor band

Each cell counts the new ideas a player meets in that band. The shared figure is the
same for every calling; the class figure is its own.

| Band | Shared new ideas | Carver | Drawer | Inker | Kindler | Tracker | Total (Carver / Drawer / others) |
|---|---|---|---|---|---|---|---|
| Floor 1 | **13**: dice, rerolls, locks, block meter, passive stats, foe die, wind-ups, statuses, skill on a face, weather/anomaly, loot and gear pouch, coins on a table, gamble | 2 (Fury, Set Your Feet) | 2 (pour, Brimming Hand) | 2 (Edge, Quick Hands) | 2 (Watchfire, Ember Ward) | 3 (Aim, **scatter**, Steady Breath) | **15 / 15 / 15-16** |
| Floors 2-3 | **9**: Level Up table, clan pouches, stat card, spell card, rank-up, bargains, events, ambush/elite, doors | 3 (Tower Face, Shoulder In, Slam) | 3 (Cold Snap, Still Air, **the exact-pour rule**) | 0 | 0 | 0 | **12 / 12 / 9** |
| Floors 4-5 | 3: rival, warden, stores | 2 (Brace, True Edge) | 2 (Brittle, Two Hands) | 1 | 1 | 1 | 5 / 5 / 4 |
| Floors 6-10 | 4: rare card, fuse, boss, shop | 2 (Overbuilt, Blood Price) | 3 (Ice Lance, Glacier, Open Vein) | 1 | 1 | 1 | 6 / 7 / 5 |
| Floors 11-20 | 3: upper bargains, upper foes, the oath (new player) | 2 (Bedrock, Ram) | 2 (Rime Bite, Glass Shards) | 0 | 0 | 0 | 5 / 5 / 3 |
| Floors 21-30 | 1: the smith | 1 (Unbroken) | 1 (Absolute Zero) | 0 | 0 | 0 | 2 / 2 / 1 |

**The spikes.**
- **Floor 1 asks for 15 ideas at once**, and floors 2-3 another 9-12. **About two thirds of
  everything the Tower has arrives by floor 3** (24 of 37 ideas; for the Carver and
  Drawer, 27 of 45); floors 11-30 add almost nothing new.
- **The Carver and the Drawer pile their kits onto floors 2-3**, on top of the busiest
  shared floors.
- **Three of the floor-1 ideas are traps or hidden:**
  - the Tracker's scatter, a penalty from the first fight;
  - the Inker's bar, which invites the losing reroll;
  - the Carver's best play (fishing), which nothing shows.
- **Four of the floor-1 ideas measured as no real choice:**
  - the armour meter (off: −0.9 to +2.8);
  - which face a skill sits on (−1.4 to +0.7);
  - weather (−0.1 to +1.0);
  - the foe's own die (−1.7 to +1.3: readability, not difficulty).

---

## 2. A ladder per calling

**The principle.**
- On floor 1, one sentence that is already fun, where the instinctive play is the
  right play.
- Then one new idea at a time, each arriving as an upgrade the player feels.
- Where today's rule works against instinct, the rule changes, not the explanation.

The floors 1 / 5 / 10 are today's starter floors (starters_by_floor.dart). The ladder
keeps them and moves the kits off floors 2-3.

### Carver (warrior)

**Floor 1:** *"Every hit you land builds Fury; at five, your next hit lands heavy."*

**What works against instinct today.**
- The best play (rerolling a struck face that has already carved) is hidden. Worth
  +6.7 points, it is the largest skill gap in the Tower.
- Instinct says "reroll the bad faces", and today that is worth nothing to Fury.

**Rule change, the core.** *Each die you reroll carves 1 Fury*, whatever its face
(replacing "a striking face that lands carves 1").
- The instinctive reroll (a bad face) now builds Fury, and the hidden trick has no
  advantage over plain play.
- Overflow is still lost at 5.
- To measure: if the bot as built lands near the fishing bot's 17 %, the heavy blow's
  multiplier comes down to keep the Carver in line.

**The ladder.**

| Floor | Arrives | What the player feels |
|---|---|---|
| 1 | Fury + the heavy blow | "hit, and reroll the misses: both fill the bar" |
| 3 | Set Your Feet (Defend fills the meter as it lands) | the wall arrives as a choice |
| 5 | True Edge (no overflow → pierce) | "land it exactly at five" |
| 8 | Bastion Slam + Shoulder In | block becomes damage |
| 10 | Blood Price | pay health for the last notch |
| 12, 16, 22 | Brace, Ram, Bedrock / Unbroken | Bastion's depth |

Set Your Feet moves from 1 to 3: the meter is no longer a floor-1 idea (see 3).

### Drawer (mage)

**Floor 1:** *"Mana faces pour into your well; cast a spell whenever it's full enough."*

**What works against instinct today.**
- Nothing at the core: casting when you can pay is right.
- The load comes from Rime's exact-pour rule arriving on floors 2-3.
- The Drawer also wins 22 % against a 15 % target.

**Rule change: none to the core.** Rime moves later, and that may also bring the
Drawer toward 15-17 % (to measure: Rime's early spells are part of its early strength).

**The ladder.**

| Floor | Arrives | What the player feels |
|---|---|---|
| 1 | pour and cast, Brimming Hand | "roll, pour, cast" |
| 5 | Two Hands (a new element costs 1 less) | "mix your spells" |
| 7 | Cold Snap + Rime's rule (an exact pour onto an Ice spell's cost chills) | aiming the pour |
| 8 | Still Air, Brittle | freezing pays |
| 10 | Open Vein | pay health for the last mana |
| 12, 16, 22 | Ice Lance / Glacier (12), Rime Bite (16), Glass Shards / Absolute Zero (22) | Rime's depth |

### Inker (rogue)

**Floor 1:** *"Every hit you keep sharpens your Edge; at five, your next Flurry crits
twice."*

**What works against instinct today.** Edge is carved as a face *lands*, so rerolling
struck faces farms it. Players (and the bot) who do so lose 6.8 points: a trap built
into the rule.

**Rule change, the core.** *Edge is carved by the striking faces you confirm*, not by
faces that land.
- Rerolling can't farm Edge. The instinct ("keep the good faces, reroll the bad")
  becomes the right play by rule, and the hint in the practice step becomes
  unnecessary.
- Edge already carries across rounds, so it still fills in two or three turns.

**The ladder.**

| Floor | Arrives | What the player feels |
|---|---|---|
| 1 | Edge on confirmed strikes, the double-crit Flurry | "keep your hits" |
| 5 | Quick Hands: once a round, a face you reroll away carves 1 | now a reroll sharpens too (the depth, as an upgrade) |
| 10 | Twist the Knife (+2 on a foe below half) | finishing |
| 15 | Low Blow (an Edge strike weakens) | control |

Low Blow moves from 10 to 15; Twist (simpler) comes first.

### Kindler (cleric)

**Floor 1:** *"Healing and mana build your Watchfire: it takes blows for you, then
burns the foe."*

**What works against instinct today.**
- The core is instinctive.
- Its hidden lever is spells (+4.1 points, which the bot and most players skip).

**Rule change, the class's own.** *Casting a spell adds 1 fire.* Spells become part of
the Kindler's own loop, so the player who takes a spell card sees why at once.
(Alternative: a fire spell in the Kindler's starting kit.) To measure.

**The ladder.**

| Floor | Arrives | What the player feels |
|---|---|---|
| 1 | Watchfire, Ember Ward | "heal and the fire grows" |
| 5 | Bank the Coals (a quarter of the fire stays) | the fire builds over rounds |
| 7 | spells kindle | a reason to take spell cards |
| 10 | Sanctuary (the burn heals 1) | the loop closes |

### Tracker (ranger)

**Floor 1:** *"Every hit you land steadies your Aim; at five, your next hit is a
Called Shot."*

**What works against instinct today.** The scatter: a striking face rerolled onto a
full bar throws all the Aim away, from the very first fight. A floor-1 penalty with no
upside.

**Rule change, the core.** *No scatter before floor 10.* Until then, Aim past the top
is just lost, as the Carver's Fury overflow.
- From floor 10, **Overdraw**: one notch past the top makes the Called Shot ×2 instead
  of ×1.5, but a second scatters.
- The scatter becomes a gamble the player opts into, not a floor-1 trap.

**The ladder.**

| Floor | Arrives | What the player feels |
|---|---|---|
| 1 | Aim + the Called Shot (pierces), no scatter | "hit, and shoot when it's full" |
| 3 | the Trail (the next face shown), Steady Breath | reading ahead |
| 5 | Hobble (a Called Shot slows) | control |
| 10 | Overdraw (scatter risk for ×2) + Patience | the gamble, and its insurance |

---

## 3. A ladder for the shared systems

**Rule of thumb:** at most one new thing a floor through floor 10, and each arrives
when it first matters.

| Floor | New shared idea | Today | Why there |
|---|---|---|---|
| 1 | dice, rerolls (3 a turn), locks, the foe's move shown, a loot table with one gear card | floor 1 + 12 more | the fight is the game: learn it alone |
| 2 | Level Up table: a skill card, **auto-placed on its best face** | floor 2-3, with a placement choice | which face measured as no choice: remove it |
| 3 | the first fork: Rest / Market / Event doors | after 3 | unchanged |
| 4 | wind-ups (charges) | 1 | the fight's best decision deserves its own floor |
| 5 | warden; stat cards; coins on a table (reroll, banish) | 1-3 | the first wall, with the tools to build for it |
| 6 | statuses (Burn / Chill / Shock) from foes; spell cards | 1-5 | elements arrive with the spells that use them |
| 7 | bargains | 3 | one deal at a time |
| 8 | events: check and shortcut (parley at 12) | 2-11 | |
| 9 | block becomes the meter (carries through the fight); rank-ups | 1-7 | the meter measured as neutral: delay it until builds want it |
| 10 | boss, shop, clan pouches and the oath | 3 / 15 | clans as the second act (discovery already holds oaths to 10) |
| 11-20 | gambles (11), weather (11), rare and fuse cards (12), rivals (12), parley (12), Elite door (fork 12), upper bargains (11) | 1-11 | depth for players who reached the middle |
| 21+ | the smith | 21 | unchanged |

### What could be merged or removed

| Today | Proposal | Why |
|---|---|---|
| Choosing which face a skill sits on | **remove the choice**: auto-placed on its best face (the bot's rule) | measured as no choice (−1.4 to +0.7) |
| The armour meter and the 78 % flat cut, both on floor 1 | **one rule until floor 9**: armour cuts each blow. From 9 the meter adds on top.
The Carver meets it at 3, through Set Your Feet, as its own tool | the meter measured as neutral or worse for the bot; the Carver's Bastion is built on it, so the Carver keeps it from 3 |
| The foe's die *and* its move *and* the read tiers | **show the move only** until floor 10 (the die stays, its face hidden) | the dice measured as balance-neutral; the move is what a player acts on |
| Weather from floor 1 | **from floor 11**; storms at 15 and 20 | measured as no choice; atmosphere for the middle |
| Gamble cards from floor 1 (p10) | **from floor 11** | a hidden card is the opposite of a first lesson |
| Rare merchants as their own event | **fold into the shop** (one stall with a rare shelf) | measured as noise; one place to buy |
| Basic skills | **keep** | they are what makes floor 1 a game; off measured as noise but they carry the first lesson |
| Three peaceful events (check, shortcut, parley) | check and shortcut at 8, parley at 12 | same choice (risk for skip), one at a time |
| Mastery's sidegrade die | out of the climb's load (between climbs only) | unchanged in play |

### What it means for floor 1

A new player's first floor goes from **15 ideas to 5**:
- roll and reroll;
- lock a die;
- read the foe's move;
- the calling's bar, in one sentence;
- take a gear card.

The Tower's depth is all still there; it arrives over floors 2-12, one idea a floor.

## 4. Which face a skill goes on: making the choice count

The user's decision of 22 December: keep the ring, with the best face already
selected, and make the choice meaningful. A face comes up 1 in 6, so today the only
question is which face you give up. The manager asked for three rules, A, B and C.
The measurement found a fourth thing first: a bug, called F here.

**Method.** The same seeds for every cell: 5 callings, 1,000 seeds each, Heat 0 and
Heat 3, every unlock, the greedy bot. Each rule is played twice: with the bot's face
(the face the game preselects) and with a random face among those offered. **Choice
gain** = bot minus random: what a good choice is worth over a careless one (target:
3 to 5 points). **Total** = bot minus today's bot.

### F, the preselected face was wrong (a bug, not a rule)

The face the game preselects (`towerBestSkillFace`, "let the die decide") rates each
face with `simFaceValue`. That function rates a skill set on a plain Attack, Defend or
Mana face as if the face were still plain: a gain of 0. So the preselected face never
pointed to a plain face. It always overwrote a skill (58 to 95 % of placements by
class), the hero's best strike included. That is QA's finding: "Holy Light twice and
Aimed Shot once would have gone, with a plain 1-point face free."

**F** rates a skill on a plain face as the fight plays it: the skill at 0.7 power,
with an Attack face still striking at least its own blow and a Heal face still healing
at least its own amount. With F the preselected face takes a plain Guard 30 to 40 % of
the time, then a plain Strike, and overwrites a skill only when that's better. It
matches QA's best play.

### Results, Heat 0 (Heat 3 in brackets)

| Rule (on top of F) | Choice gain, average | Choice gain by class (Carver, Drawer, Inker, Kindler, Tracker) | Total vs today, average |
|---|---|---|---|
| Today (no F) | +2.5 (+0.5) | −0.9, +1.1, +4.4, +0.3, +7.4 | 0 |
| **F alone** | **+4.0 (+1.5)** | +3.4, +0.7, +8.6, +2.8, +4.6 | **+3.2 (+1.7)** |
| A, the face keeps ¼ of itself | +5.9 (+3.3) | +3.2, +10.0, +9.1, +6.0, +1.4 | +6.5 (+4.4) |
| A, the face keeps ½ of itself | +10.4 (+5.4) | +10.2, +9.3, +15.3, +6.6, +10.4 | +14.4 (+8.1) |
| B, +1 to each plain neighbour | +6.1 (+3.4) | +0.7, +8.2, +11.3, +4.0, +6.2 | +7.8 (+4.6) |
| C, same element ranks up and keeps the old | +4.2 (+1.7) | +7.1, +1.3, +7.8, +2.4, +2.6 | +3.4 (+1.9) |

- **F alone already puts the choice in the target band** (+4.0 at Heat 0). The
  question becomes "a plain Guard, a plain Strike, or a skill I hold?", and the
  answer depends on the class. No new rule and no new screen.
- **A** gives the most texture, but unevenly. At ¼ the Drawer gains 10 points and the
  Tracker loses 3 (its Steady Breath wants faces that don't strike). At ½ it is a
  trap: a good choice is worth 10 points, and the game gets 14 points easier.
- **B** is mostly the Drawer: its Mana face next to a skill pours double (+18.5).
  Without Mana faces it might work, but it is the hardest to read on a small ring.
- **C** adds nothing over F (+0.2): same-element pairs are rare, and the old skill
  kept off the die does little.

**F's cost.** F moves the game for a player who follows the preselected face: +3.2
(+1.7). The Drawer (−1.3) and the Tracker (−1.4) lose a little, because their best
pick was often to overwrite a weak skill. A player who already overwrote plain faces,
as QA did, gains nothing: for them F is the hint becoming right. The pins move with
the bot.

### Recommendation

1. **Ship F** as a fix: the preselected face rates a plain face as the fight plays it
   (Core: `simFaceValue`; the screen doesn't change). Re-pin; if the manager counts
   the +3.2 as a game change, a foe step of about ×1.03 from floor 2.
2. **Keep A for later**, at ¼, once its spread is fixed: a rule per face type ("a
   Strike keeps a quarter of its blow"; a Guard and a Mend keep theirs) and the
   Tracker's Steady Breath allowed to count the skill. Measure again then.
3. **Drop B and C.**
4. **On the ladder:** the placement arrives with the first skill card (floor 2), the
   best face preselected, as today.

The sim switches for all of this are on the measurement branch (`TOWER_SWEEP_PLACE`,
`TOWER_SWEEP_FACEPICK`, `TOWER_SWEEP_PLACETRACE`); nothing is on main.

### QA's three ladder items (measured 23 December)

Same method: greedy bot, every unlock, 1,000 seeds per calling. Order: Carver,
Drawer, Inker, Kindler, Tracker. Change vs live today at Heat 0, with Heat 3 in
brackets.

- **The Carver's self-kept Guard.** The sim never applied it. With the live rule on,
  the Carver goes from 10.4 % to 3.9 % (2.7 % to 0.9 %); the others don't move. The
  fix is prepared as 2.10.439 (a Guard of 2 that doesn't keep itself), waiting for
  the user.
- **A wind-up always shown.** The bot strikes a foe winding up when it can read it.
  Whether the wind-up is read by Perception or always shown, every calling stays
  within ±0.8: information only. Proposed as 2.10.441: a flag in the fight, dark
  ground included, an ambush's first round left blind. UX draws it first.
- **Two of three pack foes act.** Packs of three exist only from floor 16.

| Pack health | Carver | Drawer | Inker | Kindler | Tracker | Average |
|---|---|---|---|---|---|---|
| ×1.0 | +4.8 | +9.0 | +3.7 | +7.1 | +4.2 | +5.8 (+3.2) |
| ×1.2 | +2.5 | +4.4 | +1.6 | +4.6 | +0.3 | +2.7 (+1.7) |
| ×1.4 | −0.2 | +3.0 | −1.9 | +1.1 | −0.9 | +0.2 (+0.4) |
| ×1.5 | −1.0 | 0.0 | −3.6 | −0.1 | −1.9 | −1.3 (−0.2) |
| ×1.6 | −1.5 | −1.5 | −4.9 | −0.7 | −3.0 | −2.3 (−0.7) |

  The rule moves power towards the Drawer, whose spells hit the pack. Not as is.
  **Closed (manager, 23 December):** packs stay as they are; the wall at floor 16 is
  the upper floors' design. No Drawer trim, no pack cap.

## 5. The clans (study E1, measured 23 December)

Live today (rules 23, the real Carver), greedy bot, every unlock, 1,000 seeds per
calling, Heat 0 unless said.

**Who sees which clans.** The pool is fixed by race and calling: 3 to 5 clans. Four
pairs have only 3 (dwarf Carver, elf Inker, human Kindler, human Drawer), so the same
three pouches come every Level Up: QA's dwarf Carver. The Dominion and the Penitents
are in most pools, so each is dealt on about 60 % of tables; the Compact on 33-37 %.

**Standing and the oath.**
- Every oath is the pity oath on floor 15: 84 % of climbs swear, all on 15 (34 % of
  a new player's climbs). Not one oath was earned by standing.
- The highest standing a climb reaches with any clan: 2 in half the climbs, 3 in a
  quarter, 6 (the oath) in 11 of 5,000. QA's "never past 3 of 6" is the normal case.

| Variant | Average win, Heat 0 (Heat 3) | Oath earned before 15 |
|---|---|---|
| Today (oath at 6) | 15.5 (5.5) | 0 % |
| The top-standing clan always dealt | 14.9 (5.8) | 0 % |
| Oath at 4 | 15.5 (5.5) | 2 % |
| Oath at 3 | 15.3 (5.5) | 15 % (floors 8-13) |

Standing is too slow to matter: a gift gives a fraction of a point and the pouches
spread over 3-5 clans. The oath's timing barely moves balance, so making standing
count is a design choice, not a risk. The lever would be the pace (about double the
standing a gift gives), with the oath at 4; not measured yet.

**Balance per clan sworn** (climbs that reached 15): Compact 12 %, Crows 18 %, Mire
19 %, Vigil 19 %, Dominion 20 %, Penitents 20 %. The Compact is weak, and the warrior
sees it most (warrior + Compact 6 %).

**Faster standing, on top of the four pending changes** (every unlock, Heat 0):
standing at the pace as built (×2) with the oath at 4 earns the oath in 78 % of
climbs, median floor 9 (60 % and floor 8 with no unlocks), for an average of −1.8
(−0.8 with the clan's fighter for 3 floors). The Kindler (20.6 → 16.6) and the
Tracker (13.7 → 10.4) lose most. Split for those two: the oath at 4 alone costs
nothing (20.6 / 13.6); the faster standing alone gives the whole loss (17.0 / 8.9).
The cause: standing unlocks each clan's deeper skills in its pouch, and they push out
the strong general skills (the Tracker takes Mending Touch in 43 % of climbs, from
0 %; the Kindler takes Smite 2.4 times as often, and Radiant Judgment and Celestial
Ward less). Keeping the bot on its own die changes nothing, so it is not the die.

**Gifts counting double towards the oath only** (skill tiers at today's pace), the
oath at 4, the free oath at 15 kept, the four fourth clans added, on top of the four
pending changes: the oath is earned in 74 % of climbs, median floor 9 (56 % with no
unlocks), at no cost: average −0.04 at Heat 0 (+0.3 at Heat 3), every calling within
±0.2. With the clan's fighter for 3 floors after the oath: +1.0 (+1.2), the Drawer
+1.9.

**Merges, toned down** (the last merge setup: second half on a quarter of draws, both
faces at full power): untoned +3.6 on average; Wrath of Dawn +2 ×1.4 and Unbreakable
Will heal 6: +2.1; Wrath of Dawn +1 ×1.2 heal 1 and Unbreakable Will heal 4: +1.2
(Heat 3 −0.1), the Drawer level, the Kindler level, the Inker +4.6 (Venomous
Ambush).

**Proposals on paper (no build; Narrative checks the lore).**
- *A fourth clan for the four three-clan heroes.* Narrative's lore picks, checked
  against each hero's three (a pick already in the pool gives way to the second):
  - the dwarf Carver (Dominion, Vigil, Compact): **the Crows**, who live by
    contracts; Crows-Vigil is Hostile, Crows-Dominion and Crows-Compact trade;
  - the elf Inker (Crows, Mire, Penitents): the Mire is already one of its three,
    so **the Vigil** (second pick); allied with the Penitents;
  - the human Kindler (Dominion, Vigil, Penitents): the Vigil is already one of its
    three, so **the Crows** (second pick); Hostile with the Vigil, Trade with the
    Dominion;
  - the human Drawer (Crows, Dominion, Penitents): **the Mire Courts**; Hostile with
    the Dominion and the Penitents, Wary with the Crows. The most strained of the
    four, but no feud or war.
  No pick is at war or in a blood feud with the hero's three (relations steps 1-2).

- *What the Compact lacks against the Vigil.* In the Tower, swearing mostly gives the
  clan's die. The Compact's Cinder die is a d6 bought at 140: Strikes of 2 and 3,
  Guards of 2. The Vigil's is a d8 bought at 250: Strikes of 3, a Guard of 3, a Mend
  of 5 and two skills. One Tower-only number: the Cinder die's numbered faces +1
  (Strikes 3 and 4, Guards 3), to measure before anything else.
  **Measured and moot:** the bot keeps rolling its own die. 19 % of climbs own a
  Steady clan or die-card die, but 0.2 % end with one in play, and 127 of 131 sworn
  Compact and Vigil heroes roll their starter or apprentice die. So the clan's die
  barely counts. The Compact's weakness must come from its pouch's cards and its boon,
  and from the warrior seeing it most. On top of the four pending changes (439
  repairs the Carver) the sworn rates are Compact 18 %, Crows 20 %, Dominion 20 %,
  Vigil 24 %, Penitents 24 %, Mire 25 %.
- *Found on the way:* both clan dice carry a Steady Guard, so they keep themselves
  as the Carver's Tower Face did; so do the iron, bulwark, headsman and chorus dice
  (die cards). Making them all a plain face worth 1 more (2.10.442) measures as noise
  (±0.2), since the bot rarely rolls them: a consistency fix for the player who does.

*(Section 6, the two versions and the shippable steps, follows.)*
