# Drawer review 1: the design read as a player trying to break it

QA, 15 December 2026, on `docs/proposals/professions-v3.md` §2 and `docs/proposals/drawer-skills.md` (branch `claude/core-professions`,
read at origin on this date). Paper review only: no lib change, no sweep yet (phase 2). Numbers below come from the game as it is on main (v2.10.346):
`assets/gamedata/spells.json`, `dice.json`, `lib/combat/spells.dart`, `lib/combat/element_stacks.dart`, and the L3 sweep of v2.10.338
([l3-2.10.338.md](l3-2.10.338.md)).

## 0. What the design stands on (checked against the game)

| Fact | Where | Why it matters |
|---|---|---|
| The pool is 4 + Wisdom: a starting mage (Wisdom 1) has **5**, not the 7/8 of the doc's example | `maxManaFor`, spells.dart | exact-full, overflow and chain costs are all measured against it |
| Today's 17 spells cost **2 to 4** (6 at 2, 8 at 3, 3 at 4); none costs 1 or 5; the mage's three are Arcane Bolt (Electricity, 2), Frost Bind (Ice, 3), Ember Wave (Fire, 4) | spells.json | the doc's 1-cost and 5-cost spells do not exist yet; the mage's own three are already a 2, 3, 4 chain of three elements |
| Mage dice carry **1 Mana face of 6** (apprentice, value 1), **1 of 10** (arcane, value 2), **2 of 10** (sage, value 2 each) | dice.json | with 3 rolls a round, mana income is **about 0.5 (apprentice), 0.6 (arcane), 1.2 (sage) a round**, against spells at 2-4 |
| The hero rolls **one die** a round, with three rolls | tower_bot / fight | "every die that lands on Mana" is one die; "two dice of two elements" (Elf Confluence) cannot happen except by rerolls |
| Fights last **3.1 rounds** on floors 1-9, **5.5** on 10-19, **8.1** on 20-30 (bot, Heat 0) | L3 sweep | an engine that needs 5+ rounds to pay (Frost 3, Heat 5, Spilt 10, a carried chain) never pays on floors 1-9 |
| The element set today is Fire, Ice, Electricity, Light, Water, Void, Wind, Earth, None; **there is no Blood element** | spells.json, dice.json | three of Confluence's six fusions need Blood |
| **Chill, Frozen, Shatter, Charge, Shock and Burn already exist and are live** (v2.10.326+): 3 Chill stacks freeze (loses the next turn), a boss resists, a physical hit on a Frozen foe is a sure crit, **Fire melts Chill and the freeze** | element_stacks.dart, status_effect.dart | the design's Frost, freeze, Shatter, spark and burn duplicate them, and Steam/Steamworks contradict "Fire melts" |

## 1. The ten findings to forward (plain words)

1. **The mana economy cannot run, so the refunds are the real engine, and they are also the hole.** A normal mage die gives about 0.5 to 1.2 mana a round and the pool is 5, yet one spell costs 2-4.
   Every orientation therefore leans on refunds and free casts (Two Hands, Thaw, Tempo, Crackle, Mixed Palette, Pulse, Measure, Refrain). Stacked, they pay more than they cost. See the loops in §2.
   Ask: a rule that **a refund never exceeds what the spell cost** and **one refund per spell**; and a stated income target (how many Mana faces on the Drawer's die, how many pours a round).
2. **Still Air is a hard lock.** Freeze a foe's next move for 2 mana, every round: a lone foe never acts again. Add Thaw (2 mana back on a melt), Permafrost, Absolute Zero and the fight cannot be lost.
   The live game already has the answer (a boss resists Chill/Frozen, a freeze costs the foe one turn and the stacks go): the Drawer's freeze must go through that same rule, and a foe cannot be frozen on two turns in a row.
3. **Echo and Tempest scale without a ceiling.** Da Capo (the chain carries to the next round) + Perfect Pitch (it never breaks) + Grace Note (a free spell that starts a chain) = a chain that grows every round for free; Symphony **squares** it.
   Supercell (+1 to every zap for good, per point of overflow) is the same shape. Philosopher's Stone says "for the rest of the climb" in the skills doc and "after it" in the design doc: read the first way it grows without a bound across fights.
   Ask: every carried counter resets at the end of the fight, and every multiplier has a stated cap.
4. **Blood heals itself into immortality.** Leech Line (deal 6, heal half) and Red Tide (at 10 Spilt heal **all the damage dealt this turn**) turn damage into more health than the 2-health-a-mana cost, and Frenzy/under-half-health double casts double the damage and the heal.
   Pulse ("at 5 Spilt the next spell is free") has no stated consumption: if it stays on, every spell is free and doubled for the rest of the fight (and Crimson Sea says Spilt never resets). "No mending" is a promise the damage-heals-back loop breaks.
   Ask: what Spilt resets on, a cap on heal per turn, Pulse consumed when used.
5. **Rime and Confluence have payoffs that a normal build does not reach.** Rime needs the pool to land *exactly* full: from 5 with spells costing 2-4 and Mana faces of 1-2, that is possible only after a 2-cost spell and a Mana 2 face, or with the (not yet existing) 1-cost fillers; Frost 3 then needs three such landings, about 7 rounds, and a floor 1-9 fight lasts 3.
   Confluence's Pyromancer is anti-synergistic: Stoke (a Fire spell, Heat +2) followed by Kindle (Fire) **fizzles Kindle** (the same element twice in a round), so Heat 5 needs several rounds of one Fire spell until Elemental Crown (a huge skill) removes the fizzle. Half the fusions (Cinder, Stasis, Pulse) need a Blood element that no spell has.
6. **Some skills are dead or mandatory.** Dead: *Rime Coat* (frozen foes deal -25%: a frozen foe skips its move, there is nothing to cut), *Ground Wire* (beaten by Lightning Rod, a higher tier, in every case), *Overcharge* (pays 1 and lowers the top by 1: two mana lost for one spark), *Litmus* (a display, not a skill), *Fuse Shield* (3 block, below any Defend face), *Scab*.
   Mandatory tax: *Measured Pour* (refuse a pour) is required for Rime to be playable at all, so it is not a choice: make it a base rule or a starter. *Hoarfrost Face* "lands you exactly full if you are one short" says nothing a Mana 1 face does not already do.
7. **Opposite orientations are offered as bridges.** Blood lives at *empty* and Rime at *exactly full*, Tempest *over the top*: the Blood/Rime and Blood/Tempest bridges ask the pool to be at opposite ends in the same round (Sanguine Pool turns health into mana to fill or overflow, which is not Blood's identity any more).
   Echo has the opposite problem: its payoff needs rising costs 1, 2, 3, 5 (11 mana) in a 5-mana pool; the example "1, 2, 3, 5 mana... x4" cannot be paid.
8. **Too many words.** The design adds about a dozen keywords (pool top, brim, exact landing, spark, zap, evoke, Spilt, Frost, Heat, chain, fuse, fizzle, Shatter, rift die) on top of Chill/Charge/Burn that the game already teaches. Names collide: *Pulse* (a Blood trigger and a fusion), *Crescendo* (a sub-build, an Echo skill and a signature), *Glacier* (a sub-build and a spell), *Red Tide* (a sub-build, a trigger, a payoff).
   Frost vs Chill, freeze vs Frozen, spark/zap vs Charge/Shock, burn vs Burn are two systems for one thing. The doc says "one orientation meter" but Blood needs Spilt and health, Confluence needs Heat and the fusions found, Rime a Frost count on each foe.
9. **Rules that need information the player does not have.** "Freeze / blind a foe's next move" assumes the move is shown: the Tower has hidden intents (Ambush, Dark) and bosses with phases, so Still Air and Steam can be wasted blind. Chain order needs the *paid* or the *listed* cost (refunds, Storm Front, free spells, Blood Rhythm +2 all change it) and nothing says which.
   A cheaper spell **drains the pool** and breaks the chain: the player must see "this breaks your chain and drains N" before casting. Sparks aim at random: fine, but the Elf's "weakest foe" needs foe health shown. A spark that "would shock you" needs a preview.
10. **The Human row is dead in the Tower.** Four of the five Human cells act on an ally; the Tower hero fights alone (the climb offers no companion, only the Descent mentions one), so those bends do nothing; QA has not found an ally in any climb. The Elf's Rime brim (full or one below) doubles the exact-landing chance and is a strict upgrade for the people who pick Rime; the Orc's Shatter x4 and the Dwarf's frozen +1 per Frost are straight numbers on top of a payoff that already carries them.

## 2. Loops and free engines (adversarial, in the doc's own words)

| Loop | Pieces | What happens | Fix to ask |
|---|---|---|---|
| Refund stack | Two Hands (second spell of another element or higher cost refunds 1), Tempo (chain of 3+ refunds 1), Mixed Palette (three elements refund 2), Thaw (2 back on a melt), Crackle (+1 mana per zap) | A round of cheap spells nets mana; with Refrain (cost 0) or Grace Note (0) each cast can pay itself back | A refund never exceeds the cost paid; one refund per spell; a free spell is not refunded |
| Endless Refrain | Refrain (0), Endless Refrain (no limit, +1 cost each time), Canon (keeps the chain bonus), Tempo | The first two casts cost 0 and 1 and refund 1: net positive mana; damage copies on every cast | Refrain copies at its own price and breaks on any refund |
| Chain grows for free | Grace Note (0, starts a chain), Ladder (1, +1 even if cheaper, no limit), Da Capo, Perfect Pitch, Symphony (squares at 5), Crescendo (last spell hits every foe) | Ladder x N then one big spell: with a 5-pool, Ladder x4 then a 3-cost spell is a x5 hit squared; carried, it grows every round | Ladder once a round; carried chains reset at the end of the fight; Symphony capped |
| Freeze lock | Still Air (2), Permafrost (2 moves at Frost 5), Absolute Zero, Thaw, Steam Vent, Steamworks, Winter's Heart | Overflow melts Frost: Thaw pays 2 back, Steam blinds, Steamworks freezes again: a loop that costs nothing and the foe never acts | Boss/phase resist, no freeze two turns in a row, melt gives either the mana or the Steam, not both |
| Steam vs "Fire melts" | Steam (Fire + Ice), the live Chill rule (Fire melts Chill and the freeze) | The same cast thaws and freezes | Pick one rule and write it in both docs |
| Blood immortality | Leech Line, Red Tide, Frenzy, Pulse, Crimson Sea, Undying Vein | See finding 4 | Spilt resets per fight, a heal cap, Pulse consumed |
| Vein-Clot | Vein Face (3 health, 3 mana, +3 Spilt), Clot (1 mana: 3 Spilt to 3 mana) | 3 health becomes 5 net mana, and Spilt comes back with every payment | Clot spends the Spilt and gives the mana at 2:1 or once a round |
| Spark bank | Crackle (+1 mana a zap), Conductor (zaps twice), Fork (jumps), Eye of the Storm (cap 5), Supercell (+1 per overflow for good) | Three sparks zapping twice give 6 mana a turn and 6 hits; the mana buys Bolt (8 +4 a spark) | Crackle once a turn; Supercell per fight with a cap |
| Exact landings multiply | Icicle (2 to every foe), Frozen Ward (5 block), Frost Echo (+1 chain), Hoarfrost, Thaw, Frost +1 | Cast a 2-cost spell then land Mana 2 again in the same round: each landing triggers all of them; three rolls allow three | An exact landing counts once a round |
| Philosopher's Stone | "+1 to all fusions for the rest of the climb" per new fusion found in a fight | Three fusions found per fight, 30 fights: +90 | One per fusion for the whole climb, or per fight only |

## 3. Orientation by orientation

- **Tempest** is the easiest to trigger (start the fight full, land one Mana face, 1-2 sparks) and the easiest to run away with (Crackle, Conductor, Supercell, Bolt at 8 +4 a spark: 20 for 4 mana against Arcane Bolt's 1.35 x damage for 2). The Elf "weakest foe" and Lightning Rod "choose the target" make the random aim a non-issue by tier 2. The 4th-spark shock needs a number and a preview.
- **Blood** is the strongest on paper (finding 4) and the most dangerous to a careful player: living under half health doubles every spell but a mage has 29 to 68 health on floors 1-9 (42 on average, from the L3 sweep) and the foes' hits come first on ambushes. The balance is a cliff, not a slope: either the player sits just above half and plays normally, or dips and plays at x2. Put the doubling on a gauge, not a threshold.
- **Rime** is a control build with a long set-up (finding 5) and a lock at the end (finding 2). The shatter ("a 6 on a frozen foe, x3") cannot happen with a mage die today: its faces show 1 to 3 (arcane die 2, sage die 3), never a 6; it also conflicts with the live Shatter (any physical hit on a Frozen foe, a sure crit at x1.5).
- **Confluence** has three elements for free (the mage's own three spells are Electricity, Ice, Fire) but "the same element twice fizzles" punishes a mage who knows five spells of four elements. Its fusions need two spells in one round, 5-9 mana, in a 5-mana pool: unaffordable without refunds (finding 1).
- **Echo** is the most readable ("1, 2, 3, ... higher each time") and the most punishing (a cheaper spell drains the pool). With the mage's real spells (2, 3, 4) a chain of three costs 9 mana, ten with a Ladder: it needs a pool of 9+ and the best case today is 5-8.

## 4. Starters (the first fight)

- **Brimming Hand** (+1 on the first Mana face each round) is the best by far: on a 1-in-6 die it is +100% of the pour. Open Vein (a 1-mana spell for 2 health at 0 mana) does nothing until a 1-cost spell exists, and Two Hands (a second spell refunds 1) cannot be used on a 5-pool with 2-4 spells. The three starters do not point at three orientations equally: the first fights will say Rime/Tempest for everyone.
- A starter should work with **today's** spells and dice: today only Brimming Hand does.

## 5. Inconsistencies between the two documents

- *Lightning Rod*: "a spark never zaps you" (v3) against "you choose each zap's target" (skills).
- *Thunderhead*: "the evoke hits x2" (v3, a rule), "x3 instead of x2" (skills, a high skill): which is the base?
- *Philosopher's Stone* and the Confluence rule: "+1 to all fusions after it" (v3) against "for the rest of the climb" (skills).
- Frost 3 freezes (v3) while live Chill freezes at 3 stacks and resets, fire melts; Rime Coat's -25% matches Chill's "weaker hits", not a skipped move.
- The people-bend table mentions allies (Human) and a rift die (Voidkin) with no companion in the Tower.
- "19 skills per orientation" is 95 skills; the doc itself offers a "top 4/2/1" reading. 95 is 4 times the whole present skill list (the mage's three spells today). Pick one before Narrative names them.

## 6. Questions that decide the numbers (for Core)

1. How many Mana faces on the Drawer's starting die, how many dice, how many rerolls? (All of §0 assumes the present mage dice and 3 rolls.)
2. Does a Mana face rerolled away keep the mana it poured? (The text says "at once".)
3. Do refunds, free casts and discounts change the cost the chain compares?
4. What resets Spilt, Heat, Frost on the Drawer, the chain, the spark count (turn, fight, climb)?
5. Does the Tower hero ever have an ally? (The Human row depends on it.)
6. Frost/Chill, spark/Charge, burn/Burn: one system or two?

## 7. What QA will do in phase 2

- A per-orientation sweep (the bot plays each orientation with its own policy) for win %, mean floor, mana spent and refunded per fight, and the longest chain / most sparks / most Spilt seen: a hunt for the loops of §2 (any fight where mana net is positive over a round, any hit above N times the pool's worth).
- A dominance table: win % of each orientation against the others at Heat 0 and 3, and each skill's pick-rate and win-rate when taken (dead skills show as never taken or no lift).
- Core's targets: careful player 15% / 5% (+-3) per orientation, no orientation above 1.5 times another, a fresh mage reaching floor 14-15 (the fresh mage today: 14.2 at Heat 0-3 pooled, 15.0 at Heat 0).
- Guards for whatever is fixed: no spell nets mana, no fight reaches a multiplier above its cap, a freeze never lands two turns running, Spilt and chains reset with the fight.
