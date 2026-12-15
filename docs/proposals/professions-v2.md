# Professions v2: one craft, one way to play the dice

Core's proposal for the user's request of 15 December 2026: *"I need the
profession to be the basic mechanic and the race to complement it ... the power
being drawn by painting, carver ... Mage could be a Drawer."* Proposal only,
nothing built. The names are Narrative's (`docs/proposals/professions-crafts-names.md`
on `claude/narrative-crafts`), pending the user's pick.

## The idea in one paragraph

Today every calling plays the round the same way: roll, reroll, confirm, then
the faces resolve. Its stats and skills differ, not its hands. In v2 each
calling gets **one signature rule that changes what you do with the dice
before you confirm**, always the same shape: **build something while rolling,
choose to spend it early, and pay a self-inflicted price if you push too far**.
The race never adds a second system; it bends that risk, and a people is
**at home** in its own craft. Power is drawn through a craft, as the story already says.

## 1. The five signature rules

| Calling (today → craft) | Signature | On screen (one line) | Replaces |
|---|---|---|---|
| Mage → **Drawer** (drawing) | **Draw.** A die that lands on a Mana face pours its mana into the pool at once, on the roll or any reroll, not at confirm. Spells can be cast mid-round, before you confirm. **Overload**: mana past the pool's top backlashes on the Drawer. | "Mana 7/8: drawn on the roll. Cast now, or roll on, but mind the brim." | Mana arriving only at confirm; Channel as the way to bank. |
| Warrior → **Carver** (carving) | **Cut deep.** Each reroll cuts one step deeper; an Attack or Defend face you keep through a reroll gains +1 per step. **Split**: past 3 steps, the next reroll splits a kept mark (that face is worth nothing this round). | "Cut 2: kept marks +2. One more and a mark may split." | The flat Shield Bash opener; rerolls being free. |
| Rogue → **Inker** (inking) | **Sleight.** Once a round, turn one die to a face next to it on its die. Two matching faces after a Sleight make a **Pair**: the pair's second face counts double. **Caught**: a second Sleight in the same round is allowed, but the foes see it and strike the Inker first next round. | "Sleight ready: turn one die. Pair: ×2. Twice and you're seen." | Backstab's fixed weaken; luck as the rogue's only edge. |
| Ranger → **Painter** (painting) | **Fresh coat.** Instead of resolving an Attack die, leave it on the sigil for the next round: each round adds a coat, +50 % (up to 2 coats). **Run**: a third coat and the paint runs (the die is lost and the Painter takes its own chip of damage). | "Sigil: 9 → 13 next round. One more coat, or loose it." | Aimed Shot's fixed bonus; the ranger's empty middle game. |
| Cleric → **Stitcher** (stitching vows) | **Stitch.** A Heal face can be sewn into a vow instead of healing: each stitch adds 1 Thread. Spend Thread at any time in the round: 2 to purge, 3 to shield the party, 4 to Smite. **Knot**: past 5 Thread, the next stitch knots and blanks one of the Stitcher's own dice next roll. | "Thread 3: purge, shield, or keep sewing. Past 5, it knots." | Prayer as a flat mana skill; Purge competing with Smite for mana. |

Why these five, briefly:
- Each turns a **dead moment** into a choice. Today a mana face waits for confirm, a reroll is free, a rogue has no handle on luck, a ranger's shot is a one-off, and a cleric's heal at full health is wasted.
- Each has **one number to watch** (pool, cut, sleights, coats, thread). It fits on the dice board's one line.
- **The risk is self-inflicted and readable.** The player sees the brim coming. No hidden roll decides it.

## 2. How each people bends it

Two layers, both small.

**At home or borrowed (Narrative's idea, in numbers).** A people *at home* in the
calling's craft gets **one more step before the risk** and **pays half the
backlash**. In every other craft it is *borrowed*: the plain rule.
- Human sews → at home as a **Stitcher**.
- Elf paints → at home as a **Painter**.
- Dwarf cuts → at home as a **Carver**.
- Orc inks → at home as an **Inker**.
- Voidkin has no craft: always borrowed, and its line *frays* (one step less, already in its temperament below).
- Drawing belongs to the burned Open Hand, so no people is at home as a Drawer: a Drawer of any people plays the plain rule.

**Temperament (one per people, the same in every calling).** It moves the
threshold or changes what the backlash costs.

| People | Temperament | Drawer (overload) | Carver (split) | Inker (caught) | Painter (run) | Stitcher (knot) |
|---|---|---|---|---|---|---|
| **Human** (sews) | *Steady*: one more before it goes wrong | Pool +1 before overload | Splits past cut 4 | Caught only on a 3rd Sleight | Runs on the 4th coat | Knots past 6 · **at home**: past 7, half the knot |
| **Elf** (paints) | *Keen*: sees it coming, pays in tempo | Overload costs a reroll, not health | A split costs the next reroll, not the face | Caught: no strike first, but no Sleight next round | The run costs no health, the die is just lost · **at home**: 4th coat, and the lost die comes back next round | A knot blanks a reroll instead of a die |
| **Dwarf** (cuts) | *Sturdy*: the backlash hits armour | Overload strips armour, not health | A split mark still blocks half · **at home**: splits past cut 4, and blocks in full | The first strike hits armour first | The run's chip hits armour | A knot halves the next block instead |
| **Orc** (inks) | *Brutal*: the backlash feeds the next blow | Overload hurts, but +25 % on the next strike | A split gives +2 to the next Attack | Caught: strike back for half · **at home**: caught only on a 3rd Sleight, and strike back in full | The lost die's value adds to the next shot | The blank die becomes a sure Smite instead |
| **Voidkin** (no craft) | *Volatile*: frays one step sooner, the spill hits everyone | Pool −1, but overload also hits every foe | Splits past cut 2, the split's shards hit a foe | A second Sleight is free, a third is caught twice | Runs on the 2nd coat, as a free volley | Knots past 4, and it blanks a foe's die too |

The voidkin pays most and gets the wildest reward, which fits "volatile" and
"fraying". The human is the gentle default. A people at home in its craft is
the safest pick for that calling, which gives each people a natural calling
without locking any.

## 3. Skill trees: three branches each, named in the craft

Branch names are Narrative's. ✚ = an existing skill moving in; ★ = new; ✖ = an existing skill that leaves this calling (it stays in the game for clans, the shop or a merge).

**Drawer (mage)**
- *The Burning Line* (cast mid-round): ✚Arcane Missile → ✚Fireball → ★Quick Line (the first spell before confirm costs 1 less) → ✚Inner Fire → ✚Meteor.
- *The Storm Line* (live on the brim): ✚Static Charge → ★Overdraw (overload backlash −50 %) → ✚Chain Lightning → ★Flashpoint (overload also deals its excess to the foe) → ✚Stormcaller.
- *The Ward Line* (bank more, safely): ✚Channel (now: pool +1) → ★Deep Well (pool +2) → ✚Mana Shield (overload spills into a shield) → ★Brimful (an exact-full pool doubles the next spell).
- Leave: ✖Teleport Strike, ✖Adrenaline Surge, ✖Mending Touch, ✖Cauterize Wound. The Frost skills (Rime Lance, Glacial Ward) fold into *The Storm Line*.

**Carver (warrior)**
- *The Bastion Cut* (deepen Defend): ✚Bulwark Stance → ★Filled Groove (a split mark still blocks) → ✚Iron Stance → ✚Stone Resolve.
- *The Breach Cut* (deepen Attack): ✚Power Strike → ★Through the Grain (cut 3: the strike ignores armour) → ✚Guard Break → ✚Execute.
- *The Command Cut* (manage the cut): ★First Line (start a fight at cut 1) → ✚Rallying Shout → ★Steady Chisel (one reroll a round cuts no deeper) → ✚Final Stand.
- Leave: ✖Shield Bash as the opener (stays as a skill), ✖Whirlwind, ✖Warcry. Stoneward's three skills fold into *The Bastion Cut*.

**Inker (rogue)**
- *Shade-ink* (Pairs): ✚Backstab (now: a Pair with an Attack ×2.5) → ✚Shadow Step → ✚Precision Thrust → ✚Shadow Clone. Gale's two skills fold in here.
- *Gall-ink* (Sleight onto poison): ✚Poison Blade → ★Slow Hand (a Sleight onto a poison face adds a stack) → ✚Battle Trance → ✚Lucky Strike.
- *Sleight-ink* (more and safer turns): ★Light Fingers (a 2nd Sleight a round, not caught) → ✚Smoke Bomb (clears Caught) → ✚Quick Pockets → ★Stacked Deck.
- Leave: ✖Improvised Strike, ✖Quick Heal, ✖Second Wind.

**Painter (ranger)**
- *Eye-paint* (the sigil): ✚Aimed Shot (now: a held die +25 % more) → ✚Steady Aim → ★Full Coat (held 2 rounds = a sure crit) → ✚Multi Shot (loose every held die at once). Skyhunter's Hawk Mark and Rain of Arrows fold in here.
- *Ground-paint* (snares from held dice): ✚Trap Set (a held Defend becomes a trap) → ✚Camouflage → ★Tripwire → ✚Windwalker.
- *Leaf-paint* (what the wild teaches): ✚Beast Bond → ✚Mending Touch → ★Second Sigil (hold 2 dice) → ✚Second Chance.
- Leave: ✖Precision Thrust, ✖Improvised Strike, ✖Lucky Strike, ✖Rallying Shout.

**Stitcher (cleric)**
- *The Red Thread* (Smite): ✚Holy Light → ✚Smite → ✚Dawn Lance → ★Burning Thread (a Smite at 5 Thread never misses).
- *The Prayer Seam* (Thread): ✚Prayer (now: 1 Thread a round) → ✚Purify (purge costs 1 Thread) → ★Mending Stitch (a stitched Heal also heals 25 %) → ✚Revive Prayer (costs 5 Thread). Tides' skills fold in here.
- *The Watch Stitch* (guard the party): ✚Sanctuary → ✚Lantern Ward → ✚Iron Will → ★Vow Cloak (the party shield takes the first blow of each foe).
- Leave: ✖Inner Fire, ✖Final Stand, ✖Stone Resolve, ✖Quick Heal.

Each calling keeps 3 branches of 4–5 nodes (13–14 skills), the element
branches folded in. About 14 new skills in all; about 20 leave a calling's tree,
none leave the game.

## 4. Balance and cost

**Balance read.** The simulator can't play these rules yet, so these are
estimates, not sweeps. Each signature goes in behind its own switch, off, with
a bot policy, then gets a sweep against the careful 15 % / 5 % targets before
it goes on, as Burn and Chill did.

| Risk | Expected effect | Guard |
|---|---|---|
| Drawer: mid-round casting | The mage's best lever; could jump +3–5 points | One spell before confirm a round at first |
| Carver: cut faces | Large for a patient player who rerolls; helps the warrior's floor-10 wall | Cut caps at 3 for +3 at most |
| Inker: Sleight + Pairs | Turns luck into control; medium | One Sleight a round, Pair only ×2 |
| Painter: coats | Bursty; a boss can be one-shot by two held dice | +50 % a round, 2 coats max, one sigil |
| Stitcher: Thread | Takes the purge pressure off mana (the cleric's lead under proposal A) | Purge 2 Thread, Smite 4; may *lower* the cleric's lead |
| At home | A small edge for the matching people | One step and half the backlash only; the sweep checks no people runs ahead |

The fresh warrior and mage gap (11.4 against 14.9 floors) should narrow: the
Carver gains a reason to reroll, and the Drawer's brim gives its early climbs a
cost.

**Cost to build.** Roughly 5 PRs, one calling each, every one behind its switch:
- **Rules:** `lib/combat/` (a new file per signature), the round's flow in `lib/screens/fight/fight_dice_rules.dart` and `fight_rounds.dart` (hooks before confirm), the simulator's party turn and a bot policy per signature.
- **Data:** `skill_trees.json` (5 trees rewritten), about 14 new skills in `skills.json`, the names in `professions.json` (ids stay), and the craft of each people already in `races.json`.
- **UX:** the one-line meter on the dice board for each signature, and the overload, split, caught, run and knot beats. UX-2's queue already plays words like these.
- **Narrative:** the 14 new skills' names, the temperaments' and "at home" lines, and the small lore lines their note lists.
- **Saves:** no calling id changes, so no save loses its calling. Learned skills that leave a tree stay learned and usable (they just aren't offered in it). A one-time migration refunds the skill points spent on them, so the player can re-spend. The new meters live only inside a fight, so nothing new is saved there. The Tower's run saves (`skillPlaced`, skill cards) keep working: skill ids don't change.

**Suggested order:** Drawer first (the user's own example, and the mage has the
mana plumbing already), then Carver (the warrior's wall), then Stitcher,
Painter, Inker. Each one ships off, gets swept, and is switched on with the
user's say-so.

## Questions for the user

1. Is the "build, spend early, risk" shape right for all five, or should some callings be safe and steady (say, the Carver with no split)?
2. "At home" as one more step and half the backlash: enough to feel, or should it be visible on the character screen as a badge ("at home in this craft")?
3. Fold the element branches (Storm, Frost, Dawn, Tides, Gale, Skyhunter, Stoneward) into the three per calling, as above, or keep them as a fourth branch unlocked later?
