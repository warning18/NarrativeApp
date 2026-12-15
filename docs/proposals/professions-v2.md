# Professions v2: one craft, one way to play the dice

Core's proposal for the user's request of 15 December 2026: *"I need the
profession to be the basic mechanic and the race to complement it ... the power
being drawn by painting, carver ... Mage could be a Drawer."* Second pass, after
the user's *"There can be big differences ... over-mana or under-mana may add
cool mechanisms the user needs to think about. Be more creative for each one,
and their specs for each race."* Proposal only, nothing built. The names are
Narrative's (`docs/proposals/professions-crafts-names.md`), pending the user's pick.

## Decided so far (the user, 15 December 2026)

- **All five keep a gauge with states**: "mechanisms are more important"; none stays simple.
- **Shown at character creation**: a quick explanation of how the profession plays (its gauge and states in a few lines) and the race's twist for that profession, not just a badge.
- **Names**: Drawer, Carver, Inker (FR « Encreur »), Stitcher, Painter, with Narrative's branch names.
- Still open: the voidkin row, the build order, the element branches.

## The idea

Each calling plays the dice its own way, around **one gauge with a sweet spot
and states on both sides of it**. Low is not just "weak", and high is not just
"too much": every state does something the player can use, at a price. The
player steers the gauge through the round instead of avoiding a limit. The
people bends the gauge in its own way (25 specs below). A people **at home** in
its own craft gets the strongest spec in that column; the **voidkin**, who have
no craft, the strangest.

Each state is marked with its balance **risk** in one word (low, medium, high,
wild) and the **sim switch** that would let the simulator turn it on alone.
Balance itself comes later, as the user asked.

---

## 1. Drawer (mage): the pool

Casting stays easy: a die landing on a Mana face pours its mana into the pool at
once, on the roll or any reroll, and spells can be cast mid-round, before
confirming. What changes is that **the pool's level itself does something**.
Dry, the Drawer can draw from life and cast wild. At the exact brim the line is
perfect. Past it, the overflow is a resource the player must aim before the
round ends, or it burns them.

| State | When | Upside | Cost | Risk | Sim switch |
|---|---|---|---|---|---|
| **Dry** | pool 0–1 | Pay a spell with life (2 health a mana). A spell cast dry is **wild**: +50 % power | Wild: its target is random among the foes, and its element shifts one step | high | `drawerDryOn` |
| **Steady** | 2 to one below full | Plain casting | None | low | — |
| **Brim** | exactly full | **Perfect line**: the next spell costs nothing and lands a sure crit | Hitting it exactly means stopping a reroll early | medium | `drawerBrimOn` |
| **Overflow** | past full | Each point over is **spill**, aimed before confirm: 2 damage to a foe, or turn one of your faces to Mana for the next roll, or blank a foe's next intent die | Spill not aimed by confirm backlashes: 1 health a point | wild | `drawerSpillOn` |

## 2. Carver (warrior): the cut

Each reroll cuts the kept marks one step deeper (+1 to each Attack or Defend
face kept through it). So the Carver chooses between not rerolling at all, a
clean stroke that rewards confidence, and cutting deep. Exactly three steps on a
blade goes through the grain. Past that the marks split, which scatters damage
but can break the blade.

| State | When | Upside | Cost | Risk | Sim switch |
|---|---|---|---|---|---|
| **Clean stroke** | confirm with no reroll | Each Defend +1 block; the first Attack can't be dodged | No cut bonus | low | `carverCleanOn` |
| **Deep** | cut 1–2 | Kept marks +1 a step | Rerolls spent | low | `carverCutOn` |
| **Through** | cut exactly 3, an Attack kept | The strike ignores armour | A 4th reroll throws it away | medium | `carverThroughOn` |
| **Split** | cut 4 | A split mark's value is scattered: 1 damage to every foe a point | That face is worth nothing itself | high | `carverSplitOn` |
| **Broken** | cut 5 | The scatter doubles | The blade breaks: one die fewer next round | wild | `carverSplitOn` |

## 3. Inker (rogue): the ink showing

Once a round the Inker may **Sleight**: turn one die to a face next to it on its
die. Matching faces after a Sleight make a **Pair** (the second counts double).
The gauge is how much ink is showing. Keeping it hidden builds a crit edge.
Showing it once is the plain Pair game. Showing it twice draws the foes onto
the Inker, which can be a tactic. A third Sleight smears the ink into a gamble.

| State | When | Upside | Cost | Risk | Sim switch |
|---|---|---|---|---|---|
| **Hidden** | no Sleight this round | +10 % crit a hidden round, up to +30 % (spent on the next crit) | No Pair this round | medium | `inkerHiddenOn` |
| **Sleight** | 1 Sleight | Pairs ×2 | None | low | `inkerSleightOn` |
| **Shown** | 2 Sleights | Triples ×3; and the Inker **draws the foes**: they strike the Inker first, sparing the party (a taunt to use) | The foes strike the Inker first | high | `inkerShownOn` |
| **Smeared** | 3 Sleights | Every die rerolls at once; three matching = **Full sleeve**: ×3 and stun the foe | Every kept die is lost to the reroll | wild | `inkerSmearOn` |

## 4. Painter (ranger): the coats

Instead of resolving an Attack die, the Painter leaves it on a **sigil** for the
next round, adding a coat (+50 % a round). Holding nothing has its own edge: a
light, quick hand. A sigil held two rounds sets into a sure crit. On the third
round the paint runs, unless the Painter spends another die to fix it. A fixed
sigil marks a foe for the rest of the fight.

| State | When | Upside | Cost | Risk | Sim switch |
|---|---|---|---|---|---|
| **Bare** | no sigil held | One extra reroll a round (a quick sketch) | No coat | low | `painterBareOn` |
| **Wet** | 1 coat | +50 % on loosing | The die is idle this round | medium | `painterCoatOn` |
| **Set** | 2 coats | +100 % and a sure crit | Two rounds idle | high | `painterCoatOn` |
| **Run or fix** | a 3rd round | **Fix**: spend a second die to set the sigil on a foe: it takes +25 % from every hit for the fight | **Run** (not fixed): the die is lost and the Painter takes its own chip | medium | `painterFixOn` |

## 5. Stitcher (cleric): the thread

A Heal face can be stitched into a vow instead of healing, adding 1 Thread.
Thread is spent at any time in the round: 2 to purge, 3 to shield the party, 4
to Smite. With no Thread, the Stitcher's hands are open and heal more. Exactly
five is a vow kept, which refuses a death. Past five the thread knots, and a
knot can be cut on purpose for a burst.

| State | When | Upside | Cost | Risk | Sim switch |
|---|---|---|---|---|---|
| **Open hand** | Thread 0 | Heal faces heal +25 % | Nothing banked | low | `stitcherOpenOn` |
| **Sewn** | Thread 1–4 | Spend: purge 2, shield 3, Smite 4 | Heals not healed now | medium | `stitcherThreadOn` |
| **Vow kept** | exactly 5, held to the round's end | The party's next death this fight is refused (back at 1 health), once | Five heals banked, not healed | high | `stitcherVowOn` |
| **Knot** | 6 or more | **Cut the knot** (any time): Thread × 2 damage to every foe, Thread back to 0 | Until cut, each knot blanks one of the Stitcher's own dice next roll | wild | `stitcherKnotOn` |

---

## 6. The 25 race specs

Each cell is one twist on that calling's gauge: a state changed, a state added,
or a different way to reach one. Bold marks a people **at home** in its craft
(the strongest spec in its column). The voidkin, with no craft, borrow every one
and get the strangest. Each cell's risk word follows it.

| | Drawer | Carver | Inker | Painter | Stitcher |
|---|---|---|---|---|---|
| **Human** (sews) | *Banner line*: spill can be aimed at an ally as mana for them. (medium) | *Banner cut*: a Clean stroke also shields the ally next to you. (low) | *Sewn sleeve*: a Sleight may turn an ally's die instead of yours. (medium) | *Banner sigil*: a Set sigil can be handed to an ally's die. (medium) | **At home. Banner vow**: Vow kept covers the whole party (each refused once); the knot comes past 7, and cutting it also heals the party Thread × 1. (high) |
| **Elf** (paints) | *Fine line*: the Brim is two wide (full, or one below, counts as exact). (medium) | *Painted grooves*: splitting costs nothing, but cuts fade: −1 a round you don't reroll. (medium) | *Brushed ink*: a Sleight may turn a die two faces away. (medium) | **At home. Last coat**: up to 3 coats before running (+150 %); a fixed sigil makes its foe take +40 %. (high) | *Painted thread*: Mana faces can be stitched too. (medium) |
| **Dwarf** (cuts) | *Drawn in stone*: Dry draws from armour instead of health, and a wild spell's target is the strongest foe, not a random one. (medium) | **At home. Cut once and for good**: the cut doesn't reset between rounds; Through at 3 or more; Split only at 6. (high) | *Cut ink*: Pairs need not match exactly: neighbouring values pair. (high) | *Painted in stone*: no run: a 3rd coat hardens the die into a 2-round shield instead. (low) | *Cut seam*: the party shield costs 2 Thread, not 3. (medium) |
| **Orc** (inks) | *Ash line*: spill aimed at a foe also sets a Burn. (medium) | *Scar cut*: each Split heals the Carver 2 and adds +1 to the next Attack. (medium) | **At home. Under the scar**: being Shown never lets the foes strike first (the taunt stays); Hidden builds +15 % a round; Full sleeve needs only two matching. (high) | *War paint*: a sigil that runs splashes its value on every foe instead of hurting the Painter. (high) | *Thread under the skin*: knots never blank your dice; each costs 1 health and adds +1 to the next Smite. (medium) |
| **Voidkin** (no craft: borrowed, fraying) | *Torn pool*: the pool has no top. Every 3 points past "full" tear one random effect, good or bad (a free spell, a foe healed, a die turned to Mana, a self-hit). (wild) | *Fraying edge*: each reroll cuts 2 steps; the scatter of a Split hits every fighter, the Carver included. (wild) | *Ink that moves*: Sleights are free and unlimited, but each also turns a random foe's die. (wild) | *Paint from nowhere*: may hold a die that rolled blank; its coats grow it from 0 to a random value up to the die's top. (wild) | *Unravelling*: each stitch counts 2 Thread, but Thread decays 1 a round, and each decayed thread hits a random foe. (wild) |

Reading it by people:
- **Human:** shares with the party; the generalist with a banner.
- **Elf:** finer timing; widens windows and reach.
- **Dwarf:** what's cut stays cut; slower, sturdier, armour for health.
- **Orc:** turns costs into blows; pain feeds the next hit.
- **Voidkin:** no limits, no control; every gauge tears.

## 7. Skill trees: three branches each, named in the craft

Unchanged from the first pass; each tree already holds a node per state (Overdraw, Through the Grain, Light Fingers, Full Coat, Mending Stitch...). A node may later grow into a state (Brimful becomes the Brim), but no new node is needed yet.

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

## 8. Balance and cost

**Balance is later**, as the user asked. Each state above carries its risk word
and its sim switch. The plan:
- Build a calling's states behind those switches, all off.
- Give the simulator's bot a policy for each, then sweep each state alone and together.
- Use the 25 race specs the same way: one switch per cell, off until swept.
- The careful 15 % / 5 % targets and the warrior–mage gap are where each sweep is read.
- The **wild** ones (Overflow, Broken, Smeared, every voidkin cell) are the likeliest to need a cap after their first sweep.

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

1. Is a gauge with states on both sides right for all five, or should one calling stay simple (a plain build and spend)?
2. Do the voidkin feel right as "no limits, no control" across the row, or too random to enjoy?
3. Which calling first? (Core suggests the Drawer, the user's own example, then the Carver for the warrior's wall.)
