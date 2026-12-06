# Armour as a round meter (the user's model, 6 December 2026)

Design note only: no code, no version. Rewritten on the user's answer:
"Across the climb and in fight apart from some class combination that allow
to keep across turn in fight. Some object like shield can make you start
with some armor too. So the idea is that the armor last one round but some
may last longer". Scope: the Tower **and** the story.

## The rule in one paragraph

Armour is a meter, drawn as the shield chip on the hero's health bar.
1. **Gain:** you raise it during your turn: Defend faces, guard skills,
   block spells. A shield fills some of it as each fight opens.
2. **Soak:** in the foes' turn, every blow that reaches you drains it first.
   Only what is left of a blow touches your health.
3. **Loss:** whatever is left is lost at the start of your next turn.
4. **Exceptions:** a few calling and clan combinations keep some of it
   across turns.

The foes already work this way: a foe's guard is a meter that your hits
drain and that ends on its turn. So both sides read the same.

## Today, and what changes

| Today | With the meter |
|---|---|
| Gear armour cuts **every** foe blow by its total (1–2 on floor 1, 8–9 late, up to 18) | Gone as a per-hit cut. A shield becomes start armour; other gear armour see question 1 |
| Block (a Defend face 1–3, guard skills 2, block spells) stops **one** blow, then is gone | It is the meter: it soaks **every** blow that round until empty |
| Parry, dodge | Unchanged (parry per blow, dodge all or nothing) |
| Perception block chance (halves a blow) | Unchanged, after the meter |
| The foe's guard | Unchanged (it is already the foes' meter) |

**Order on each foe blow:**
1. dodge;
2. parry;
3. **the armour meter** (soaks and drains);
4. the Perception half-block;
5. the Watchfire's fire;
6. Warding;
7. Phoenix;
8. health.

## What gives armour, and how much (numbers to tune by the sweep)

- **A Defend face:** its value × **D**. Defend faces are 1–3 today; D is
  about 3 to start, so a Defend gives 3–9.
- **A guard skill** (Thornwall, Lantern Ward, Glacial Ward, blockAmount 2):
  blockAmount × D, plus their bite as today. A ward bites while the meter
  holds.
- **A block spell:** its block × D.
- **A shield:** at each fight's start, its armour × **S**. Shields are 1–7
  today (shield_t1 to t10, Dawnward); S is about 3 to start. Shown as the
  chip's starting number.
- **Other gear with armour** (head, top, bottom, feet, banner: 1–3 each,
  about 4–8 in all late): **question 1.**
- **Iron Skin (charm):** start armour like a shield, for the fight it is
  armed in.
- **Elemental resists:** stay a flat cut on each blow of their element.
  They are not armour; they are shown apart.
- **Warding, Phoenix, Embers fire:** unchanged.
- **Skills that read armour** (Bastion Slam's damage from armour): they read
  the meter now. Raising armour then striking becomes a warrior play.

## Keeping armour across turns (the exceptions)

These keep rules are the "class combinations". Each has a cap, so the meter
can't grow without end:

- **"Half":** keep half of what is left, rounded down.
- **"All":** keep everything, up to the cap.
- **The cap:** 25% of max health.

## The fight styles: warrior first

Today a warrior's armour is passive. With the meter, the warrior plays it.

| Warrior style (clan) | Today | With the meter |
|---|---|---|
| Fury (the core, every warrior) | each hit landed or taken adds Fury | + **a Defend face that fills the meter past 10 adds 1 Fury** (guarding builds the heavy blow) |
| Briar Guard (Compact) | blows the block and armour stop add Fury, a share goes back | **keeps ALL its armour across turns** (to the cap): the wall. The share back and the Fury stay |
| Standfast (weak link) | a Defend face adds 1 Fury | **keeps HALF its armour across turns** |
| Berserker (Crows) | Attack faces are Pain strikes | **never keeps armour; what is left at your turn's start turns into Fury, 1 per 4 points** (trades defence for the heavy blow) |
| Lantern Vanguard (Dominion) | the heavy blow is Fire, Pierces, heals vs Evil | **the heavy blow also raises armour by a quarter of its damage** |

One line for each other calling:
- **Cleric (Watchfire):** the meter soaks before the fire, so the fire keeps
  burning longer. Long Vigil keeps half its armour while above half health.
- **Mage (Ash Well):** no keep rule. Glacial Ward's armour counts double
  (the mage has few Defend faces).
- **Rogue (Flurry):** no keep rule; the rogue lives by dodge. Pitch Hand's
  slowed foe hits for a little less, which makes a small meter last.
- **Ranger (Trail):** no keep rule. A Defend face the Trail deals last in a
  run (the Verdict) keeps its armour one more turn.

## Tower and story scope

Both use the same fight screen, so one switch covers both. The two
simulators each get the meter:
- the Tower's headless fight (`sim_combat/`);
- the story playthrough (`docs/simulation/`).

Companions and sellswords get the meter too: their Defend faces, and their
shield's start armour.

## Switch, Settings, saves

- `armourMeterLive = false`, with a test override; UX adds a Settings row
  to try it.
- A Tower climb saves the switch as it began (`TowerRun.armourMeter`). A
  story fight reads it as the fight opens.
- Old saves need nothing: no stored number changes, only how a fight reads
  them.

## Sweep and retune plan

1. **Tower:** bot, greedy, Heat 0 and 3, 4,000 seeds a calling, with no
   unlocks and with all, switch off vs on.
   - Tune D and S (and the gear answer to question 1) until wins with no
     unlocks stay **under 2%** and every calling with all unlocks is within
     **±2 of #1476's**: cleric 21.85, mage 22.07, ranger 23.82, rogue 23.00,
     warrior 25.68.
   - Dead by floor 10 stays near today's; warden and boss floors are
     checked one by one.
2. **Story:** the playthrough simulator's balance guards (each chapter's
   deaths and fight length) off vs on, tuned with the same D and S.
3. **Warrior styles:** each spec's win rate in the Tower stays within ±3 of
   the warrior's average, so no style is a trap.
4. **QA:** QA's pins are re-pinned only in the PR that turns the switch on.

## PRs (Core unless said)

1. **The meter:** both engines, the switch, shield and Iron Skin start
   armour, gear armour per question 1, Bastion Slam, companions, tests.
2. **The fight styles:** the warrior specs, then one rule for each other
   calling, with tests.
3. **The Tower sweep** and D/S tuning.
4. **The story sweep** and tuning.
5. **UX:** the chip, the hit preview, the Settings row, the stat sheet's
   wording.
6. **Narrative:** the spec, item and charm texts that say "armour".
7. **The flip,** once the user has tried it (its own version).

So 4 Core PRs, 1 UX, 1 Narrative, then the flip.

## Questions only the user can answer

1. **Gear armour that is not a shield** (helmets, chest, legs, boots,
   banners): which?
   - (a) **Each point adds 1 to every armour gain:** a Defend face, a guard
     skill, a block spell. Gear rewards guarding. *Recommended.*
   - (b) **That much armour at the start of each of your turns.** Closest to
     today: a steady layer that refills every round.
   - (c) **Turned into max health,** about 3 per point. Armour becomes only
     what you raise in the fight.
2. **The warrior keep rule:**
   - only Briar Guard (all) and Standfast (half), as above, the other
     styles each with their twist; *recommended*;
   - or every warrior keeps half, and the specs go further.
