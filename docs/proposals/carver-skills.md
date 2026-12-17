# The Carver's skills (the warrior)

For the user's "start warrior next" (17 December 2026, through the manager), done as
the Drawer was (`drawer-skills.md`): one shared core the player feels every round,
five orientations, three common starters, and per orientation 10 standard, 6 high and
3 huge skills. **No number goes live until the simulator says so.** The user's
answers to §7 (all six as recommended) are folded in.

Names are placeholders (Narrative names them). Numbers are starting points, set by
the sweeps.

**What the Drawer taught, and what this keeps from it:**
- **Build on what is live.** `professions-v3.md` §3 gave the Carver a board of
  lasting *marks* (slots that keep their value). That is a second board, a parallel
  system and a new screen. The Carver here is carved from what the warrior already
  has: **Fury** (0 to 5; at 5 the next damaging face is a heavy blow ×2.5), the
  **armour meter**, **block and parry**, the live **face keywords** (Pain, Pierce,
  Cleave, Growth, Steady) and the live statuses (Stun, Weaken). No new status.
- **The core acts as the die lands, on every roll and reroll** (the Drawer's pour).
  A reroll is never only a gamble on the last face: it also feeds the meter.
- **No hold** (the user's rule for the Drawer, kept here): every face carves as it
  lands, so a reroll keeps its risk. No skill cancels a carve.
- **Past the top is overflow**: counted for the round, then lost, unless an
  orientation uses it. Same word and same picture as the Drawer's meter.
- **The orientation is chosen at creation** (the user's pick for the Drawer); the
  skills offered follow it; only the bridges dip into a second one.
- **The core and the starters set the income**, the orientations buy their payoff
  with it. Today's warrior is under the Drawer's targets (§6), so where the income
  lands is the user's choice 6.

---

## 0. The rules every Carver skill obeys

### The core: carve as it lands

- **A striking face carves 1 Fury the moment it lands**, on the roll and on every
  reroll. A striking face is an Attack face, or a Skill face that deals damage
  (Heavy Blow, Shield Bash). A face rerolled away **keeps** its notch.
  *This replaces today's "each hit the hero lands adds 1 Fury".*
- **The face the die ends on strikes at confirm** as today. It carves nothing more
  at confirm (it already carved when it landed).
- **The foes' turn still feeds Fury** as today: a blow that gets through +1, a blow
  the armour meter stops whole +1.
- **The top is 5** (today's `furyMax`). At 5, the next damaging face you confirm is
  the **heavy blow** (×2.5, today's `furyHeavyMultiplier`) and spends all the Fury.
  The ×2.5 applies to whatever damaging face is confirmed, as today (a Slash of 1
  hits as 3); reaching 5 on a reroll and ending on a Guard keeps the bar at 5 for
  the next round. So the play is to reroll until the big face is the last one.
- **The weak-link notches stay at confirm** (Standfast's Defend face, Burning
  Penance's Mana face: QA §1). Only striking faces carve as they land; a Riposte
  with Standfast does not carve on every reroll.
- **Over the edge.** A notch carved while Fury is already at 5 is the round's
  **overflow**: shown as *OVER +N* on the Fury bar, counted for the round, then
  lost. Fury never sits above 5.
- **Fury arts.** Some skills are **arts**, paid in Fury and used between rolls,
  before confirm, the way the Drawer casts. Spending takes you away from the heavy
  blow: that is the Carver's choice every round, *strike big later or act now*.

**What the player does each round.** Roll. A Slash lands: +1 notch. Keep it and
strike, or reroll: the notch stays, and you fish for a better face. At 4 Fury, a
striking face that lands brings the heavy blow; one more striking face on a reroll
is overflow, wasted for most Carvers. So the warrior's rerolls now count for both
the meter and the face. The same tension as the Drawer's "spend before the roll",
read on the bar the warrior already has.

### Income (the Drawer's finding 1)

- One die and three rolls, as today. The starting die is unchanged: Slash 1,
  Slash 1, Heavy Blow, Guard 1, Profession Technique (Shield Bash), Heritage
  Technique. Four of six faces strike, so a round that rerolls twice carves about
  2 notches, against about 1 today. **The heavy blow comes about twice as often.**
- **The income target:** with the recommended choice 6, the core and the starters
  lift the careful warrior to the targets (§6), from 10.4 % to about 15 %; the
  heavy blow coming twice as often is the lift. The levers, in this order: (1) the foe-turn notches
  (drop "stopped whole" first: Bastion gets it back as its own); (2) only Attack
  faces carve, not Skill faces; (3) the top goes from 5 to 6.
- **No art nets Fury** (the Drawer's "no spell nets mana"): no art gives back more
  notches than it costs. QA's guard.

### Counters reset; multipliers cap

| Counter | Kept for | Resets |
|---|---|---|
| Fury | the fight (today's rule) | at the heavy blow, and at the fight's end |
| Overflow | the round | at the round's end |
| The armour meter | the fight (live) | at the fight's end |
| Grown faces (Runesmith) | the fight (the live Growth keyword) | at the fight's end |

| Multiplier | Cap |
|---|---|
| The heavy blow | ×2.5 live. **Every heavy-blow bonus adds to this multiplier**, in one sum, capped at **×3.5** (QA review 1, §4.1): Weighted Head +0.25, Anvil Rhythm +0.5, Rampage +0.2 per overflow notch, Runic Heavy +0.25 per growth, Matriarch's Reckoning +0.25 per clean break. None is flat damage |
| Any "+N per ..." that grows in a fight | its own stated cap, never above +6 |
| Berserk's overflow damage (Red Mist and Frenzy together) | **4 a round** in all, whatever the skills (QA §4.2) |
| Growth on one face | +3 (the live keyword has none: Runesmith's cap) |
| Health a Carver regains in a round from its skills | 3, +1 per 15 max health over 45 (the Drawer's cap) |

### One system for one thing

- **Stun is the live Stun, with one guard for every warrior Stun** (QA review 1,
  §1 and §4.4). It lives in the status code, per foe, and covers today's Shield
  Bash and Rockfall as well as the clean break and Perfect Guard: **a foe is never
  Stunned two turns running**, and **a boss or a foe with phases is never Stunned
  by a warrior**. A Stun the guard refuses becomes the live Weaken, 25 % for one
  turn (the user's answer 5), so a refused Stun is never wasted and never stacks.
  QA's guards.
- **A clean break counts once a round**, even when its Stun is refused.
- **Weaken is the live Weaken** (a percent off the foe's next hits).
- **Pierce, Cleave, Growth, Steady and Pain are the live keywords**, with their live
  numbers (Pain: ×2 for 8 % of max health; Growth +1 per use; Steady +1, can't be
  rerolled; Cleave half to the others; Pierce through a raised guard and an Armored
  hide). A skill that "carves a keyword" puts a live keyword on a face for the fight.
- **The parry is the live parry** (a Defend face set on one foe's blow counts ×1.5
  against it; an outright stop answers with half the parry).
- **The armour meter is the live meter** (filled from armour at the start, raised by
  block, drained first by blows, capped at half max health).
- No bleed, no new mark, no second meter.

### What the player sees before committing

- The **Fury bar** shows each notch pop as its face lands, and *OVER +N* in hot
  pips past the top (UX-2's Drawer meter, reused).
- A **damaging face shows HEAVY** when Fury is at 5 (the heavy blow it will be).
- Each **art chip** shows its cost, the Fury after it, and, in red, *"delays the
  heavy blow"* when it takes a full bar below 5.
- A Stun or a Weaken to come shows on the foe's landed die, as the freeze does.

---

## 1. The three starters (every Carver, from the first fight)

They work with today's starting die and point the player one way each, as the
Drawer's did (up, down, across).

| Starter | Kind | Effect | Points toward |
|---|---|---|---|
| **Set Your Feet** | passive | Once a round, a Defend face raises the armour meter **as it lands** (kept if rerolled away), not at confirm | **Hold**: the meter (Bastion, Riposte) |
| **Blood Price** | trigger | Once a round, when Fury is **1 short of the top**, pay Pain's cost (8 % of max health) to carve the last notch | **Push**: health for Fury (Berserk) |
| **True Edge** | passive | A heavy blow fired in a round with **no overflow** is also a Pierce strike | **Measure**: land the top exactly (Breaker, Runesmith) |

Set Your Feet is the strongest on paper (it is the core's carve, for Defend faces);
it is limited to one face a round so it helps the reroll and not every Guard.

---

## 2. The shared pool

### Shared standard skills (3)

The plainest of each list, a step below an orientation's own (the Drawer's rule).

| Skill | Kind / cost | Effect | Offered by |
|---|---|---|---|
| ◆ **Brace** | art, 2 Fury | +3 to the armour meter now | Bastion, Riposte |
| ◆ **Feint** | art, 1 Fury | The next face to land this round carves 1 more or 1 fewer, your choice | Breaker, Runesmith, Riposte |
| ◆ **Hamstring** | art, 2 Fury | Your next strike this round Weakens its target by 25 % for 1 turn | Berserk, Breaker |

Feint nets at most 0 Fury (pay 1, gain 1), so it obeys "no art nets Fury".

### Shared high skills: the bridges (6)

Each works for a Carver of either side and turns on a **small slice** of the other
engine, only what it needs (the Drawer's rule).

| Bridge | For the first | For the second |
|---|---|---|
| ◆ **Iron Hide** (Bastion, Berserk) | Once a round, a Pain strike's cost comes off the meter first (the live Berserker rule, as a slice) | Once a round, the round's overflow adds 1 a notch to the meter |
| ◆ **Shield Breaker** (Bastion, Breaker) | A Bastion Slam fired as the heavy blow Pierces | A clean break (§3) also adds the Fury it spent to the meter |
| ◆ **Iron Rune** (Bastion, Runesmith) | Your Defend faces grow +1 each use this fight (Growth slice, cap +3) | Once a round, a grown face raises the meter by its growth when it lands |
| ◆ **Counterweight** (Bastion, Riposte) | A blow the meter stops whole answers with 1 damage (the parry's counter, as a slice) | A parry's counter also adds its damage to the meter |
| ◆ **Red Rune** (Berserk, Runesmith) | A Pain strike grows its face +1 (Growth slice) | A grown face may strike as Pain (your choice, as it lands) |
| ◆ **Clean Riposte** (Breaker, Riposte) | A clean break on a foe whose blow you stopped this round also answers with the parry's counter (slice) | An outright stop carves 1 Fury, 2 if Fury ends exactly at 5 |

Every orientation has at least two bridges. Berserk and Breaker meet through the
shared standard Hamstring.

---

## 3. The five orientations

Each has **one meter, one payoff, one way to go wrong**. ★ marks the **first build**
(5 standard, 3 high, 1 huge per orientation, with the starters and bridges); the rest
is built only if the sweep says the orientation needs more choice.

Kinds: **face** (a face put on the die in place of one, as the Tower's face cards
do), **art** (paid in Fury, between rolls), **passive**, **trigger** (once a round
when its condition is met).

### Bastion (the wall: block into damage)

- **Meter:** the armour meter (live). **Payoff:** Bastion Slam (live, damage from
  armour ×1.5, reads the meter) and its kin, which turn the wall into blows.
- **Each round:** keep a Guard or reroll it? With Set Your Feet the first Guard is
  banked as it lands, so the reroll fishes for a second Guard or a Slam face. Spend
  Fury on Brace when a big blow shows on the foe's die; save it when the meter is full.
- **How it goes wrong:** block past the meter's cap (half of max health) is lost
  (Bastion's "over the top"); a heavy foe blow empties the meter and the next Slam is
  weak; little damage until the wall is up. A slow start against a fast foe.
- **Leans on:** `armourMeterCapShare` .5, `armourMeterBlockScale` 1,
  `armourMeterFlatShare` .78, Bastion Slam's `damageFromArmor` 1.5, the "stopped
  whole" Fury.
- **Sub-builds:** *Rampart* (fill and keep), *Ram* (spend the meter as damage),
  *Thorn* (the wall bites back).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Tower Face | S | face (Defend 2, Steady) | A Guard that cannot be rerolled away and is worth 3 | Rampart |
| ★ Bastion Slam | S | face (Skill) | Live: damage from the meter ×1.5 (the meter stays) | Ram |
| ★ Shoulder In | S | art, 2 Fury | Your next strike this round adds a quarter of the meter (max +6) | Ram |
| ★ Overbuilt | S | passive | Block past the meter's cap becomes Fury, 1 notch per 3 (once a round) | Rampart |
| Thornwall | S | face (Skill) | Live: block 2, poisons the one who strikes it | Thorn |
| Shield Rim | S | passive | A blow the meter stops whole answers with 1 (cap 3 a round) | Thorn |
| Bulwark Stance | S | art, 3 Fury | Live skill as an art: the meter can't fall below half of itself this round | Rampart |
| Heavy Plates | S | passive | The meter opens 2 higher each fight | Rampart |
| ★ ◆ Brace | S | shared | (§2) | all |
| Rebound | S | trigger | When the meter is full and a Defend face lands, the next Slam this round is ×2 instead of ×1.5 | Ram |
| ★ Bedrock | H | passive | The meter's cap is three quarters of max health | Rampart |
| ★ Ram | H | art, 4 Fury | Deal the whole meter as damage; the meter falls to half | Ram |
| Barbed Wall | H | passive | Thornwall's poison +1, and Shield Rim answers with 2 | Thorn |
| ★ ◆ Iron Hide · ◆ Iron Rune · ◆ Counterweight · ◆ Shield Breaker | H | shared bridges | (§2) | combos |
| ★ Unbroken | X | passive | Once a fight, a blow that would empty the meter leaves it at 1 and you take nothing | Rampart |
| Avalanche | X | art, 5 Fury (once a fight) | Slam every foe for the meter ×1.5; the meter falls to 0 | Ram |
| Gate Oath | X | passive | Each round you end with the meter full: +1 to every strike next round (max +3) | Rampart |

(Feint is not offered to Bastion: it has no exact goal.)

### Berserk (over the edge: pay with yourself)

- **Meter:** Fury, fed faster by Pain. **Payoff:** overflow, which every other
  Carver loses, becomes damage; the heavy blow comes every round when it runs hot.
- **Each round:** reroll hard: every striking face carves, and past the top each
  notch is overflow that hits. Take Pain strikes for ×2 and their Fury.
- **How it goes wrong:** health. Pain costs 8 % of max health a strike; Berserk's
  own restriction is that **Defend faces carve 1 Fury instead of blocking** (no
  guard, by choice), so the foes' blows come through (each through adds a notch, the
  live rule). It wins fast or dies fast; healing is capped (§0).
- **Leans on:** `painHealthShare` .08, `painDamageMultiplier` 2, `furyMax` 5,
  `furyHeavyMultiplier` 2.5, the live Berserker gift (Pain feeds Fury).
- **Sub-builds:** *Frenzy* (overflow damage), *Bloodletter* (Pain), *Rage* (taking hits).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Red Mist | S | passive | Each overflow notch deals 1 to the foe you strike this round (with Frenzy, 4 a round at most) | Frenzy |
| ★ Savage Face | S | face (Attack 2, Pain) | Live face: ×2, costs 8 % of max health, carves 2 (the Pain notch) | Bloodletter |
| ★ Bloodlust | S | trigger | A blow that gets through carves 2 instead of 1 (once a round) | Rage |
| ★ Reckless | S | art, 1 Fury | Your next strike this round is a Pain strike | Bloodletter |
| Frenzy | S | passive | At 5 Fury, a striking face that lands also hits for 1 at once (with Red Mist, 4 a round at most) | Frenzy |
| Thick Skull | S | passive | The first blow each fight that gets through is halved | Rage |
| Bloodletting | S | passive | Pain strikes +2 damage | Bloodletter |
| War Cry | S | art, 2 Fury | Heal 3 (within the cap); the next blow through carves 2 | Rage |
| ★ ◆ Hamstring | S | shared | (§2) | all |
| Second Wind | S | trigger | Once a fight, at a quarter of max health, carve to 5 | Rage |
| ★ Rampage | H | passive | A heavy blow with overflow this round: +0.2 to its multiplier per overflow notch (within ×3.5) | Frenzy |
| ★ Blood Fury | H | passive | Pain's health cost is paid back 1 per heavy blow (within the cap) | Bloodletter |
| Berserk Rage | H | face (Skill) | Live face: a big strike; this round every Pain strike carves 2 | Rage |
| ★ ◆ Iron Hide · ◆ Red Rune | H | shared bridges | (§2) | combos |
| Bloodied Teeth | H | passive | A blow that gets through from a Weakened foe carves 2 | Rage |
| ★ Undying | X | trigger | Once a fight, a blow that would kill you leaves you at 1 and carves to 5 | Rage |
| Carnage | X | passive | Overflow is kept to the next round (max 3), so the edge never goes cold | Frenzy |
| Red Harvest | X | passive | A heavy blow that kills heals 4 (within the cap) | Bloodletter |

### Breaker (the clean break: land the top exactly)

- **Meter:** Fury, read **exactly**. **Payoff:** a **clean break**: a heavy blow
  fired in a round where Fury reached 5 with **no overflow** Stuns its target (the
  live Stun; never two turns running; a boss is Weakened instead, §0).
- **Each round:** count. At 3 Fury, a reroll that lands a striking face puts you at 4;
  at 4, one more is perfect and a second is overflow, which spoils the break. Spend
  Fury on an art to step back from the edge, or Feint the next carve to fit.
- **How it goes wrong:** overflow. One carve too many and the heavy blow is a plain
  heavy blow: no Stun, and the round's measure is lost. The Breaker's Rime.
- **Leans on:** `furyMax` 5, the live Stun (one turn), the live Weaken (25 %),
  Pierce, and the new "never Stunned two turns running" guard.
- **Sub-builds:** *Clean* (Stun), *Sunder* (Pierce, armour), *Sledge* (one bigger blow).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Measured Stroke | S | passive | Before each reroll the Fury bar shows the chance it carves (striking faces out of all), and whether that would spoil the break | Clean |
| ★ Shield Bash | S | face (Skill) | Live: strike and Stun 1 turn; carves 1 | Clean |
| ★ Sunder | S | passive | A clean break also Pierces, and strips a foe's raised guard | Sunder |
| ★ Sledge Face | S | face (Attack 3) | Carves 2 as it lands: a big step toward the top, or a big overflow | Sledge |
| Step Back | S | art, 1 Fury | The cost is the effect: from 5 back to 4, so the next carve lands the top again (no overflow) | Clean |
| Weighted Head | S | passive | A clean break's heavy blow +0.25 to its multiplier (within ×3.5) | Sledge |
| Quarry Break | S | face (Skill) | Live: a strike that Pierces | Sunder |
| Crack the Shell | S | passive | A Stunned foe takes +2 from your strikes; a foe Weakened by a refused Stun takes nothing extra | Clean |
| ★ ◆ Feint · ◆ Hamstring | S | shared | (§2) | all |
| ★ Perfect Fracture | H | passive | A clean break leaves you at 1 Fury, not 0 | Clean |
| ★ Rockfall | H | face (Skill) | Live: damage and Stun (counts as a heavy blow at 5) | Sledge |
| Shatterpoint | H | passive | The live Shatter for physical blows: a clean break on a Frozen foe is a sure critical | Sledge |
| ★ ◆ Shield Breaker · ◆ Clean Riposte | H | shared bridges | (§2) | combos |
| Anvil Rhythm | H | passive | Two clean breaks in a row: the second +0.5 to its multiplier (within ×3.5) | Clean |
| ★ Execute | X | face (Skill) | Live: a brutal blow; as a clean break on a foe below a third of its health, it kills. **Not a boss or a foe with phases**: on them it is a plain heavy blow | Sledge |
| Earthshaker | X | art, 5 Fury (once a fight) | A clean break that hits every foe (Cleave at full share) | Sunder |
| Matriarch's Reckoning | X | passive | Each clean break this fight: +0.25 to the next one's multiplier (within ×3.5) | Clean |

### Runesmith (carve the die itself)

- **Meter:** the die's faces, grown through the fight (the live **Growth** keyword).
  **Payoff:** a die whose faces are worth more each round, and runes (live keywords)
  carved onto them for the fight.
- **Each round:** each heavy blow **carves a rune** on the face that dealt it: +1
  Growth (cap +3 a face). Reroll to land the grown face; Steady locks it in. The board
  that grows through the fight from `professions-v3.md`'s marks, on the die itself.
- **How it goes wrong:** slow. Runes reset with the fight, so a short fight pays
  nothing; a reroll that misses the grown face wastes it; overflow carves no rune.
- **Leans on:** `growthStep` 1, the Growth cap +3 (§0), `steadyBonus` 1, the Hammersmith's
  inscriptions (live keywords on faces), `furyMax` 5.
- **Sub-builds:** *Whetted* (grow one face high), *Inscribed* (keywords), *Even Hand*
  (grow all faces a little).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ First Rune | S | passive | The heavy blow's face grows +1 for the fight (the orientation's own) | all |
| ★ Etch | S | art, 2 Fury | The face showing now grows +1 for the fight | Even Hand |
| ★ Steady Rune | S | art, 2 Fury | The face showing now becomes Steady for the fight | Whetted |
| ★ Pierce Rune | S | art, 3 Fury | The face showing now gains Pierce for the fight | Inscribed |
| Cleave Rune | S | art, 3 Fury | The face showing now gains Cleave for the fight | Inscribed |
| Read the Grain | S | passive | You see which face a reroll is likeliest to land (the weights) | Whetted |
| Even Hand | S | passive | A rune on a face also grows the face opposite it +1 (cap shared) | Even Hand |
| Whetstone Face | S | face (Attack 1, Growth) | Live keyword: grows +1 each use | Whetted |
| ★ ◆ Feint | S | shared | (§2) | all |
| Old Grooves | S | trigger | Once a fight, a face grown to +3 carves 2 as it lands | Whetted |
| ★ Deep Cut | H | passive | The Growth cap is +4 on one face of your choice | Whetted |
| ★ Runic Heavy | H | passive | A heavy blow from a grown face: +0.25 to its multiplier per growth (within ×3.5) | Whetted |
| Living Steel | H | passive | Each rune also gives the face +1 when it is a Defend face | Even Hand |
| ★ ◆ Iron Rune · ◆ Red Rune | H | shared bridges | (§2) | combos |
| Masterwork | H | art, 4 Fury | Copy one face's runes onto another | Inscribed |
| ★ Signature | X | passive | Your best-grown face counts twice on the die (two faces) for the fight | Whetted |
| Runeblade | X | passive | Every face starts each fight at +1 | Even Hand |
| Living Rune | X | art, 5 Fury (once a fight) | The face showing gains every keyword it can hold for the fight | Inscribed |

### Riposte (read the foe and answer it)

The professions-v3 *Warlord* raised a party's dice; the Tower hero climbs alone, so
the fifth Carver answers foes instead (the Drawer's solo rule, finding 10).

- **Meter:** Fury, fed by **parries** (live: a Defend face set on one foe's blow,
  ×1.5 against it; an outright stop answers with half the parry). **Payoff:**
  counters that grow into heavy blows.
- **Each round:** read the foes' dice; set the Defend face on the blow that matters.
  An outright stop carves Fury and answers; at 5, the answer is the heavy blow.
- **How it goes wrong:** a parry set on a foe who does not strike is wasted (live),
  and the guard is not raised either; against foes whose dice are hidden (a "?" by
  Perception) the read is a guess.
- **Leans on:** `_parryMultiplier` 1.5, `_parryCounterShare` .5, Perception's read of
  the foe's die, the meter's flat cut .78.
- **Sub-builds:** *Duelist* (one foe, big counters), *Warden* (stop many small blows),
  *Reader* (see the foes' dice).

| Skill | Tier | Kind / cost | Effect | Serves |
|---|---|---|---|---|
| ★ Answer | S | passive | An outright stop carves 1 Fury; at 5 Fury, its counter is the heavy blow | Duelist |
| ★ Parry Face | S | face (Defend 2) | A Defend face that parries at ×2 instead of ×1.5 | Duelist |
| ★ Hold the Line | S | passive | A wasted parry still raises your guard by its block | Warden |
| ★ Measure Them | S | art, 2 Fury | See a hidden foe's die ("?") this round, so the parry is set on a read, not a guess | Reader |
| Second Parry | S | art, 3 Fury | Your Defend face parries a second foe's blow as well, at ×1 | Warden |
| Read the Feet | S | passive | +2 Perception against a foe's die | all |
| Bind | S | passive | A foe whose blow you stopped outright is Weakened 25 % next turn | Duelist |
| Low Guard | S | passive | Blows of 2 or less are stopped whole by any parry | Warden |
| ★ ◆ Brace · ◆ Feint | S | shared | (§2) | all |
| ★ Lunge | H | passive | Counters Pierce | Duelist |
| ★ Riposte Chain | H | passive | Each outright stop in a row this fight: +1 to its counter (max +4) | Duelist |
| Iron Wall | H | passive | Your parry applies to every foe's blow at ×1 (and the chosen one at ×1.5) | Warden |
| ★ ◆ Counterweight · ◆ Clean Riposte | H | shared bridges | (§2) | combos |
| Provoke | H | art, 3 Fury | The foe you parried strikes you next turn with its weakest move | Reader |
| ★ Perfect Guard | X | trigger | Once a fight, an outright stop also Stuns (the live Stun; the guard of §0) | Duelist |
| Bladestorm | X | passive | Every outright stop this fight: +1 to every counter (max +3) | Warden |
| Last Watch | X | passive | Below half health, every parry counts ×2 | Warden |

---

## 4. Where they fit in the game's offers

As the Drawer (`drawer-skills.md` §4): starters known from the start; standard from
the first band and level-ups; high from floors 11 to 19 and a warden's table; huge
from floors 21 to 29, a boss's table or a clan's oath, at most one a climb. The
first build (★) is 5 S, 3 H and 1 X per orientation, shared included: about 40
distinct skills with the starters. Today's warrior skills that fit are **reused, not
duplicated**: Shield Bash, Bastion Slam, Thornwall, Bulwark Stance, Quarry Break,
Rockfall, Execute, Berserk Rage, Savage Cleave (the Savage Face), Last Watch Stand,
Gate Oath and the Matriarch's Reckoning keep their ids and get the Carver's wording.

**The clans' warrior gifts** (`specialisations.json`) all still read: Berserker (Pain
feeds Fury) fits Berserk; Briar Guard (blows the block stops feed Fury and bite back)
fits Bastion; Standfast (a Defend face adds 1 Fury) fits Riposte; Lantern Vanguard
(the heavy blow burns and Pierces) fits Breaker; Burning Penance (a Mana face adds 1
Fury) stays as is. None is rewritten in this proposal.

---

## 5. Which orientation to build first (the trial kit)

**Bastion, first.** Rime went first because it tested the Drawer's core (an exact
pour) with a live status. For the warrior:
- **It is the warrior the user plays today** (the calling's tag is *Bulwark*: "soaks
  hits, stuns with the shield"). The rework changes the round, not the hero's
  identity.
- **Every piece is live already:** the meter, its cap, Bastion Slam, Thornwall,
  Bulwark Stance, the "stopped whole" Fury. The simulator plays them all. So the
  trial measures the **core** (carving on landing) and Set Your Feet, with little
  new code: the trial kit is mostly re-wired live skills.
- **Its risk is visible and gentle** (block lost past the cap), so a first hand test
  reads clearly.

**Breaker** is the other good first pick: it tests the core's *top* the way Rime tested
the pool's, and it is the most new to play. It needs the new Stun guard first, and
the Stun's strength is the sweep's biggest unknown (a Stun-lock loop is the obvious
risk). It is a good second.

The trial kit follows the floor, as Rime's did: Tower Face and Shoulder In on floor 2,
Bastion Slam 3, Brace 5, Overbuilt 8; Bedrock 12, Ram 16; Unbroken 22.

---

## 6. Balance targets and how they are measured

The Drawer's targets, on the same seeds (QA's seeds 2001 to 3500; `drawer-sweeps.md`):

| Who | Target |
|---|---|
| The careful player, each orientation | about 15 % at Heat 0, 5 % at Heat 3 (±3) |
| Orientations against each other | none above 1.5× another |
| The Carver against today's warrior | up to the targets above (choice 6); today's warrior is under them |
| The fresh warrior (no unlock) | floor 14 to 15 |

**Today's warrior** on those seeds (this proposal's baseline, v2.10.354):

| Today's warrior | Heat 0 | Heat 3 |
|---|---|---|
| Careful, greedy cards (1,500 climbs) | 10.4 % won, floor 22.0 | 2.9 % won, floor 17.9 |
| Careful, spell cards | 9.9 %, floor 21.9 | 2.4 %, floor 17.7 |
| Fresh (no unlock, 1,000 climbs) | 0.2 %, floor 11.3 | — |

(Today's mage on the same seeds, before the Drawer: 15.9 % / 6.7 % careful, fresh
floor about 16.) **The warrior sits about 5 points and 3 floors under the targets.**
So "close to today's warrior" and "15 % / 5 %, floor 14 to 15" cannot both hold:
choice 6 in §7.

In order, as for the Drawer: (a) the core alone (and its levers, §0); (b) the core
and the three starters; (c) the trial orientation's kit by floor; (d) the others.
The sweep's simulated warrior rerolls for notches the way the fishing Drawer did
(a "fish" policy), and its arts are used after the die lands (the Drawer's
cast-after lesson).

---

## 6b. Revision 1: QA's review 1 (`docs/qa/carver-review-1.md`)

**The base (approved by the manager):** the core without the Fury for a blow the
meter stops whole (lever 1), and the three starters: careful 17.7 % / 4.4 %, fresh
floor 13.7 (QA's seeds; `docs/simulation/carver-sweeps.md` when the sweep PR lands).
Bastion gets the "stopped whole" notch back as its own (Overbuilt's family).

**Must-fixes, folded in above:** (1) every heavy-blow bonus adds to one multiplier
capped at ×3.5; (2) Berserk's overflow damage is 4 a round in all; (3) one Stun guard
per foe for every warrior Stun, today's Shield Bash and Rockfall included, a refused
Stun Weakens 25 %, and Crack the Shell does nothing on it; (4) Execute spares bosses
and phased foes; (5) Iron Hide and Iron Rune are once a round.

**QA's asks:**
- **The fishing policy** (`simCarverFish`, sweep switch `fish`): a striking face that
  has carved is rerolled while one more notch could not reach the top; a Guard is
  kept; at the top the bot stops and confirms. `fishall` rerolls every face while
  Fury is under the top. The careful Carver is the better of greedy, spell and the
  fishing player (fishing won every cell).
- **The count policy, for the Breaker** (built with it): stop rerolling as soon as
  Fury is at the top and the face strikes; at 4, reroll only a face that does not
  strike; never carve into overflow on purpose.
- **A kit switch** (`kit`, as Rime's): the trial kit follows the Tower floor;
  `kit=all` hands the whole first build from floor 1 (an ablation).
- **Standfast and Burning Penance:** their notch stays at confirm (above).
- **The heavy blow on a weak face:** ×2.5 on whatever damaging face is confirmed, as
  today.

## 7. Choices for the user

**Answered (17 December 2026, through the manager): all six as recommended.**
Every striking face carves 1 Fury as it lands, rerolls included; Fury arts, spent as
well as stored; **Bastion** is the first trial kit; **Riposte** replaces the Warlord;
a boss hit by Breaker's Stun is Weakened 25 % instead; the Carver is lifted to the
targets (careful about 15 % / 5 %, fresh floor 14 to 15). The order of work is the
Drawer's: sweeps of the core alone, the core and the starters, then the Bastion kit
by floor; then the code, behind `carverCoreLive = false`.

The questions as they were put:

1. **The core's carve.** (a) **Every striking face carves 1 as it lands** (Attack
   and damaging Skill faces) *(recommended)*; (b) Attack faces only; (c) every face,
   Defend included (one notch for anything).
2. **Fury arts** (skills paid in Fury between rolls). (a) **Yes: Fury is spent as
   well as stored** *(recommended: it is the warrior's round decision)*; (b) No:
   faces and passives only, Fury is only the heavy blow.
3. **The first orientation to build.** (a) **Bastion** *(recommended)*; (b) Breaker;
   (c) Berserk.
4. **The fifth orientation, for a solo climb.** (a) **Riposte**: parry and answer
   *(recommended)*; (b) a Reaver: Cleave and many foes; (c) keep the Warlord for
   when companions fight beside the hero.
5. **A boss and the Breaker's Stun.** (a) **A boss is Weakened 25 % instead**
   *(recommended)*; (b) a boss can be Stunned once a fight; (c) a boss is never
   affected.
6. **Where the Carver's income lands.** Today's careful warrior wins 10.4 % at
   Heat 0 (fresh floor 11.3), under the Drawer's targets. (a) **Lift it to the
   targets: about 15 % / 5 %, fresh floor 14 to 15** *(recommended: the callings
   then match)*; (b) stay within a few points of today's warrior; (c) halfway.
