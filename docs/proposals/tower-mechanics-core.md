# The Tower, mechanic by mechanic: how to play it, what to improve (Core)

The manager's brief of 22 December 2026, for the user: a playthrough of each Tower
mechanic on main at **v2.10.411 (rules 23)**: how it works, the best way to play it,
the evidence, a verdict and improvements. **A report only.** Nothing here changes a
rule, a number or a line of code on main; the user picks. QA plays the same mechanics
by hand on the real screens, separately.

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
  armour meter, the foes' dice, skill-on-face and basic skills) were added on branch
  `claude/core` only, in the test file. Nothing in `lib/` changed.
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
- Stop rerolling at 4 and let the heavy blow land on your best face.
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

**Improvements**
1. **Kindle 1 → 2 on a Heal face** (Mana stays 1). The fire becomes a real shield and a
   visible threat; the earlier sweep said 2 on every face ran hot, so only half of it.
   Size S; risk medium (sweep). **Core.**
2. **Show the fire's burn before the round ends**: "the fire will burn for N". The
   player sees why to keep healing. Size S; no risk. **UX.**
3. **A Kindler fishing bot** (reroll a non-kindling face while the fire is low), to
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
- Read the Trail. **At 4 Aim, stop rerolling if the next face strikes**: it would
  scatter.
- Fire the Called Shot at the foe with the most armour (it pierces).
- Keep Patience for the boss.
- The stop-at-4 rule is **judgement**: the sweep's Tracker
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
2. **Make Patience once a floor** instead of once a fight. Long boss fights stop
   ending in a scatter the player could not avoid. Size S; risk small (sweep).
   **Core.**

### Section A in one line each

- **Carver**: fish for Fury. Strong when played that way, invisible when not. Teach it.
- **Drawer**: strongest calling; cast before the die. Maybe trim.
- **Inker**: never fish. The bar should say so.
- **Kindler**: weakest core; let the Heal face kindle more.
- **Tracker**: read the Trail at 4 Aim; carry the scatter warning to the Reroll button.

*(Sections B to E follow.)*
