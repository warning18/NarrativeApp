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

*(Sections 4-6, the two versions, the measurements and the shippable steps, follow.)*
