# Drawer review 2: the shared-skills version (81 + 3)

QA, 15 December 2026. Review of `docs/proposals/drawer-skills.md` at `2c0e8e6` on `claude/core-professions` (4 shared standard, 9 shared high bridges,
15 own huge; 84 skills with the starters), as a delta on [drawer-review-1.md](drawer-review-1.md). Paper only. The facts the review stands on (pool 4 + Wisdom,
spells at 2-4, Mana faces of 1-2 on 1 face in 6 to 10, fights of 3 rounds on floors 1-9, the live Chill/Charge/Burn) are in review 1 §0.

The count checks out: standard 41 own + 4 shared = 45 (each orientation 10: Tempest 7+3, Blood 9+1, Rime 8+2, Confluence 8+2, Echo 9+1), high 12 own + 9 shared = 21,
huge 15, starters 3 = 84; every pair of orientations but Tempest + Confluence shares a bridge (9 of 10).

## 1. What the new version fixed of review 1

| Review 1 | Now |
|---|---|
| Rime Coat dead (a frozen foe has nothing to cut) | removed |
| Thaw (2 mana back on a melt) fed the Steam loop | removed; Steam Vent folded into Steamworks |
| Crackle (+1 mana a zap) and Static Shield | removed (the spark-bank loop of review 1 is smaller) |
| Lightning Rod said two things; Harmonic Ward, Bone Ink, Transfusion, Frost Bite, Zap | one text; the extra skills removed |
| Frost Echo, Live Wire, Sanguine Brim, Hail Cell... five bridge names for one pair | one shared bridge a pair (9) |
| One huge skill "at most per climb" | now written in §4 (it stops two huge skills combining: see §3) |

Still open from review 1: the refund rules (Two Hands, Tempo, Mixed Palette), Still Air as a lock, Da Capo + Perfect Pitch + Grace Note, Pulse and Crimson Sea, Leech Line + Red Tide,
the dead or filler skills left (Ground Wire, Overcharge, Litmus, Fuse Shield, Scab), Measured Pour as a tax, the Hoarfrost Face text, and the element/keyword duplication with the live
Chill/Charge/Burn.

## 2. New findings from the shared model (to forward)

1. **A bridge needs the partner's engine, and the shared model does not say who has it.** Hail Cell (a spark for each frozen foe hit) is offered to a Rime Drawer who has **no sparks**; Storm Chorus (each chain step adds a spark) to an Echo Drawer; Blood Storm (health paid past full becomes sparks) to a Blood Drawer; Steamworks (Steam freezes again) to a Rime Drawer who has no fusions; Chain Reaction to a Confluence Drawer with no chain. Either all five engines (sparks, Spilt, Frost, Heat/fusions, chains) run for every Drawer at once, and then the five orientations are not five ways to play but one pile of rules; or a bridge is dead until the partner engine exists. Say which.
2. **Which orientation is a Drawer?** Question 2 of the design (picked once, or found during a run) still decides the shared model. With shared skills a Drawer drifts between orientations by what the tables deal: a Blood Drawer offered Cold Blood (Rime) and Blood Rhythm (Echo) has three engines half built. Hold it as a choice at creation with a main orientation, and say whether a bridge turns on the second engine.
3. **Arc cannot do what it says.** "Leaves a spark if the pool is over full": overflow becomes sparks at once ("each point past full becomes a spark"), so the pool is never over full when Arc is cast, except through Overcharge (the top lowered) or a rule that keeps the pool above its top. Say whether the pool can sit above its top and for how long. Overcharge has the same question: when the top drops under the pool, does the excess become sparks at that moment?
4. **One huge skill a climb does not stop the runaways.** Several huge skills win alone: **Crimson Sea** (Spilt never resets, every 10 Spilt doubles all damage: exponential, 2 health pays 1 mana and adds 1 Spilt), **Symphony** (the chain squared, with Ladder at 1 mana a step), **Perfect Pitch** (the chain never breaks) with a standard Grace Note, **Supercell** (+1 to every zap per overflow, for good), **Ball Lightning** (a permanent spark that zaps x3, cost 5 in a 5-pool: one more each cast), **Inferno** (Wildfire without resetting Heat: a mass burn every round after Heat 5), **Philosopher's Stone** (+1 to all fusions for the rest of the climb: the doc's own wording differs between v3 and here). One of these is a win; two cannot be held, so the table says the player picks the best and the rest are never chosen.
5. **The standard shared skills are the best standard skills.** Vein Face (3 health for 3 mana) is now offered to Tempest and Blood: it is the only mana source on the list that is not a pour (2 mana of pool per face landing; 0.5-1.2 mana a round on today's dice), so every Drawer takes it first, and with Blood Storm it feeds Tempest on health. Measure (+1 on the next pour) goes to three orientations, stacking with Brimming Hand. Arc and Ice Lance (2 and 3 mana, both 3 to 6 damage and a status) are the cheapest damage for Tempest, Rime and Confluence: Confluence's own damage skills are rarely better. Sharing makes the shared ones the default picks; they should be the weakest, not the strongest, of the 10.
6. **The Steam lock is now written into a bridge.** Steamworks reads "Melting Frost blinds every foe (Steam), and Steam freezes again: a lock loop". Melting Frost is "going over the top", free with overflow; Steam freezes at once. That is the lock of review 1 (finding 2), now one skill: a foe that never acts and never hits back, for two orientations at a time. The live rule (a boss resists, Fire melts Chill) still needs to be applied to it. Also, the same cast cannot both melt (Fire) and freeze.

## 3. Per orientation, what the shared version does

- **Tempest** lost Crackle and Static Shield: no free-mana engine, no cheap block. Left: Bolt (8 +4 per spark held: 20 damage for 4 mana at 3 sparks, against Arcane Bolt's 1.35 x damage for 2), Conductor, Fork, Supercell. Still the easiest to trigger and the fastest scaling.
- **Blood** is untouched (finding in review 1 about immortality stands), and now shares Vein Face; its three bridges are with the three orientations at the opposite ends of the pool (Rime exactly full, Tempest over the top, Confluence mixing), so a bridge is a play at the wrong pool level. Cold Blood now says it twice: "health paid never pushes you over the top" and "counts as an exact landing".
- **Rime** has no Thaw: the exact-landing payoff is slower (Frost 3 in about 7 rounds against 3 on floors 1-9) and the lock is in Steamworks and Still Air. Brittle (+2 from every hit on a frozen foe) now applies to Hail, Arc and Ice Lance from shared sources; Icicle, Frozen Ward, Ice Cadence all trigger on the same landing: one landing, four effects.
- **Confluence** gets Arc and Ice Lance, so a mage's own three spells (Electricity, Ice, Fire) are exactly its fusion set: good. Its Pyromancer still fizzles itself (Stoke and Kindle are both Fire) until Elemental Crown. Litmus and Fuse Shield stay as weak fillers. The fusions with Blood (3 of 6) need Blood Alchemy, a high skill.
- **Echo** gained Canon as a standard and lost Harmonic Ward: three of its ten (Refrain, Canon, Grace Note) cost 0 or repeat a spell, so a round of free casts is standard-tier from floor 1.

## 4. Questions for Core (new)

1. Do all five engines (sparks, Spilt, Frost, Heat, chain) run for every Drawer, or only the main orientation's? What does a bridge turn on?
2. Can the pool sit above its top, and when does the excess become sparks?
3. Is "one huge skill a climb" a rule of the tables (never dealt) or of the build (never active)? A found second huge skill could come from a reward.
4. Which standard skills are meant to be the best: the shared ones should not be (finding 5).

## 5. Phase 2 plan (unchanged)

Per-orientation sweeps with their own bot policies; a dominance table; the guards for what Core fixes. The first guards worth writing before a line of Drawer code exists: a refund never exceeds its cost; a carried counter resets at the end of the fight; a foe cannot be frozen two turns running; Spilt resets as stated.
