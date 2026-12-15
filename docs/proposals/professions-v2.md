# Professions v2: one craft, one way to play the dice

Core's proposal for the user's request of 15 December 2026: *"I need the
profession to be the basic mechanic and the race to complement it ... the power
being drawn by painting, carver ... Mage could be a Drawer."* Proposal only,
nothing built. Names in *italics* are placeholders until Narrative's list
arrives (through the manager).

## The idea in one paragraph

Today every calling plays the round the same way: roll, reroll, confirm, then
the faces resolve. Its stats and skills differ, not its hands. In v2 each
calling gets **one signature rule that changes what you do with the dice
before you confirm**, always the same shape: **a resource you build while
rolling, a choice to spend it early, and a risk if you push too far**. The
race never adds a second system; it bends that risk (the threshold, or what the
backlash costs). The story's thread holds: each calling draws power through a
craft.

## 1. The five signature rules

| Calling (today → *placeholder*) | Signature | On screen (one line) | Replaces |
|---|---|---|---|
| Mage → ***Drawer*** | **Draw.** A die that lands on a Mana face pours its mana into the pool at once, on the roll or any reroll, not at confirm. Spells can be cast mid-round, before you confirm. **Overload**: mana past the pool's top backlashes on the Drawer. | "Mana 7/8: drawn on the roll. Cast now, or roll on, but mind the brim." | Mana arriving only at confirm; `mage_channel` as the way to bank. |
| Warrior → ***Smith*** | **Temper.** Each reroll heats the forge one step; an Attack or Defend face you keep through a reroll is tempered +1 per step. **Crack**: past 3 heat, the next reroll cracks a kept face (it is worth nothing this round). | "Forge 2: kept blades +2. One more and a face may crack." | The flat Shield Bash opener; rerolls being free. |
| Rogue → ***Cutter*** | **Sleight.** Once a round, turn one die to a face next to it on its die (a quiet cut). Two matching faces after a Sleight make a **Pair**: the pair's second face counts double. **Caught**: a second Sleight in the same round is allowed, but the foes see it and strike the Rogue first next round. | "Sleight ready: turn one die. Pair: ×2. Twice and you're seen." | Backstab's fixed weaken; luck as the rogue's only edge. |
| Ranger → ***Carver*** (fletcher) | **Nock.** Instead of resolving an Attack die, set it on the string for the next round: it grows +50 % per round held (up to 2 rounds). **Snap**: held a third round, the string snaps (the die is lost and the Ranger takes its own chip of damage). | "Nocked: 9 → 13 next round. Hold one more, or loose." | Aimed Shot's fixed bonus; the ranger's empty middle game. |
| Cleric → ***Illuminator*** (painter of light) | **Gild.** A Heal face can be laid as gold leaf instead of healing: each leaf adds 1 Grace. Spend Grace at any time in the round: 2 to purge, 3 to shield the party, 4 to Smite. **Glare**: past 5 Grace, the next leaf blinds the Cleric's own next roll (one die rolls blank). | "Grace 3: purge, shield, or keep gilding. Past 5, the light turns." | Prayer as a flat mana skill; Purge competing with Smite for mana. |

Why these five, briefly:
- Each one turns a **dead moment** into a choice. Today a mana face waits for confirm, a reroll is free, a rogue has no handle on luck, a ranger's shot is a one-off, and a cleric's heal at full health is wasted.
- Each has **one number to watch**: pool, heat, sleights, rounds held, grace. It fits on the dice board's one line.
- **The risk is self-inflicted and readable.** The player sees the brim coming. No hidden roll decides it.

## 2. How each race bends it

Each race keeps one temperament across every calling: it moves the threshold,
or changes what the backlash costs. One twist, never a second system.

| Race | Temperament | Drawer (overload) | Smith (crack) | Cutter (caught) | Carver (snap) | Illuminator (glare) |
|---|---|---|---|---|---|---|
| **Human** | *Steady*: one more before it goes wrong | Pool +1 before overload | Cracks at heat 4 | Caught only on a 3rd Sleight | Snaps on the 4th round | Glare past 6 |
| **Elf** | *Keen*: sees it coming, pays in tempo | Overload costs a reroll, not health | A crack costs the next reroll, not the face | Caught: no strike first, but no Sleight next round | Snap: no self-damage, the die is just lost | Glare: blanks a reroll instead of a die |
| **Dwarf** | *Sturdy*: the backlash hits armour | Overload strips armour, not health | A cracked face still blocks half | Caught: the first strike hits armour first | Snap damage goes to armour | Glare halves the next block instead |
| **Orc** | *Brutal*: the backlash feeds the next blow | Overload hurts, but +25 % on the next strike | A crack gives +2 to the next Attack | Caught: strike back for half | Snap: the lost die's value adds to the next shot | Glare: the blank die is a sure Smite instead |
| **Voidkin** | *Volatile*: lower threshold, the spill hits everyone | Pool −1, but overload also hits every foe | Cracks at heat 2, the crack's splinters hit a foe | A second Sleight is free, a third is caught twice | Snaps on the 2nd round held, as a free volley | Glare past 4, and it blinds a foe too |

The voidkin pays most and gets the wildest reward, which fits "volatile". The
human is the gentle default.

## 3. Skill trees: three branches each, built on the signature

Branch names are placeholders. ✚ = an existing skill moving in; ★ = new; ✖ = an existing skill that leaves this calling (it stays in the game for clans, the shop or a merge).

**Drawer (mage)**
- *Well* (bank more, safely): ✚Channel (now: +1 pool) → ★Deep Well (pool +2) → ✚Mana Shield (overload spills into a shield) → ★Brimful (an exact-full pool doubles the next spell).
- *Ink* (cast mid-round): ✚Arcane Missile → ✚Fireball → ★Quick Line (the first spell before confirm costs 1 less) → ✚Chain Lightning → ✚Meteor.
- *Spill* (live on the edge): ★Overdraw (overload backlash −50 %) → ✚Static Charge → ★Flashpoint (overload also deals its excess to the foe) → ✚Stormcaller.
- Leave: ✖Teleport Strike, ✖Adrenaline Surge, ✖Mending Touch, ✖Cauterize Wound (to Aegis-style clan gifts). The Frost branch's two skills fold into *Ink*.

**Smith (warrior)**
- *Anvil* (temper Defend): ✚Bulwark Stance → ★Quench (a cracked face still blocks) → ✚Iron Stance → ✚Stone Resolve.
- *Edge* (temper Attack): ✚Power Strike → ★Hammer Fall (heat 3 = the strike ignores armour) → ✚Guard Break → ✚Execute.
- *Bellows* (manage heat): ★Banked Coals (start a fight at heat 1) → ✚Rallying Shout → ★Cool Hand (one reroll a round adds no heat) → ✚Final Stand.
- Leave: ✖Shield Bash as the opener (stays as a skill), ✖Whirlwind, ✖Warcry (to clans). Stoneward's three skills fold into *Anvil*.

**Cutter (rogue)**
- *Shadow* (Pairs): ✚Backstab (now: a Pair with an Attack ×2.5) → ✚Shadow Step → ✚Precision Thrust → ✚Shadow Clone.
- *Venom* (Sleight onto poison): ✚Poison Blade → ★Slow Hand (a Sleight onto a poison face adds a stack) → ✚Battle Trance → ✚Lucky Strike.
- *Sleight* (more and safer cuts): ★Light Fingers (a 2nd Sleight a round, not caught) → ✚Smoke Bomb (clears Caught) → ✚Quick Pockets → ★Stacked Deck.
- Leave: ✖Improvised Strike, ✖Quick Heal, ✖Second Wind. Gale's two skills fold into *Venom*.

**Carver (ranger)**
- *Draw* (Nock): ✚Aimed Shot (now: a nocked die +25 % more) → ✚Steady Aim → ★Full Draw (held 2 rounds = a sure crit) → ✚Multi Shot (loose every nocked die at once).
- *Snare* (traps from held dice): ✚Trap Set (a nocked Defend becomes a trap) → ✚Camouflage → ★Tripwire → ✚Rain of Arrows.
- *Wild* (companion and range): ✚Beast Bond → ✚Hawk Mark (the marked foe can't dodge a nocked shot) → ★Second String (hold 2 dice) → ✚Windwalker.
- Leave: ✖Precision Thrust, ✖Improvised Strike, ✖Lucky Strike, ✖Rallying Shout, ✖Mending Touch, ✖Second Chance.

**Illuminator (cleric)**
- *Gold* (Grace): ✚Prayer (now: 1 Grace a round) → ✚Purify (purge costs 1 Grace) → ★Leafwork (a gilded Heal also heals 25 %) → ✚Revive Prayer (costs 5 Grace).
- *Dawn* (Smite): ✚Holy Light → ✚Smite → ✚Dawn Lance → ★Burning Gold (a Smite at 5 Grace never misses).
- *Ward* (shield the party): ✚Sanctuary → ✚Lantern Ward → ✚Iron Will → ★Gilded Halo (the party shield takes the first blow of each foe).
- Leave: ✖Inner Fire, ✖Final Stand, ✖Stone Resolve, ✖Quick Heal, ✖Second Chance. Tides' three skills go to the Tide clan.

Each calling keeps 3 branches of 4–5 nodes (13–14 skills), down from 3 core
branches plus 1–2 element branches today. About 14 new skills in all; about
20 leave a calling's tree, none leave the game.

## 4. Balance and cost

**Balance read.** The simulator can't play these rules yet, so these are
estimates, not sweeps. Each signature goes in behind its own switch, off, with
a bot policy, then gets a sweep against the careful 15 % / 5 % targets before
it goes on, as Burn and Chill did.

| Risk | Expected effect | Guard |
|---|---|---|
| Drawer: mid-round casting | The mage's best lever; could jump +3–5 points | Cap: one spell before confirm a round at first |
| Smith: tempered faces | Large for a patient player who rerolls; helps the warrior's floor-10 wall | Heat caps at 3 for +3 at most |
| Cutter: Sleight + Pairs | Turns luck into control; medium | One Sleight a round, Pair only ×2 |
| Carver: Nock | Bursty; a boss can be one-shot by two held dice | +50 % a round, 2 rounds max, one string |
| Illuminator: Grace | Takes the purge pressure off mana (the cleric's lead under proposal A) | Purge 2 Grace, Smite 4; may *lower* the cleric's lead |

The fresh warrior and mage gap (11.4 against 14.9 floors) should narrow: the
Smith gains a reason to reroll, and the Drawer's risk gives its early climbs a
cost.

**Cost to build.** Roughly 5 PRs, one calling each, every one behind its switch:
- **Rules:** `lib/combat/` (a new file per signature), the round's flow in `lib/screens/fight/fight_dice_rules.dart` and `fight_rounds.dart` (hooks before confirm), the simulator's party turn (`sim_fight_party_turn.dart`) and a bot policy per signature.
- **Data:** `skill_trees.json` (5 trees rewritten), about 14 new skills in `skills.json`, `professions.json` (the names only: ids stay).
- **UX:** the one-line meter on the dice board for each signature, and the overload, crack, caught, snap and glare beats. UX-2's queue already plays words like these.
- **Narrative:** the craft names and lore, the 14 new skills' names, and the race temperaments' words.
- **Saves:** no calling id changes, so no save loses its calling. Learned skills that leave a tree stay learned and usable (they just aren't offered in it). A one-time migration refunds the skill points spent on them, so the player can re-spend. The new meters live only inside a fight, so nothing new is saved there. The Tower's run saves (`skillPlaced`, skill cards) keep working: skill ids don't change.

**Suggested order:** Drawer first (the user's own example, and the mage has the
mana plumbing already), then Smith (the warrior's wall), then Illuminator,
Carver, Cutter. Each one ships off, gets swept, and is switched on with the
user's say-so.

## Questions for the user

1. Is the "build, spend early, risk" shape right for all five, or should some callings be safe and steady (say, the Smith with no crack)?
2. Should the race's twist show on the character screen (one line under the race), or only in the fight when the risk triggers?
3. Drop the element branches (Storm, Frost, Dawn, Tides, Gale, Skyhunter, Stoneward) into the three per calling, as above, or keep them as a fourth branch unlocked later?
