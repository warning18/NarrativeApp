# Armour as a fight meter (the user's model, 6 December 2026)

Design note only: no code, no version.

The user's words:
1. "Across the climb and in fight apart from some class combination that
   allow to keep across turn in fight. Some object like shield can make you
   start with some armor too."
2. Then: "Don't reset armor between rounds so that items are still
   important and armor too for other race. Armor is reset between combats."

Scope: the Tower **and** the story.

## The rule

Armour is a meter, drawn as the shield chip on the hero's health bar.
- **Opening:** as each fight opens it is filled from what the hero wears:
  **armour total × S**. That total is the people's base armour plus every
  piece of gear, not only the shield.
- **Raising it:** during the fight, Defend faces, guard skills and block
  spells add to it.
- **Soaking:** every foe blow that reaches the hero drains it first; only
  what is left of a blow touches health.
- **Carrying:** it **carries from round to round** and is reset only when
  the fight ends. The next fight fills it again from the gear.
- **Cap:** half of max health, so a long fight of Defend faces cannot build
  an endless wall.

The foes' guard works the same way on their side: a meter your hits drain.
Today it ends on the foe's turn; that stays as it is for now (see
question 2).

## Today, and what changes

| Today | With the meter |
|---|---|
| Gear armour cuts **every** foe blow by its total. That is 1–2 on floor 1, 8–9 late, up to 18 | The total fills the meter **once per fight** (× S); hits use it up |
| Block (a Defend face 1–3, guard skills 2, block spells) stops **one** blow, then is gone | It adds to the meter (× D) and lasts the whole fight until used |
| Parry, dodge | Unchanged (parry per blow, dodge all or nothing) |
| Perception block chance (halves a blow) | Unchanged, after the meter |
| The foe's guard | Unchanged |

**Order on each foe blow:**
1. dodge;
2. parry;
3. **the meter** (soaks and drains);
4. the Perception half-block;
5. the Watchfire's fire;
6. Warding;
7. Phoenix;
8. health.

## Numbers (starting points; the sweep tunes them)

- **S, the opening fill:** about 4 to start. A late fight lasts 6.4 rounds
  on average; with 1–2 foes that is about 6–10 blows. Today 8 armour stops
  up to 8 on each of them; a meter of 8 × 4 = 32 stops about the same
  across the fight. S is set so a fight's average damage stopped matches
  today's.
- **D, a Defend face's worth:** its value (1–3) × about 3. Guard skills
  (blockAmount 2) and block spells use the same D.
- **The cap:** 50% of max health.
- **Gear numbers:** no item changes at first. Every armour value keeps its
  number and now reads "× S at the fight's start". Only pieces that stand
  out after the sweep are retuned.
- **The peoples:** a people's base armour fills the meter like gear does.
  So armour counts for every people and every calling, not only the
  warrior.
- **Iron Skin (charm):** its armour adds to the opening fill for the fight
  it is armed in.
- **Elemental resists:** stay a flat cut on each blow of their element.
  They are not armour; they are shown apart.
- **Warding, Phoenix, the Watchfire's fire:** unchanged.
- **Skills that read armour** (Bastion Slam's damage from armour): they read
  the meter as it stands. A full meter hits hardest.

## Fight styles with a carried meter: warrior first

The meter lasts the fight, so the warrior's specialisations play with it
rather than keeping it.

| Warrior style (clan) | Today | With the meter |
|---|---|---|
| Fury (the core, every warrior) | each hit landed or taken adds Fury | + **a blow the meter stops whole adds 1 Fury** (standing firm builds the heavy blow) |
| Briar Guard (Compact) | blows the block and armour stop add Fury, a share goes back | **regains 2 armour at the start of each of its turns** (up to the opening fill); the share back and the Fury stay |
| Standfast (weak link) | a Defend face adds 1 Fury | **no single blow takes more than half the meter**: a wall one big hit cannot break |
| Berserker (Crows) | Attack faces are Pain strikes, the life paid feeds Fury | **Pain strikes pay from the meter first, then life**: armour becomes the fuel of the charge |
| Lantern Vanguard (Dominion) | the heavy blow is Fire, Pierces, heals vs Evil | **the heavy blow also adds a quarter of its damage to the meter** |

One line for each other calling:
- **Cleric (Watchfire):** the meter soaks before the fire, so the fire
  lasts. Long Vigil also adds 1 armour each round while above half health.
- **Mage (Ash Well):** Glacial Ward's armour counts double (the mage has few
  Defend faces).
- **Rogue (Flurry):** unchanged; the rogue lives by dodge, and a dodged blow
  leaves the meter whole. Pitch Hand's slowed foe hits for a little less.
- **Ranger (Trail):** a Defend face dealt as the Verdict (the last of a run)
  counts double.

## Tower and story scope

Both use the same fight screen, so one switch covers both. Each simulator
gets the meter:
- the Tower's headless fight (`sim_combat/`);
- the story playthrough (`docs/simulation/`).

Companions and sellswords get their own meter, from their gear and their
Defend faces.

## Switch, Settings, saves

- `armourMeterLive = false`, with a test override; UX adds a Settings row
  to try it.
- A Tower climb saves the switch as it began (`TowerRun.armourMeter`). A
  story fight reads it as the fight opens.
- Old saves need nothing: no stored number changes, and the meter lives
  only inside a fight.

## Sweep and retune plan

1. **Tower:** bot, greedy, Heat 0 and 3, 4,000 seeds a calling, with no
   unlocks and with all, switch off vs on.
   - Tune S, D and the cap until wins with no unlocks stay **under 2%** and
     every calling with all unlocks is within **±2 of #1476's**: cleric
     21.85, mage 22.07, ranger 23.82, rogue 23.00, warrior 25.68.
   - Dead by floor 10 stays near today's. Warden and boss floors are
     checked one by one, since a long fight empties the meter and makes its
     end harder.
2. **Story:** the playthrough simulator's chapter guards (deaths, fight
   length), off vs on, with the same S and D.
3. **Warrior styles:** each spec's Tower win rate within ±3 of the
   warrior's average.
4. **Peoples:** each people's win rate within ±2 of today's, since their
   base armour now counts once per fight rather than per blow.
5. **QA:** QA's pins are re-pinned only in the PR that turns the switch on.

## PRs (Core unless said)

1. **The meter:** both engines, the switch, the opening fill from gear and
   people, Defend faces, guard skills and block spells into the meter, the
   cap, Iron Skin, Bastion Slam, companions, tests.
2. **The fight styles:** the warrior's five, one rule for each other
   calling, tests.
3. **The Tower sweep** and S/D/cap tuning.
4. **The story sweep** and tuning.
5. **UX:** the chip (the opening fill, draining with each hit), the hit
   preview, the Settings row, the stat sheet ("armour: N × S at the
   fight's start").
6. **Narrative:** the spec, item and charm texts that say "armour" or
   "block".
7. **The flip,** once the user has tried it (its own version).

So 4 Core PRs, 1 UX, 1 Narrative, then the flip.

## Questions only the user can answer

1. **The warrior twists above:** keep them as a set, or change any? Each is
   one rule and can be swapped alone.
2. **The foes' guard:** keep it as today (it ends on the foe's turn), or make
   it carry the whole fight like the hero's meter? Making it carry makes
   foes much tougher and needs its own retune.
