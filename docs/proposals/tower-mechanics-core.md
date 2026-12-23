# The Tower, mechanic by mechanic: how to play it, what to improve (Core)

The manager's brief of 22 December 2026, for the user: a playthrough of each Tower
mechanic on main at **v2.10.411 (rules 23)**: how it works, the best way to play it,
the evidence, a verdict and improvements. **A report only.** Nothing here changes a
rule, a number or a line of code on main; the user picks. QA plays the same mechanics
by hand on the real screens, separately.

## Correction of 23 December: the live Carver is weaker than this report says

Every Carver (warrior) figure below comes from the simulator, which never applied
one live rule: **a Steady face keeps itself.** On the fight screen it locks as it
lands, and with one die that ends the rerolls. From Tower floor 2 the Carver's
Tower Face (its first Guard) is Steady, so about one round in five ends on a Guard
the player didn't choose (QA's play of 2.10.411: 18 of 90 rounds). Proven on main
by QA's `qa_tower_face_confirm_test` and by `steady_keeps_itself_test` (branch
`claude/core-439`). With the rule on in the sweep (greedy, every unlock, 1,000
seeds):

| Carver | Heat 0 | Heat 3 | Median floor |
|---|---|---|---|
| As this report says (sim) | 10.4 % | 2.7 % | 23 |
| **Live today** | **3.9 %** | **0.9 %** | **19** |

The four other callings don't move. The self-keep also cuts the Carver's best play,
fishing for Fury (A1), which lives on rerolls.

**Decisions that used the 10.4:**
- A1 and top-ten item 4 ("teach Fury fishing", 10.4 → 17.1): the gain stays, but
  from a lower base;
- the ladder's Carver instinct rule ("every reroll carves", 10.4 → 12.7);
- the "Carver about level with the others" reading in the calling tables (A-batch,
  perks, pouches, spells, rarity): live, it is the weakest by far;
- the class balance the ladder keeps (the Drawer at 22 "stays", the others around
  15): the Carver isn't at 10 but at 4.

**The fix proposed** (v2.10.439, waiting for the user): the Tower Face becomes a
plain Guard of 2 (its +1 kept, no Steady). That is what the simulator already
plays, so the sim figures in this report become the live ones, with no re-pin
beyond a Hex now able to roll that face again (live pins 4/90/6972 and
70/366/11577). Story's Steady doesn't change.

## In short

1. **The card choice is the game.** Random picks keep a quarter of the wins; refusing
   every card keeps none. Pouches and gear are the strongest systems in the Tower.
2. **The unlocks are the progression, and a new player meets a wall.** Without them
   every calling wins under 4 %, and a quarter of new climbs die at the floor-10 boss.
3. **Each calling has one hidden lever**:
   - the Carver gains +6.7 points by fishing for Fury;
   - the Kindler gains +4.1 by taking spells;
   - the Inker loses 6.8 if it fishes like the Carver.

   None of the three is told to the player.
4. **The newer fight systems are balance-neutral as the bot plays them**: the armour
   meter, skills on faces, the foes' dice and weather. That is fine for the foes' dice
   and weather (made for reading and atmosphere). It is a warning for the meter and
   skill placement, which ask for thought and give nothing back.
5. **Leaks**:
   - coins left unspent (a third of those earned);
   - die cards absent with every unlock, and ignored without them;
   - a floor-21 wall;
   - an uneven Green Descent (the Drawer 44 %, the Tracker 13 %).

The ranked top ten is at the end, with the always-right and never-right choices.

## How the evidence was made

- **The bot** is the Tower's own (`playTowerRun`, lib/data/tower/tower_bot.dart). It is
  driven through the sweep (`test/qa_tower_sweep_test.dart`) with the **careful
  player**: it casts every spell its mana pays for (`TOWER_SWEEP_SPELLFIRST=1`) and takes
  the bot's best card.
- **Every batch**: 1,000 seeds (5001 to 6000), each played by all five callings
  (`TOWER_SWEEP_CROSS=1`), at Heat 0 and Heat 3, with every unlock. That is 2,000 climbs
  per calling per batch.
- **Reading the numbers**: "win" is the share of climbs that took the top (floor 30);
  "med" is the median floor reached. At 1,000 seeds, a difference under about 1.5
  points at Heat 0 (under 1 at Heat 3) is noise.
- **The sweep switches** used for the controls ("off" for each calling's core, the
  armour meter, the foes' dice, skill-on-face, basic skills and weather) were added on branch
  `claude/core` only, in the test file. Nothing in `lib/` changed.
- **The batches**:
  - A: live, naive, each core off, fishing;
  - B: the armour meter, foes' dice, skill on a face, basic skills and weather, each
    off;
  - C: refuse, random, first card, prefer gamble, prefer spell, no gear pouch, no
    pouches;
  - D: no bargains and doors, no rare merchants;
  - E: no unlocks, mastery rank 5, clan rank 5, the Green Descent.

  That is 21 batches, 210,000 climbs.
- **The bot's own logs** (checks, shortcuts, stores, coins, deaths by floor) come from
  the live batch's 10,000 climbs.
- **Three ways to play each mechanic**:
  - **well**: the bot as built, plus the choice the mechanic rewards where the bot can
    play it;
  - **naively**: random card choices (`POLICIES=random`), the bot's fight play
    unchanged;
  - **ignoring it**: the mechanic switched off.
- **Where the bot cannot play a choice**, the advice is marked **judgement**.

---

## A. The five callings

### The batch behind this section

| Calling | Heat | well (the bot as built) | naive (random cards) | core off | fishing (reroll to fill the bar) |
|---|---|---|---|---|---|
| Carver (warrior) | 0 | 10.4 %, med 23 | 1.7 %, 19 | 10.1 %, 23 | **17.1 %, 24** |
| | 3 | 2.7 %, 19 | 0.4 %, 15 | 3.2 %, 18 | **5.9 %, 20** |
| Drawer (mage) | 0 | **22.4 %, 25** | 5.9 %, 21 | 18.8 %, 23 | 22.3 %, 25 |
| | 3 | 10.3 %, 22 | 1.5 %, 18 | 8.9 %, 19 | 10.3 %, 22 |
| Inker (rogue) | 0 | **15.6 %, 24** | 3.1 %, 19 | 9.7 %, 22 | 8.8 %, 22 |
| | 3 | 2.9 %, 18 | 0.6 %, 15 | 1.6 %, 17 | 2.6 %, 16 |
| Kindler (cleric) | 0 | 11.3 %, 23 | 3.6 %, 21 | 9.5 %, 22 | (no fishing bot) |
| | 3 | 3.9 %, 20 | 0.8 %, 18 | 3.6 %, 19 | |
| Tracker (ranger) | 0 | **15.1 %, 24** | 2.1 %, 19 | 9.9 %, 22 | (no fishing bot) |
| | 3 | 4.1 %, 19 | 0.7 %, 14 | 2.4 %, 17 | |

Two things hold for every calling:

- **The cards matter far more than the core.** Random choices cut every calling to a
  quarter of its wins or less.
- **Each core is worth a few points**, except the Carver's as the bot plays it.

### A1. The Carver (warrior): Fury and the heavy blow

**How it works**
- Every striking face carves 1 Fury the moment it lands, on the roll and on every
  reroll, and keeps its notch if rerolled away (lib/combat/carver_core.dart:1-15).
- At 5 Fury (`furyMax`, profession_cores.dart:46) the next damaging face confirmed is the
  heavy blow, which spends it all.
- The foes' turn still feeds Fury, once a turn at most and not when the armour meter
  stops the blow whole (carver_core.dart:55-62).
- **Starters** (:62-96):
  - Set Your Feet: a Defend face fills the armour meter as it lands.
  - Blood Price: at 4 Fury, pay the last notch in health.
  - True Edge: a heavy blow fired with no overflow pierces.
- The **Bastion kit**, by floor, turns block into damage (carver_bastion.dart:1-22,68):
  Bastion Slam, Shoulder In, Brace, Ram, Overbuilt, Bedrock, Unbroken.

**Best play**
- **Fish for Fury.** Reroll a striking face that has already carved while one more
  notch still can't reach 5. The notch is kept and the new face may carve again.
- Stop as soon as the face that just landed carves the fifth notch: that face is the
  heavy blow when you confirm it (carver_core.dart:8-9, 80; the sim stops exactly
  there, sim_fight_party_turn.dart:413-416).
- **Don't reroll everything** below the top: the earlier sweep found `fishall` lost
  ground (docs/simulation/carver-sweeps.md).
- Use Blood Price only above half health.

**Evidence** (A batch above): fishing takes the warrior from 10.4 % to 17.1 % at Heat 0
and from 2.7 % to 5.9 % at Heat 3. The bot as built, which does not fish, is level with
the core off (10.1 %).

**Verdict: strong, but hidden.** A player who learns to fish has the second-strongest
calling. One who does not plays a warrior no better than before the Carver. The gap
between the two (+6.7 points) is the largest skill gap of any mechanic in this report.

**Improvements**
1. **Say it on the reroll.** The Reroll button and the Fury bar show "+1 Fury per
   striking face you reroll". The player learns the core's one real decision. Size S;
   no balance risk (it only informs). **UX.**
2. **Make the bot fish for Fury.** The sweeps then measure the warrior as a good player
   plays it, so later tunings aim at the real game. Size S (a sim default); every pin
   moves. **Core.**
3. **Re-tune after (2)**: fishing at 17 % puts the warrior just above the Inker and the
   Tracker and under the Drawer. If the user wants the five within ~3 points, trim the
   heavy blow from its live multiplier by about a tenth, then re-sweep. Size S; balance
   risk is exactly what is measured. **Core.**

### A2. The Drawer (mage): Ink and Lines

**How it works**
- A Mana face pours its mana into the pool the moment it lands, on the roll or a
  reroll, and keeps it if rerolled away (lib/combat/drawer_core.dart:1-16). Spells can
  be cast between rolls.
- The Ash Well still starts each fight empty, keeps the heal after a win, and opens
  floors 1-10 with 2 mana (tower_pace.dart:36). Its double and its discount are gone
  (drawer_core.dart:33-41).
- **Starters**, each once a round (:96-122):
  - Brimming Hand: a pour 1-2 short of full fills it.
  - Open Vein: the one missing mana is paid with 6 health.
  - Two Hands: a spell of a new element costs 1 less.
- **Rime** (lib/combat/drawer_rime.dart:1-30): a pour that lands the pool exactly on
  an Ice spell's cost chills the hardest-hitting foe; a pour over the top melts every
  foe's Chill. The trial kit arrives by floor.

**Best play**
- Cast before the die, so the pour has room.
- Reroll a Mana face that has poured while the pool still has room: it already paid.
- Alternate elements for Two Hands.
- Keep Open Vein for the killing spell, not the opener.
- In Rime fights, aim the pour at the Ice spell's cost and never past the top. (Rime's
  lines are **judgement**: the bot's Rime lines are an ablation only.)

**Evidence**
- Core on vs off: 22.4 % vs 18.8 % at Heat 0; 10.3 % vs 8.9 % at Heat 3.
- Fishing changes nothing (22.3 %): the pour already makes the reroll free, and the bot
  rerolls a poured face anyway.

**Verdict: strong; the strongest calling** by 7 to 12 points at Heat 0, and the
easiest to play well.

**Improvements**
1. **Close the gap to the others** if the user wants them even: the per-calling Tower
   scale (`towerR11ProfessionScale`) gives the mage's foes a few percent more. The
   player feels a slightly harder mage, the same kit. Size S; the risk is measured by
   the sweep. **Core.**
2. **Show the exact-cost target in Rime fights.** A notch on the ink well at the cost
   of each known Ice spell; the pour that lands on it lights. The player sees Rime's
   one rule. Size S/M; no balance risk. **UX.**

### A3. The Inker (rogue): Edge and sure crits

**How it works**
- Every striking face carves 1 Edge as it lands, on the roll and on every reroll.
- At 5 (`inkerEdgeTop`, inker_core.dart:42) the next strike is an Edge strike: both of
  Flurry's hits are sure criticals, and it spends the Edge. Edge is kept from round to
  round within a fight.
- **Starters** (:1-15):
  - Quick Hands: once a round, a non-striking face rolled away carves 1 too.
  - Low Blow: an Edge strike Weakens 10 % for a turn.
  - Twist the Knife: +2 damage on a foe below half.

**Best play**
- **Do not fish for Edge.** Keep the good faces; Edge fills on its own over a fight.
- Reroll only the faces the bot would (blanks and weak ones); Quick Hands pays for
  those.
- Aim the Edge strike at a foe just under half health for Twist.

**Evidence**
- Core on vs off: 15.6 % vs 9.7 % at Heat 0 (+5.9); 2.9 % vs 1.6 % at Heat 3.
- **Fishing for Edge: 8.8 %**, below the core off. Throwing away good faces to carve
  costs more than the crits give, as the earlier sweep found too
  (docs/simulation/inker-sweeps.md).

**Verdict: strong, with a trap.** The same instinct that makes the Carver strong ruins
the Inker.

**Improvements**
1. **Tell the two apart in play.** The Edge bar's hint reads "Edge fills as you strike.
   Keep your good faces", where the Fury bar invites the reroll. The player stops
   carrying the warrior's habit over. Size S; no balance risk. **UX** (words:
   **Narrative**).
2. **Give a reroll something** (optional): Quick Hands to "any face rolled away"
   instead of "a non-striking face". Fishing then stops being a trap. Size S; risk
   medium (re-sweep). **Core.**

### A4. The Kindler (cleric): the Watchfire

**How it works**
- A kindling face (Mana, Heal, or a Skill face that heals or gives mana) adds 1 fire to
  the Watchfire as it lands, on every roll (lib/combat/kindler_core.dart:1-16,41).
- The fire takes the foes' blows first; what is left burns the foe at the round's end
  (profession_cores.dart:8-14).
- A heal from the die burns the foe for its amount once (`kindlerHealBurnShare` 1.0).
- **Starters**:
  - Ember Ward: once a round, a Defend face rolled away kindles.
  - Sanctuary: the round's burn heals 1.
  - Bank the Coals: a quarter of the fire stays after the burn.

**Best play** (**judgement**: there is no fishing bot for the Kindler)
- Keep healing faces even at full health: the overflow is fire.
- Reroll a Defend face once a round for Ember Ward.
- Against a wind-up, build fire before the release: it soaks the doubled blow.
- Take Heal and Mana face upgrades over Attack ones.

**Evidence**
- Core on vs off: 11.3 % vs 9.5 % at Heat 0 (+1.8); 3.9 % vs 3.6 % at Heat 3 (noise).
- Random cards cost it least of the five (3.6 %): its strength is in the die, not the
  build.

**Verdict: fair, the weakest core.** It plays, but the bar barely moves the result.
The Kindler's real lever is elsewhere: spells (C7).

**Improvements**
1. **Kindle 1 → 2 on a Heal face** (Mana stays 1). The fire becomes a real shield and a
   visible threat; the earlier sweep said 2 on every face ran hot, so only half of it.
   Size S; risk medium (sweep). **Core.**
2. **Show the fire's burn before the round ends**: "the fire will burn for N". The
   player sees why to keep healing. Size S; no risk. **UX.**
3. **Take the spell cards** (C7): preferring spells lifts the Kindler from 11.3 % to
   15.4 %, the largest single gain any calling gets from a change of play. Its
   playstyle should say so. Size S; no risk. **Narrative** (text), **Core** (bot).
4. **A Kindler fishing bot** (reroll a non-kindling face while the fire is low), to
   measure the best line instead of guessing it. Size S. **Core.**

### A5. The Tracker (ranger): Aim and the Called Shot

**How it works**
- Every striking face carves 1 Aim as it lands, on every roll.
- At 5 (`trackerAimTop`, tracker_core.dart:38) the next strike is a Called Shot: ×1.5
  (:41), pierces, and spends the Aim.
- A notch carved at the top **scatters** the Aim to 0.
- The Trail shows the next face (profession_cores.dart:20-22).
- **Starters** (:1-15):
  - Steady Breath: once a round, a non-striking face carves 1.
  - Hobble: a Called Shot slows its target.
  - Patience: once a fight, a scatter keeps half.

**Best play**
- **Once the bar is full (5 Aim), stop rerolling and confirm.** The face that carved
  the fifth notch is the Called Shot. A striking face that lands with the bar already
  full scatters it (trackerCarve, tracker_core.dart:44-48), and the Trail warns of it
  (`nextScatters`, :74-76). (Corrected 22 December: an earlier draft said 4.)
- Fire the Called Shot at the foe with the most armour (it pierces).
- Keep Patience for the boss.
- The stop-when-full rule is **judgement**: the sweep's Tracker
  (lib/data/sim_combat/sim_spell_cast.dart:129-142) carves and scatters but
  is not measured against a player who reads the Trail.

**Evidence**: core on vs off is 15.1 % vs 9.9 % at Heat 0 (+5.2) and 4.1 % vs 2.4 % at
Heat 3: the largest gain at Heat 3.

**Verdict: strong.** Its risk (the scatter) is real and readable.

**Improvements**
1. **Make the scatter warning louder.** The bar already knows when the Trail's
   next face would scatter (`nextScatters`, tracker_core.dart:74-76). Put the
   same warning on the Reroll button itself, where the player's thumb is. Size S;
   no risk. **UX.**
2. **Patience twice in a boss or warden fight** (once elsewhere). In long fights, an
   unlucky scatter no longer costs the whole bar. (An earlier draft said "once a
   floor": since a floor is one fight, that was no change.) Size S; risk small (sweep).
   **Core.**

### Section A in one line each

- **Carver**: fish for Fury. Strong when played that way, invisible when not. Teach it.
- **Drawer**: strongest calling; cast before the die. Maybe trim.
- **Inker**: never fish. The bar should say so.
- **Kindler**: weakest core; take spells (+4.1 points), and let the Heal face kindle more.
- **Tracker**: stop rerolling once the bar is full; carry the scatter warning to the Reroll button.


---

## B. The fight

### The batch behind this section

Each new fight system was switched off, one at a time, against the same 1,000 seeds
(win %, Heat 0 / Heat 3):

| Calling | live | armour meter off | foes' own dice off | skill on a face off | basic skills off | weather off |
|---|---|---|---|---|---|---|
| Carver | 10.4 / 2.7 | 11.9 / 3.2 | 9.1 / 2.9 | 9.2 / 2.4 | 10.5 / 2.9 | 9.9 / 2.6 |
| Drawer | 22.4 / 10.3 | 25.2 / 10.5 | 24.1 / 10.9 | 23.1 / 10.2 | 21.3 / 9.4 | 22.3 / 10.6 |
| Inker | 15.6 / 2.9 | 14.7 / 4.5 | 15.7 / 3.8 | 14.2 / 3.5 | 15.9 / 3.2 | 15.2 / 2.7 |
| Kindler | 11.3 / 3.9 | 12.8 / 3.5 | 10.2 / 4.3 | 11.2 / 3.2 | 11.6 / 3.7 | 10.4 / 4.1 |
| Tracker | 15.1 / 4.1 | 14.3 / 5.5 | 14.4 / 4.1 | 15.6 / 4.4 | 15.0 / 4.2 | 14.1 / 4.0 |

**What it says.** No fight system moves the result past noise for every calling.
Each is close to balance-neutral as the bot plays it. That is right for the foes' own
dice, which were meant to make the foe readable, not harder. It is a warning for the
armour meter and the skills on faces: they ask the player to think, and the bot (who
thinks simply) loses nothing without them.

### B1. Rolling, keeping and rerolling

**How it works**
- Three rolls a turn (`maxRollsPerTurn`, lib/combat/fight_numbers.dart:8). A locked die
  stays (lib/combat/die_locks.dart:1-8).
- The bot rerolls every face below its die's mean
  (lib/data/sim_combat/sim_fight_party_turn.dart:358-430).

**Best play**
- Reroll faces below the die's average, and keep the rest.
- The calling changes this rule: the Carver also rerolls struck faces while short of
  Fury (A1), the Inker never does (A3), the Tracker stops once its Aim is full (A5).

**Evidence**: the bot's own rule; there is no "no reroll" control. **Judgement** past
the callings' batches.

**Verdict: fair.** It is the base of every decision, and simple.

**Improvement**: show the die's average on the long-press of a die ("rerolling gains on
average +N"). The player learns the one rule the bot plays by. Size S; no risk. **UX.**

### B2. Skills on faces, and basic skills

**How it works**
- A skill earned in the Tower is placed on a face of a die and fires when that face
  lands (lib/data/tower/tower_skill_face.dart:1-22, live :43).
- Basic skills give every calling a small kit from floor 1
  (lib/data/tower/tower_basic_skills.dart:1-12, live :22).
- The bot places skills by its own rule (`towerBotPlaceSkills`,
  lib/data/tower/tower_bot.dart:357).

**Best play** (**judgement**): put a strong skill on the die's most common face. Put a
heal on the face you would otherwise reroll, so a bad roll still pays.

**Evidence**: off vs on is within noise for all five callings (−1.4 to +0.7 at
Heat 0).

**Verdict: ignorable as balance, good as feel.** It gives the dice a story, but where a
skill sits barely matters.

**Improvements**
1. **Make the placement matter**: a skill on a face that is rolled *less* often
   fires stronger (×1.5 on a 1-in-6 face, ×1 on a doubled face). Placing becomes a
   real choice between reliable and strong. Size M; medium risk (sweep). **Core.**
2. Or accept it as flavour, and make placement a single tap ("best face" button). The
   player spends no time on a choice that does not matter. Size S; no risk. **UX.**

### B3. Armour, dodge, crit and block

**How it works**
- **The armour meter** (lib/combat/armour_meter.dart): Defend faces and armour fill
  it (×2, `armourMeterFillScale` :53), capped at half the hero's health. 78 % of armour
  still cuts each blow flat (:58). Heals put 75 % into it (:62), mana 150 % (:66).
- **Dodge** is 5 % +2 per Dex, capped at 30 % (lib/combat/stat_rules.dart:54).
- **Crit** is 5 % +1.5 per Luck, capped at 35 %, ×1.5 (:60).
- **Block**: the warrior 3 % per Perception, capped at 30 %, halves a blow (:82-95).
- Foes do not crit (lib/combat/element_stacks.dart:274).

**Best play**: on a Defend face, keep it when a wind-up is shown (the meter takes the
doubled blow). Put stat points first into the calling's cap stat (Dex for the Inker,
Luck for crit builds), and stop at the cap.

**Evidence**: meter off vs on is +1.5 (Carver), +2.8 (Drawer), +1.5 (Kindler) at
Heat 0, and −0.8/−0.9 for the Inker and Tracker. At Heat 3 it is +1.4/+1.6 for the
Tracker and Inker. Without the meter the hero does slightly *better*: the flat-cut share
(78 %) plus the meter is, for the bot, worth a little less than plain armour.

**Verdict: weak.** It costs reading and gives nothing back.

**Improvements**
1. **Make the meter pay**: raise the flat share from .78 to .85, or let a full meter
   stop the next blow whole. The meter becomes a goal worth filling. Size S; medium
   risk (sweep, careful pins). **Core.**
2. **Teach the wind-up and meter pair**: when a foe winds up, the Defend faces glow.
   Size S; no risk. **UX.**

### B4. Statuses

**How it works** (lib/combat/status_effect.dart:1-186; lib/combat/element_stacks.dart:1-60)
- **Burn** lasts 2 turns.
- **Chill** slows 10 % a stack and freezes at 3 (2 in snow).
- **Shock** stuns at 3 (2 in rain). Bosses resist the stun.

**Best play** (**judgement**): one element per fight to stack toward freeze or stun.
Weather helps: a snow floor wants Ice, a rain floor wants Lightning.

**Evidence**: there is no status-off control in the live rules (their switches are
"on"-only in the sweep). The bot casts by mana, not by stacks.

**Verdict: fair.** Readable, but the bot does not chase stacks and nothing shows the
player that it should.

**Improvement**: a stack counter under each foe ("❄ 2/3"). The player sees one more
Ice spell freezes it. Size S; no risk. **UX.**

### B5. The foes' dice and wind-ups

**How it works**
- Every foe rolls its own die and its face matches its move
  (lib/combat/foe_real_dice.dart:1-88, live :35).
- A **charge** (wind-up) lands next turn at ×2 (`defaultChargeMultiplier`,
  lib/combat/enemy_intent.dart:72) unless broken. A foe hit for a quarter of its health
  that round, stunned, or struck on a weakness loses the blow (:74-76, :130-141).
- Tower foes gain +5 a floor on floors 1-10 and +3 on 11-20
  (lib/data/tower/tower_gentle_start.dart:39-43). One foe blow is capped at 30 % of the
  hero's health on floors 1-10 (:17-23).
- **The bot reads no telegraph** (lib/data/sim_combat.dart:1181).

**Best play** (**judgement**, the bot cannot play it): when a foe winds up, spend the
round on it. A quarter of its health, a stun or its weakness breaks the charge. If it
can't be broken, keep Defend faces for the meter.

**Evidence**: foe dice off vs on is within noise (−1.7 to +1.3): they did not make the
Tower harder, as intended. The wind-up is unmeasured: the bot never targets it on
purpose.

**Verdict: strong for a reading player, invisible to the bot.** This is the fight's
best decision, and the sweeps can't price it.

**Improvements**
1. **Teach the bot to break charges** (target the winding foe when its quarter is in
   reach). Then the sweeps measure what a good player gains, and the Tower can be
   tuned for the reading player. Size M; the pins move. **Core.**
2. **Show the break line**: a mark on the charging foe's health bar at
   "−25 % breaks it". Size S; no risk. **UX.**

### B6. Weather

**How it works**
- A climb has bands of weather; a quarter of climbs stay clear. Since rules 18, a
  weather "spell" lasts 2-3 floors (lib/data/tower/tower_weather.dart:123-151).
- Each sky boosts or cuts elements, and storms come on floors 5/10/15/20
  (:1-30, 236-300). A field anomaly has a 30 % chance (lib/combat/field_anomaly.dart:649).

**Best play** (**judgement**): pick a spell or die card whose element the coming sky
helps. The sky shows on the floor card.

**Evidence**: weather off vs on is within noise. With it on, the bot does slightly better
(+0.1 to +1.0 at Heat 0): the skies help the hero a little more than the foes, and the
bot does not even pick for them.

**Verdict: ignorable as a choice, fine as atmosphere.** It changes the look of a floor,
not how to play it.

**Improvement**: on the reward screen, mark the cards the next floors' sky favours
("☔ +"). The player links weather to building. Size S; no risk. **UX** (data from
**Core**: `towerSkyFor` already gives the next floors).

---

## C. Building the hero

### The batch behind this section

| Calling | live (bot's pick) | refuse every card | random card | prefer gamble | prefer spell | first card | no gear pouch | no pouches at all |
|---|---|---|---|---|---|---|---|---|
| Carver | 10.4 / 2.7 | 0 / 0 | 1.7 / 0.4 | 9.6 / 2.7 | 8.7 / 1.8 | 1.9 / 0.5 | 3.6 / 1.1 | 2.6 / 0.6 |
| Drawer | 22.4 / 10.3 | 0 / 0 | 5.9 / 1.5 | 22.1 / 10.2 | 19.0 / 8.9 | 7.1 / 2.3 | 16.9 / 7.0 | 10.1 / 4.6 |
| Inker | 15.6 / 2.9 | 0 / 0 | 3.1 / 0.6 | 15.2 / 2.8 | 12.9 / 2.9 | 2.5 / 0.3 | 5.2 / 1.1 | 3.6 / 1.1 |
| Kindler | 11.3 / 3.9 | 0 / 0 | 3.6 / 0.8 | 10.8 / 3.6 | **15.4 / 4.8** | 5.4 / 2.1 | 8.9 / 3.2 | 4.7 / 1.2 |
| Tracker | 15.1 / 4.1 | 0 / 0 | 2.1 / 0.7 | 14.9 / 4.0 | 13.0 / 3.4 | 4.7 / 0.8 | 11.2 / 3.2 | 9.7 / 2.4 |

**The bot's picks per climb** (A batch, the average a climb takes):

| | gear | rank-up | skill | stat | spell | oath | bundle | purse | rare | gamble | fuse |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Drawer | 5.7 | 4.0 | 2.5 | 0 | 0.2 | 0.9 | 0.7 | 0.6 | 0.4 | 0.3 | 0.2 |
| Carver | 5.7 | 0.9 | 1.9 | 2.2 | 1.3 | 0.8 | 0.4 | 0.2 | 0.4 | 0.3 | 0 |
| Inker | 5.7 | 1.3 | 1.3 | 2.1 | 1.5 | 0.8 | 0.5 | 0.2 | 0.4 | 0.3 | 0 |
| Kindler | 5.3 | 3.8 | 2.5 | 0 | 0.1 | 0.8 | 0.7 | 0.5 | 0.4 | 0.3 | 0.1 |
| Tracker | 5.3 | 2.1 | 2.5 | 0 | 1.7 | 0.8 | 0.7 | 0.4 | 0.4 | 0.3 | 0 |

### C1. The reward cards (twelve kinds)

**How it works**
- After a won floor a table deals cards (lib/data/tower/tower_tables.dart:1118-1141),
  one of twelve kinds: die, skill, spell, clan oath, rank-up, gear, bundle, purse,
  gamble, stat pick, rare, fuse. (The brief said thirteen; the code has twelve.)
- Loot tables every third floor; Level Up tables on the others.

**Best play**
- **Always take a card.** Refusing every card wins 0 % for all five callings (median
  floor 10-16).
- Pick by calling:
  - the **Drawer and Kindler** take rank-ups (4 a climb), never stat picks;
  - the **Carver and Inker** take stat picks (2 a climb) and spells;
  - **everyone takes the gear upgrade** when it is one.
- A gamble card is a fair pick, not a good one: preferring it costs 0.2-0.8 points.

**Evidence**: refuse 0 %; random 1.7-5.9 %; the bot 10.4-22.4 % (Heat 0). The card
choice is the single largest lever in the Tower, larger than any calling's core.

**Verdict: strong.** It is the game.

**Improvements**
1. **Say which card the calling wants.** Mark the card the calling's playstyle favours
   (from `towerPlaystyle`) with its emblem. New players stop picking at random, which
   costs them two thirds of their wins. Size S; no balance risk. **UX** (rule from
   **Core**: the bot's ranking per calling).
2. **Die cards are missing.** With every unlock, **no die card was dealt in 10,000
   climbs**. The clan's die needs standing 5 (lib/data/tower/tower_pouch.dart:239-240,
   862-866), and the early die needs a hero with one die (`towerEarlyDieOwnedMax`,
   tower_pace.dart:35), which an unlocked hero no longer is. Without unlocks, die cards are dealt (1.8
   a climb), but **the bot takes 1 in 80** (214 of 17,925): it values a new die below
   almost anything. Dice are the Tower's identity, and today they are either absent
   or ignored. Raise the bot's value of a die (and so the guide's advice), then deal
   one on a Level Up table every ~8 floors for unlocked heroes too. Size S/M; medium risk (sweep). **Core.**

### C2. Pouches

**How it works** (lib/data/tower/tower_pouch.dart:1-9, 212-244)
- Three pouches are shown; the one opened deals three cards.
- Clan pouches lean to their clan's skills; a spell is dealt 1 in 3 in magic clans; the
  clan's die is dealt 25 % of the time at standing 5; stat cards are capped at 4 a
  climb.
- Loot pouches: gear, supplies, purse; a gamble on 15 % of tables
  (tower_rules4.dart:43). The gear pouch deals one card fewer (:333).

**Best play**: open the gear pouch until the hero's slots are full (the bot does 76 %
of loot tables). Then open the clan pouch of the clan you are sworn to (half price,
clan die).

**Evidence**: with no pouches at all (rules 6's plain tables), every calling loses
half its wins or more: the Carver 10.4 → 2.6 %, the Inker 15.6 → 3.6 %, the Drawer
22.4 → 10.1 %. Without the gear pouch alone, see C6.

**Verdict: strong.** The pouch is how a build gets a direction: picking a clan's
pouch picks the next three cards.

**Improvement**: show the pouch's odds on a long-press ("2 skills, 1 stat; 25 % die").
The player picks the pouch for a reason. Size S; no risk. **UX.**

### C3. Dice upgrades and fusion

**How it works**
- The smith (from floor 21) hones a face for 20 coins, +10 each further hone
  (lib/data/tower/tower_coin_sink.dart:46-57).
- The fuse card (30 % from floor 6, lib/data/tower/tower_rare_cards.dart:10-14,131-139)
  replaces two skills with their merge.
- Rare rule cards: 12 % of tables, one a climb.

**Best play**: always take the fuse card (the bot does, 92 %). Hone the face you roll
most on the die you keep. Take a rare card when dealt (the bot takes 85 %).

**Evidence**: the bot's picks only (no "off" control at rules 23). **Judgement.**

**Verdict: fair, but too rare to plan around.** The fuse card shows up 0.05 times a
climb (551 in 10,000).

**Improvement**: deal the fuse card whenever the hero holds both halves of a recipe
(once a climb). The merge becomes a goal the player builds toward. Size S; low risk.
**Core.**

### C4. Rank-ups

**How it works**: a rank-up raises a skill one tier, up to 3; each tier is +25 %
(lib/data/tower/tower_rewards.dart:157-187).

**Best play**: rank the skill on the die's most common face; the Drawer and Kindler
should take every rank-up offered (the bot takes 4 a climb).

**Evidence**: part of the card picks (C1); no separate control. **Judgement.**

**Verdict: strong for casters, weak for the Carver and Inker** (0.9 and 1.3 a climb:
the bot prefers stats).

**Improvement**: none needed. The split between callings is a good identity.

### C5. Stat points

**How it works**
- No free picks since rules 2 (tower_run.dart:1984). Level-ups nudge a stat, capped at
  3 a stat and 6 a climb (lib/data/tower/tower_levelup_loot.dart:62-98, 137).
- Stat-pick cards: 15 % of tables (tower_rules4.dart:14-16); one stat card a table
  (tower_pace.dart:48).

**Best play**: physical callings put stats into their cap stat (dodge 30 %, crit
35 %, block 30 %; B3). Casters skip stat cards.

**Verdict: fair.**

**Improvement**: show the cap on the stat card ("Dex: dodge 18 % → 20 %, cap 30 %").
Size S; no risk. **UX.**

### C6. Gear

**How it works**: the gear card's piece is scored by attack + damage + armour
(lib/data/tower/tower_hero.dart:354); the gear choice screen compares it with what is
worn (lib/data/tower/tower_gear_choice.dart:1-60).

**Best play**: take every upgrade (the bot takes 5.3-5.7 a climb, the most common
pick).

**Evidence**: without the gear pouch on loot tables, every calling loses:
- the Carver 10.4 → 3.6 %;
- the Inker 15.6 → 5.2 %;
- the Drawer 22.4 → 16.9 %;
- the Tracker 15.1 → 11.2 %;
- the Kindler 11.3 → 8.9 %.

Gear is the physical callings' main source of power.

**Verdict: strong; for the Carver and Inker, essential.**

**Improvement**: none to the rule. On the gear card, show the change in the hero's
damage or block per turn, not only the item's numbers (UX's v2.10.411 card already
compares). Size S; no risk. **UX.**

### C7. Spells

**How it works**: mana is 4 + Wisdom (lib/combat/spells.dart:38-45), refilled each fight
(tower_hero.dart:596). The bot casts one spell a round
(lib/data/sim_combat/sim_spell_cast.dart:185-190).

**Best play**: the Tracker, Inker and Carver take spells (1.3-1.7 a climb). The Drawer
gets its own from its kit.

**Evidence**: taking the spell card whenever one is dealt:
- **the Kindler gains 4.1 points: 11.3 → 15.4 % at Heat 0, 3.9 → 4.8 % at Heat 3.**
  The bot takes 0.1 spells a climb for it;
- every other calling loses 1.7 to 3.4 points.

**Verdict: strong for the Kindler and under-played; a trap to over-take for the
others.** Why is **judgement**: the Kindler's dice deal little damage, and a spell gives
it a second way to hurt that does not spend a die.

**Improvements**
1. **Teach the bot to take spells for the Kindler** (its card value for spells),
   then re-pin. The sweeps measure the Kindler as it should be played: it moves from
   the weakest calling to the middle. Size S; the pins move. **Core.**
2. **Name it in the Kindler's playstyle** ("spells feed the Watchfire: take them").
   Size S; no risk. **Narrative** (the `towerPlaystyle` text), with **Core**'s number.

---

## D. The climb

### The batch behind this section

| Calling | live | no bargains, no doors | no rare merchants |
|---|---|---|---|
| Carver | 10.4 / 2.7 | 8.5 / 3.1 | 10.7 / 3.2 |
| Drawer | 22.4 / 10.3 | 23.2 / 10.4 | 22.6 / 10.6 |
| Inker | 15.6 / 2.9 | 13.6 / 3.5 | 15.2 / 3.0 |
| Kindler | 11.3 / 3.9 | 9.5 / 4.7 | 11.3 / 3.9 |
| Tracker | 15.1 / 4.1 | 13.9 / 4.9 | 15.2 / 4.1 |

**What the climbs logged** (A batch, 10,000 climbs):

| What | How often | Result |
|---|---|---|
| Ability checks (event "test") | 1.2 a climb | 70 % passed; 7 % fell 1 floor, 3 % fell 2 |
| Shortcuts offered | 1.1 a climb | taken 72 %, won 94 % when taken |
| Parleys offered | 1.1 a climb | talked 51 %; passed 34 % |
| Rivals | 0.33 a climb | fought and won 96 %; outrun 37 % |
| Bargains offered | 2.1 a climb | taken 90 % |
| Store visits | 3.6 a climb | 8.2 coins spent a visit; bought: boon 13,171, potions 12,688, salve 10,783 |
| Coins left when the climb ends | median 17 (33 on a win) | of 55 earned |
| Where climbs die | fights 75 %, bosses 15 %, wardens 10 % | spikes on floors 13, 15, 17, 21 and 30 |

### D1. Doors

**How it works**
- Forks after floors 3, 7, 12, 17, 22 and 27 (lib/data/tower/tower_doors.dart:61).
- Each fork shows three doors: an Event and two of Market, Rest and Elite. The Elite
  door appears from the second fork (:257).
- The doors:
  - Rest heals 30 %, or 15 % at Ash (:78-79).
  - Elite gives +1 loot tier and +2 coins (:88-89).
  - Shrine heals 15 % and lifts a hex; Cache gives 6/9/12 coins
    (lib/data/tower/tower_fresh.dart:44,47).
- The bot (lib/data/tower/tower_bot.dart:905-945) chooses in this order:
  1. Rest when its health is low;
  2. Elite when its health is high;
  3. Market when it has the coins;
  4. a shortcut;
  5. a parley.

**Best play**: Elite whenever health is over about two thirds and no gate is next.
Rest only under a third. Market only with 15 coins or more (a boon).

**Evidence**: doors and bargains off together cost 1.2 to 2.0 points at Heat 0 for four
callings (the Drawer is level). At Heat 3 they are +0.1 to +0.8 without them: the
Elite door's extra fights cost more at Heat 3 than its loot pays.

**Verdict: fair.** A real but small choice.

**Improvement**: at Heat 3 and up, the Elite door gives +2 tiers (not +1). The risky
door keeps its value where the fights are hardest. Size S; low risk (sweep). **Core.**

### D2. Events and checks

**How it works**
- **Rival**: 10 %, from floor 4 with a reason since rules 22.
- **Test**: 20 %, once a climb, DC 10 +1 every 6 floors. A failure drops 1-3 floors.
- **Shortcut**: 15 %, an elite fight that skips 1-3 floors. Losing it ends the run.
- **Parley**: 15 % from floor 2. Skip the floor and forgo the spoils; sworn heroes pass.
  (These are in lib/data/tower/tower_tables.dart:1255-1340.)
- Check chances run 5-95 % (lib/combat/ability_check.dart:116), with a modifier of
  2 + round(2·√stat).

**Best play**
- Take the shortcut above about 60 % health (the bot wins 94 %).
- Try a check in the hero's best stat; refuse a check in a dump stat on floors 20+,
  where a fall costs more.
- Talk at a parley only when sworn or with Charisma: the bot passes 34 %.

**Evidence**: logged above; no "off" control for events alone. Mostly **judgement**.

**Verdict: fair.** Shortcuts are nearly free (94 %), which makes them always-right
rather than a gamble.

**Improvements**
1. **Make the shortcut bite**: its elite gains +1 affix, or the skipped floors' loot
   is lost. It becomes a real risk instead of a free skip. Size S; low risk. **Core.**
2. **Show the check's chance** on the button ("Dex check: 72 %"). Size S; no risk.
   **UX** (the number from `checkChance`, **Core**).

### D3. Bargains

**How it works** (lib/data/tower/tower_fresh.dart:37, 82-101)
- **Tally**: −10 % max health for +1 damage.
- **Cup-Factor** (floor 11+): −10/10/12 % for 8/12/16 coins.
- **Ember**: 6/10/14 coins to heal 30/35/40 %.
- **Croupier**: a potion for +1 Luck.
- **Deaf Smith**: the weakest face −1, the best Attack face +2.
- **Courtier**: +10 % max health, and a hex next floor.

**Best play**: take Tally early (floors 1-5, where max health matters least). Take
Deaf Smith every time. Take Ember only below half health.

**Evidence**: the bot takes 90 %. Doors and bargains off together: see D1.

**Verdict: fair.** Most are close to free, so "take it" is nearly always right.

**Improvement**: one bargain per climb that is clearly double-edged (e.g. "+1 die face
tier, −1 reroll a turn for the climb"). That gives the player a real decision. Size M;
medium risk. **Core.**

### D4. Gambles

**How it works** (lib/data/tower/tower_rules4.dart:43-141)
- A face-down card on 15 % of tables.
- Perception 3 hints whether it is good or bad; Perception 5 tells its kind.
- Loot outcomes: gilded, twin and hoard are good; dud, wound and spill are bad.

**Best play**: take it when the hint says good. With no hint, take it on a loot table
only when no gear upgrade is offered (the bot's rule).

**Evidence**
- Preferring the gamble costs 0.2-0.8 points.
- When the bot took one, 57 % turned out good (1,634 of 2,867); the ones it left were
  44 % good. The hint is worth reading.

**Verdict: fair; with Perception 3, strong.**

**Improvement**: tell players that Perception reads gambles (on the gamble card:
"Perception 3: read it"). Size S; no risk. **UX.**

### D5. Markets and merchants

**How it works**
- Shops on floors 10, 19 and 20 (tower_tables.dart:1229):
  - salve: 4 coins, heals 40 %;
  - two potions: 5 coins;
  - a boon: 15 coins;
  - half price when sworn (:1351-1362).
- The Stranger by the fire; the three rare merchants of rules 23 (skills, dice, relics).

**Best play**: buy the boon first (15), then potions. Never end a climb with coins: they
do not carry over.

**Evidence**
- Rare merchants off vs on is noise. They are flavour as priced.
- **The bot ends climbs with a median of 17 coins (33 on a win)**: a third of what it
  earned, wasted.

**Verdict: fair; the coin pile is a design leak.**

**Improvements**
1. **A last shop before the floor-30 boss** (or let coins buy a heal at the final
   bonfire). Coins left over get a use, and the end of the climb has one more
   decision. Size S; low risk (+1-2 points; sweep). **Core.**
2. **Rare merchants' prices −25 %.** They were built to be found and used; today
   420 rare wares sell in 10,000 climbs. Size S; low risk. **Core.**

### D6. Bonfires and recovery

**How it works**: the bonfire is a look only (lib/screens/tower/tower_bonfire.dart:1-12).
Healing is a 15 % recovery each floor: 25 % on floors 1-3, 5 % at Flame Heat
(tower_tables.dart:12, 511-518, 1800).

**Best play**: nothing to choose; plan heals around the 15 %.

**Verdict: ignorable** (no decision).

**Improvement**: a choice at the bonfire every few floors: rest (+15 % more) **or**
sharpen (+1 to a face for the next floor). That gives the fire a decision. Size M;
medium risk. **Core** (and **UX** for the sheet).

### D7. Coins

**How it works** (lib/data/tower/tower_coins.dart:34-76)
- Earned: 1 × band a floor, 3 × band for a warden, 5 × band for a boss, +1 × band for
  an elite.
- Refusing a card table **pays** 2 coins (tower_tables.dart:1454-1457).
- Spent:
  - reroll the table: 3, then +2;
  - banish a card: 4, at most 5 a climb.
- Coins end with the climb.

**Best play**: spend coins on boons. Banish the card kinds the calling never wants (the
Drawer: stat picks).

**Verdict: fair; see D5's leak.**

### D8. Wardens and bosses

**How it works**
- Wardens on floors 5, 15 and 25 (tower_tables.dart:1041); bosses on 10, 20 and 30:
  Legate, Morrow, Void Sovereign (:1034).
- Short wardens have ×0.8 health (tower_pace.dart:30).
- Upper foes hit +8 % from floor 11 and have +8 % health from floor 21
  (lib/data/tower/tower_floors.dart:91).

**Best play**: arrive at floor 30 with potions and full mana. The Void Sovereign kills
**42 % of the heroes who reach it** (714 deaths against 987 wins).

**Evidence**: deaths spike on floors 13, 15, 17, 21 and 30. Floor 21 is the second
deadliest (681), where the +8 % health starts.

**Verdict: fair.** Floor 30 is a proper final exam. Floor 21 is a step that feels like
a wall.

**Improvement**: spread the upper foes' +8 % health over floors 21-24 (+2 % a floor).
The wall becomes a slope. Size S; low risk. **Core.**

### D9. Grudges and rivals

**How it works**: a rival needs an antagonised clan or 10 kills
(lib/data/tower/tower_grudges.dart:34, 79-125).

**Evidence**: rivals come 0.33 a climb; the bot wins 96 % of rival fights.

**Verdict: weak as a threat, good as story.**

**Improvement**: the rival grows with each meeting (+10 % health and one affix a
meeting). A second or third meeting becomes a fight to fear. Size S; low risk.
**Core** (lines: **Narrative**).

---

## E. Clans and between climbs

### The batch behind this section

| Calling | live (every unlock) | no unlocks | mastery at rank 5 | every clan at rank 5, climb starts sworn | the Green Descent played |
|---|---|---|---|---|---|
| Carver | 10.4 / 2.7 | 0.7 / 0.0 (floor 10) | 10.4 / 2.7 | 9.2 / 1.6 | 21.3 / 9.0 (depth 18) |
| Drawer | 22.4 / 10.3 | 3.7 / 0.9 (floor 16) | 22.4 / 10.3 | 23.2 / 10.9 | 44.4 / 27.3 (depth 22) |
| Inker | 15.6 / 2.9 | 0.7 / 0.1 (floor 11) | 15.5 / 2.9 | 15.6 / 2.8 | 15.4 / 7.1 (depth 16) |
| Kindler | 11.3 / 3.9 | 0.9 / 0.1 (floor 14) | 11.4 / 4.0 | 11.5 / 4.6 | 25.5 / 14.4 (depth 19) |
| Tracker | 15.1 / 4.1 | 0.8 / 0.2 (floor 10) | 15.2 / 4.1 | 14.6 / 3.8 | 12.8 / 4.5 (depth 15) |

**What it says.**
- **The unlocks are the Tower's whole progression.** These are the start dice, start
  gear and clans bought with Marks (tower_tables.dart:1499-1518). Without them, every
  calling wins under 4 % and the median climb ends on floors 10-16.
- **The floor-10 boss (the Legate) ends 23 % of a new player's climbs** (2,285 of
  10,000).
- Mastery and clan rank add **no power**: they are sideways progress. Whether that is right is the user's call (see E2).

### E1. Oaths and clan gifts

**How it works**
- One oath a climb (tower_run.dart:569). It is offered at the first won floor, then on
  35 % of tables (tower_tables.dart:1184), at 6 standing, with a pity oath on floor 15.
- Sworn: the clan's die, half price at its shops, and a pass at its parleys.
- A new player gets no oath until they have won floor 10 once
  (lib/data/tower/tower_discovery.dart:34-80).

**Best play**: swear to a clan whose die suits the calling and whose pouch deals your
cards (casters: rank-up clans; Carver and Inker: stat clans). The bot always takes the
oath card (100 %).

**Evidence**: starting every climb sworn (clan rank max) is level for most callings and
−1.2 / −1.1 for the Carver. A clan die is not always better than the Carver's own.

**Verdict: fair.** The oath is always taken, so its choice is the clan, not whether to
swear.

**Improvement**: show the clan's die and pouch leaning on the oath card. Then the
choice of clan is an informed one. Size S; no risk. **UX.**

### E2. Clan ranks, Marks, unlocks and mastery

**How it works**
- **Clan rank**: favour thresholds 10/30/60/100/160
  (lib/data/tower/tower_clan_rank.dart:34). Rank 2 gives +1 at parleys, rank 3 cheaper
  bargains, rank 4 starts the climb sworn (:37-39).
- **Marks**: 1 a floor, 2 for a warden, 5 for a boss, 15 for the top, ×(1 + 0.25·Heat)
  ×1.25 (tower_tables.dart:1448-1452, 2033-2052). They buy 10 unlocks (210 marks) and
  8 perks, one worn, at 40-70 (tower_coins.dart:413-434).
- **Mastery**: 1 a floor, 2 a warden, 5 a boss, 10 the top, +1 a boss per Heat
  (lib/data/tower/tower_mastery.dart:37-41). Rank 2's sidegrade die is its one rule
  effect (:47).

**Best play** (**judgement**: the bot plays careers only in a separate mode): save for the
Fourth Card perk (70 marks) and wear it: one more card on a table is worth more than
any small bonus, since the card choice is the Tower's largest lever (C1). Before it,
wear Keen Eye (55).

**Evidence**: mastery rank 5 vs none: identical (the sidegrade die is a sidegrade).
Clan rank 5: noise.
- **No unlocks vs all**: 0.7-3.7 % against 10.4-22.4 % at Heat 0. A new hero loses
  about nine tenths of its wins.
- **Marks needed**: 210 for the ten unlocks. At 1 a floor, a new player who dies
  around floor 10 earns about 15 Marks a climb (with the ×1.25), so about 14 climbs
  to buy everything.

**Verdict: the unlocks are strong, probably too strong; mastery and clan rank are
ignorable as power.** The game a new player meets (under 4 %, a wall at floor 10) is
not the one the sweeps tune (every unlock).

**Improvements**
1. **Tune for the new player too**: add a "no unlocks" pin to the sweep guards and
   soften the Legate on a hero's first climbs (×0.85 health until the floor-10 boss
   is beaten once, as discovery already holds back the oath). A new player's first
   climbs reach floor 15 instead of dying at 10. Size S; low risk (it leaves veterans
   alone). **Core.**
2. **Give mastery one small, visible power**: at rank 3, the calling's starter of
   choice from floor 1 instead of its unlock floor. A player who mains a calling feels
   it grow. Size S; low risk. **Core.**
3. **Show what a Mark buys before the climb** (the next unlock and its cost on the
   start screen). Size S; no risk. **UX.**

### E3. Heat

**How it works** (tower_tables.dart:1590-2050)
- **Embers**: foes ×1.022 × 1.03.
- **Smoke**: +2 affixes on wardens and bosses, ×1.03.
- **Flame**: recovery 5 %; elites +0.25 on floors 11-29.
- **Pyre**: ×1.03 from floor 11; no boon or offer on floors 13 and 23; the pity oath
  on 18.
- **Ash**: ×1.18 from floor 11, ×1.05 on floors 1-10; −2 gifts; rivals; rest 15 %.
- The Heat carte after a win at Heat 2+ (lib/data/tower/tower_heat_carte.dart).

**Best play**: climb Heat with the Drawer first. It keeps 46 % of its Heat-0 wins at
Heat 3, the Inker 19 %, the Carver 26 %.

**Evidence**: Heat 0 → 3 cuts wins to:
- Drawer 10.3 % (from 22.4);
- Tracker 4.1 % (from 15.1);
- Kindler 3.9 % (from 11.3);
- Inker 2.9 % (from 15.6);
- Carver 2.7 % (from 10.4).

**Verdict: fair, but steep and uneven.** At Heat 3 four callings out of five win
fewer than 1 climb in 20.

**Improvement**: flatten Flame's recovery cut (5 % → 10 %). Flame is the step where
the non-casters fall off, since they rely on healing between floors. Size S; low risk.
**Core.**

### E4. The Green Descent

**How it works**: 24 depths of nodes (lib/data/tower/descent_map.dart:22-83), open
after the first win; rules 16 at most (lib/data/tower/tower_descent.dart:64). The bot
picks its way with `towerBotWayOf`.

**Evidence**: the same 1,000 seeds, every climb a descent (a "win" is the bottom,
depth 24):
- the Drawer wins 44.4 % (twice its Tower rate), the Kindler 25.5 % and the Carver
  21.3 % (both double too);
- the Inker 15.4 % (level) and the Tracker 12.8 % (lower) do not gain;
- at Heat 3 the gap is 27.3 % (Drawer) against 4.5 % (Tracker).

The descent plays rules 16 at most (tower_descent.dart:64), so it lacks what rules
17-23 tuned per calling.

**Verdict: fair, but uneven.** It is the easier way for three callings and the harder
for the two who strike most.

**Improvements**
1. **Bring the descent to the live rules** (play rules 23 on its map), so one tuning
   serves both. The callings then rank the same in both modes. Size M; medium risk
   (its own pins). **Core.**
2. Or a per-calling scale for the descent, as the Tower's `towerR11ProfessionScale`
   (the Drawer's foes ×1.1, the Tracker's ×0.9). Size S; low risk. **Core.**

---

## The ten improvements to do first

They are ranked by what the player gains for the work, risk counted. Sizes: S = a day
or less, M = a few days. Each is one PR, and each balance change needs a sweep and
re-pins.

| # | Improvement | What the player feels | Size | Balance risk | Who |
|---|---|---|---|---|---|
| 1 | **Say which card the calling wants** (C1): the card the calling's playstyle favours shows its emblem | random picks cost two thirds of the wins; new players stop guessing | S | none | UX (ranking from Core) |
| 2 | **The Kindler takes spells** (C7, A4): the bot values spells for it; the playstyle says so | the weakest calling moves to the middle (11.3 → 15.4 %) | S | the pins move | Core, Narrative (text) |
| 3 | **Tune for the new player** (E2): a "no unlocks" guard; the Legate ×0.85 until first beaten | a first climb reaches floor 15, not a wall at 10 (23 % of new climbs die there) | S | low (veterans untouched) | Core |
| 4 | **Teach Fury fishing** (A1): "+1 Fury per striking face you reroll" on the Reroll button; the bot fishes | the warrior's hidden +6.7 points become visible | S | none (hint); the pins move (bot) | UX, Core |
| 5 | **Edge: keep your good faces** (A3): the Edge bar's hint says the opposite of the Fury bar | no player falls into the Inker's trap (15.6 → 8.8 %) | S | none | UX, Narrative |
| 6 | **Dice back in the rewards** (C1): the bot values a die; one die card every ~8 floors | the Tower's dice grow during a climb again | S/M | medium | Core |
| 7 | **A use for the last coins** (D5): a shop or a paid heal before the floor-30 boss | a third of the coins earned stop vanishing | S | low (+1-2 points) | Core |
| 8 | **Floor 21 as a slope** (D8): +2 % foe health a floor over 21-24, not +8 % at once | the second deadliest floor stops feeling like a wall | S | low | Core |
| 9 | **Read the wind-up** (B5): the bot breaks charges; a "−25 % breaks it" mark on the foe's bar | the fight's best decision becomes visible and measured | M (bot), S (mark) | the pins move | Core, UX |
| 10 | **Make the armour meter pay** (B3): flat share .78 → .85, or a full meter stops a blow | a system that costs reading starts to give something back | S | medium | Core |

Next in line:
- the descent on the live rules (E4);
- Flame's recovery 5 → 10 % (E3);
- the rival who grows (D9);
- the shortcut that bites (D2);
- a choice at the bonfire (D6);
- placement that matters for skills on faces (B2);
- the fuse card when both halves are held (C3);
- mastery's one small power (E2).

## Always right, never right

**Always right** (measured unless marked)
- **Take a card.** Refusing every card wins 0 % for every calling.
- **Open the gear pouch until the slots are full, and take every gear upgrade.**
  Without the gear pouch the Carver falls from 10.4 to 3.6 % and the Inker from 15.6
  to 5.2 %.
- **The Carver rerolls struck faces while short of Fury**: +6.7 points.
- **The Kindler takes spells**: +4.1 points.
- **Take the shortcut above about 60 % health.** The bot wins 94 % of them (judgement
  on the threshold).
- **Take a gamble the Perception hint calls good**: 57 % good when the bot takes one,
  44 % when it leaves one.
- **Spend the coins before floor 30**: they do not carry over (the bot leaves 17).
- **Take the fuse card** (judgement; the bot takes 92 %).

**Never right**
- **Random or first-card picks**: 1.7-7.2 % against 10.4-22.4 %.
- **The Inker fishing for Edge**: below the core switched off.
- **Preferring spells with any calling but the Kindler**: −1.7 to −3.4 points.
- **Refusing a table for its 2 coins**: a card is worth more (refusing every table
  wins 0 %).

**Choices that barely matter** (so they don't need teaching):
- which face a skill sits on;
- the armour meter as the bot plays it;
- weather;
- rare merchants;
- mastery rank;
- starting sworn.

## Rarity study (23 December 2026)

**Question.** Is a rarer skill worth picking over a common one in the Tower?
A forced pick on floors 1–10 gave the commonest skill a lead: 18.0 vs 15.8
(Heat 0), 6.6 vs 5.9 (Heat 3).

**The face limit is not the cause.** In the Tower a skill sits on one face
only, both when the player places it and when the bot does
(`towerApplySkillPlacements`, `simSkillAssignments`). So the rarity limit
(common 3 … epic 1, `dice_faces.dart`) never binds there. Every limit at 1
gives the same climbs as today.

**Rank-ups are not the cause.** Both picks take the same number of rank-ups
per climb (1.91 vs 1.95).

**Two skills are the cause.** The commonest pick takes Radiant Judgment
(common, Light, Stun 1 on every use) and Celestial Ward (uncommon, Light,
hit + heal 4) more often. Without the runs that took them, the gap is gone.
The clean gain, on the same seeds with each skill's extra removed (greedy
bot, every unlock, 1,000 seeds per class), in points of win rate at
Heat 0 / Heat 3:

| Calling | No Stun | Heal 2 | Both |
|---|---|---|---|
| mage | 2.2 / 0.3 | 1.8 / 0.3 | 4.0 / 1.0 |
| ranger | 2.0 / 0.9 | 3.1 / 1.2 | 5.6 / 2.2 |
| cleric | 0.9 / 0.7 | 1.5 / 0.9 | 3.1 / 1.5 |
| rogue | 1.1 / −0.5 | 0.6 / 0.2 | 1.5 / −0.3 |
| warrior | 0.6 / 0.2 | 0.5 / 0.4 | 1.1 / 0.8 |

**Decision.** No trim, and no change to the rarity rules. Each skill alone
is worth 3 points or less, and neither is the best pick for every class.
Raising the epic and legendary numbers (×2.0 / ×1.75) only made the game
easier (+3 to +8 points for every class) without closing the gap.
