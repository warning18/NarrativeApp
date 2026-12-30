# The starting die: five calling faces and one heritage face (proposal)

**Status:** proposal only. Branch `claude/core-heritage`. No code, no PR, no version. The user decides.

**Scope:** the Tower and the Descent, new climbs only (a new rules number). The story's dice are untouched. A climb already under way keeps its die.

**The idea (the user's):** five faces of the starting die come from the calling. The sixth face is a skill that depends on both the people (race) and the calling: 25 pairs instead of today's one skill per people. A player learns five rules, one per people. The calling only decides which gauge the rule feeds.

## 0. Today, for reference (rules 28 and on)

| calling | gauge (top) | today's die |
|---|---|---|
| warrior (Carver) | Fury, 5 notches; every striking face carves 1 | Strike, **Empty**, Heavy Blow, Guard, Shield Bash, people's technique |
| rogue (Inker) | Edge, 5; every striking face carves 1 | Strike, **Empty**, Heavy Blow, Guard, Backstab, people's technique |
| ranger (Tracker) | Aim, 5; every striking face carves 1, a notch past the top scatters it | Strike, **Empty**, Heavy Blow, Guard, Aimed Shot, people's technique |
| mage (Drawer) | ink (mana); a Mana face pours as it lands | Focus, Channel, **Empty**, Ward, Flicked Line, people's technique |
| cleric (Kindler) | Watchfire; a Mana or Heal face kindles 1 | Focus, Prayer, **Empty**, Ward, Holy Light, people's technique |

The warrior, rogue and ranger share four of their five calling faces; only the technique differs.

Today's people techniques (card values for a hero of 4 damage, rank 0):

| people | technique | what it does |
|---|---|---|
| human | Resolve | heals 3 |
| elf | Arcane Focus | hits 7 |
| dwarf | Stoneskin | heals 4 |
| orc | Berserk Rage | hits 9 |
| voidkin | Umbral Veil | hits 5, heals 2 |

New players' win rate by people, live today (8,000 seeds): human 8.0%, dwarf 5.7%, elf 5.6%, voidkin 5.0%, orc 2.7%. The people's technique already moves the new player's climb more than the calling does.

## 1. The five calling faces: no two callings share a die

The rule I used: each calling gets the basics it needs (one guard of some kind) plus faces that feed its own gauge. No calling repeats another's set.

### Version A: one face left Empty (the user's decision of 24 December)

The first new skill goes on the Empty face, as today.

| calling | 1 | 2 | 3 | 4 | 5 | faces that feed the gauge |
|---|---|---|---|---|---|---|
| warrior | Strike | **Empty** | Heavy Blow | Guard | Shield Bash | 3 of 4 (Strike, Heavy Blow, Bash) |
| rogue | Strike | **Empty** | Backstab | Quick Pockets | Guard | 3 of 4 |
| ranger | Strike | **Empty** | Aimed Shot | Guard | Guard | 2 of 4 (Aim fills slower, so it scatters less) |
| mage | Focus | Channel | **Empty** | Flicked Line | Ward | 2 of 4, mana |
| cleric | Prayer | Mend | **Empty** | Holy Light | Ward | 2 of 4, mana and heal |

**Changes from today:**
- **Warrior:** unchanged. It keeps the Heavy Blow, which is its own.
- **Rogue:** Heavy Blow becomes Quick Pockets (hits 5, heals 1). Two tricks and no heavy swing.
- **Ranger:** Heavy Blow becomes a second Guard: a steadier hand. This is the ranger's mastery die's idea.
- **Mage:** unchanged. Three of its four filled faces regain mana or guard, as the user sees it (Focus, Channel, Ward), and one strikes.
- **Cleric:** Focus becomes Mend (a basic heal), so both of its gauge faces kindle and its die is no longer the mage's.

**Early floors:** almost as today. Two faces move for the rogue and ranger and one for the cleric, at about the same value (Heavy Blow 7 ↔ Quick Pockets 5+1 heal; Heavy Blow ↔ Guard; Focus 1 mana ↔ Mend 3 heal).

Expected change on floors 1–5: within about ±0.5 points of win rate per calling. The ranger is slightly lower (one less strike); the cleric is slightly higher. Needs a measure.

### Version B: all five filled

The Empty face gets the calling's most common face back. The first new skill then needs a rule for where it goes; I propose "on the second basic face" (the second Strike, Focus or Prayer).

| calling | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| warrior | Strike | **Strike** | Heavy Blow | Guard | Shield Bash |
| rogue | Strike | **Strike** | Backstab | Quick Pockets | Guard |
| ranger | Strike | **Strike** | Aimed Shot | Guard | Guard |
| mage | Focus | Channel | **Focus** | Flicked Line | Ward |
| cleric | Prayer | Mend | **Focus** | Holy Light | Ward |

The mage then reads as "mainly regaining mana": three of five faces.

**Early floors:** this undoes rules 28's Empty Face for floors 1–5. When the Empty Face came in, floors past 5 were scaled to keep the win rates (towerEmptyFaceLateScale). Floors 1–5 were simply harder.

So B makes the first floors easier for everyone and lifts new players. New players are at 4.92% of the 5% limit, so B needs a counterweight on floors 1–5 (foes' health) or it will pass the limit.

**I recommend A.** It keeps your decision, costs nothing early, and the dice still differ.

## 2. The sixth face: one rule per people, pointed at the calling's gauge

"A notch" means one unit of the calling's gauge:

| calling | one notch is |
|---|---|
| warrior | 1 Fury |
| rogue | 1 Edge |
| ranger | 1 Aim (a notch from this face stops at the top and never scatters) |
| mage | 1 ink (mana) |
| cleric | 1 Watchfire fire |

A notch past the top is lost, as today. The face itself deals no damage and heals nothing (apart from the human's small heal, below). It is a gauge face. It counts as a Skill face, so a skill card can still take its place.

| people | the one rule | the player reads it as |
|---|---|---|
| **human, steady** | 1 notch now, and 1 more as the next round opens. Heals 1. | "a little now, a little next round" |
| **elf, bright then fading** | 3 notches the first time in a fight, 2 the second, then 1 | "best at the start of a fight" |
| **dwarf, lasting** | 1 notch now. The first time in a fight, it also sets a seam: 1 notch as every later round opens, until the fight ends. A second landing doesn't add a seam. | "small, but it keeps giving" |
| **orc, angry** | 1 notch; 2 under half health; 3 under a quarter | "stronger when hurt" |
| **voidkin, at a price** | 3 notches; the hero loses 3 health (never below 1) | "the most, paid in blood" |

**What I changed from the sketch:**
- **Human:** made concrete as half now, half next round. "Helps the next round" alone read as a delay with no immediate gain. The heal of 1 keeps a trace of today's Resolve.
- **Elf:** has a floor of 1, so it never fades to nothing.
- **Dwarf:** "stays" became a seam that ticks each round, which is easy to show on the gauge as a small mark. It doesn't stack, so a long fight can't snowball.
- **Orc and voidkin:** as sketched, with numbers.

**Ranks** (when a rank card raises it): +1 notch on its best case. Human: next round's notch becomes 2. Elf: the first landing gives 4. Dwarf: the seam gives 1 and the face 2. Orc: under a quarter gives 4. Voidkin: 4 notches for the same 3 health.

### The 25 pairs: one table for Narrative and Core

Working names (English placeholders) for Narrative to replace, with what each does in game terms. Narrative writes one lore line per people and the 25 names. Core fills in the numbers as measured.

| people ↓ / calling → | warrior (Fury) | rogue (Edge) | ranger (Aim) | mage (ink) | cleric (fire) |
|---|---|---|---|---|---|
| human (1 now + 1 next round, heal 1) | *Second Wind* | *Patient Blade* | *Measured Breath* | *Steady Hand* | *Kept Ember* |
| elf (3, then 2, then 1) | *First Cut* | *Opening Gambit* | *Clear Eye* | *Bright Stroke* | *Dawn Spark* |
| dwarf (1, then 1 every round) | *Stone Temper* | *Slow Whetstone* | *Rooted Stance* | *Deep Well* | *Hearth Stone* |
| orc (1 / 2 hurt / 3 badly hurt) | *Blood Up* | *Cornered Fang* | *Wounded Hunt* | *Bitter Ink* | *Fire in the Wound* |
| voidkin (3 for 3 health) | *Hollow Fury* | *Shroud Edge* | *Void Sight* | *Black Ink* | *Shadow Pyre* |

### In the Descent: the rogue's and the ranger's face

In a Descent begun with its gate, the Inker's Edge and the Tracker's Aim are asleep (towerCoreSleepsOf, v2.10.470). With every unlock, those two alone had lifted the Descent by ten points. The Carver's Fury, the Drawer's ink and the Kindler's Watchfire stay on, so those three callings' faces work as in the Tower.

For the rogue and the ranger in the Descent, I propose that **a notch becomes +1 damage on the next strike**, up to 5:
- the notches wait on the face's place as a small stack;
- the next striking face spends them all;
- for the rogue, the +1s go on the first of its two Flurry hits.

The people's rule is unchanged: the elf's 3 then 2 then 1 is +3 then +2 then +1 on the next strike, the dwarf's seam adds +1 each round, and so on.

This is about the worth of a notch elsewhere (1.5 damage-equivalent) and less than a sleeping gauge's payoff. It can't bring back what the sleep took away: no sure crits and no Called Shot.

Narrative's header already reads it this way ("the next face in the Descent"). One effect line serves the name in both places: "it builds your next blow".

## 3. Rough strength, risk to the limits, work and measuring time

### Against today's techniques

A notch's worth: one fifth of a full gauge. A full gauge is worth about:
- warrior: a heavy blow, about +6 to +8 on one hit;
- rogue: two sure criticals, about +6;
- ranger: a Called Shot (×1.5, pierces), about +4 to +6;
- mage: 1 ink, a third to a fifth of a spell;
- cleric: 1 fire, burns 1 at the round's end, or takes 1 of a blow first.

So a notch is worth about 1.5 damage-equivalent. Today's techniques are worth 3–9.

| people | new face, about | today, about | so |
|---|---|---|---|
| human | 2 notches + heal 1 ≈ 4 | heal 3 | about the same, slightly more for damage callings |
| elf | 4.5 first, 3, then 1.5 ≈ 3–4 a fight | hit 7 every time | **weaker**, mostly in long fights |
| dwarf | 1 + 1 a round: by round 4 about 6, in a boss fight 10+ | heal 4 | **stronger in long fights** (guardians, giants); weaker early |
| orc | 1.5 / 3 / 4.5 | hit 9 | **weaker** unless hurt |
| voidkin | 4.5 for 3 health | hit 5 + heal 2 | about the same, riskier |

As written, the new faces are slightly weaker than today's techniques on average. Elf and orc lose the most; dwarf gains in long fights. That is the safe side for the limits. The notch counts above are the tuning knob (one notch more or less per people), before any foe scale.

### Which pairs risk a limit

Limits: new players 4.92% of 5 (on 16,000 seeds), careful mage 24.33% of 26, careful cleric 25.71% of 27.

| risk | pair | why |
|---|---|---|
| **high** | dwarf × mage, voidkin × mage | The careful mage turns ink straight into spells. A seam of ink every round, or 3 ink at once, is exactly what the careful player exploits. The careful mage has 1.7 points of room. |
| **high** | dwarf × cleric | The Watchfire takes blows first and burns back, so fire every round is both defence and damage, and fights are long. The careful cleric has 1.3 points of room. |
| medium | human × any (new players) | Human is already the strongest new player (8.0%). New players have almost no room. Today's Resolve heals 3; the new face heals 1 plus notches, which is slightly less for a new player, so probably safe, but it must be measured. |
| medium | elf × warrior, elf × rogue | 3 notches the first time sets up the first heavy blow or Edge strike early in every fight. Short fights are the early floors, so this could lift new players. |
| low | orc × any | Orc is the weakest new player today (2.7%); "stronger when hurt" helps it late in fights. |
| low | ranger × any | Aim notches from this face never scatter, but Aim scatters elsewhere; little room to snowball. |

**Two built-in safety valves:**
- The mage's and cleric's notch can count half: 1 ink per 2 notches, if the measure shows those two pairs run hot.
- The dwarf's seam can start from the second round, not the first.

### Work and measuring time

**Core:**
- The face kind, the five rules and the five gauge adapters. The gauges' carve, pour and kindle functions exist.
- The die tables of version A, and the climb flag (a new rules number; old climbs keep their die).
- The simulator bot's use of the face.
- About 1.5–2 days with tests.

**UX:** five face icons (one per people, tinted by calling) and the seam's mark on the gauge.

**Narrative:** 25 names and 5 lore lines, French and English.

**Measuring:**
- Per round: new players on 16,000 seeds (by people and calling), every unlock on 4,000, careful mage and careful cleric on 2,400 seeds each with both policies, the Descent on 2,000.
- About 3 hours per round on this machine. Expect 2 rounds (one to read, one to tune the notches), so about one working day before a release.

## 4. Variant: the face also does one small visible thing

The manager's point: a face that only moves a gauge may feel like nothing happened to a newcomer, and it is the most personal face on the die. Elf and orc also come out weaker than today.

In the variant, the face also does **one small thing, set by the calling**, every time it lands, whatever the people:

| calling | the visible part | why this one |
|---|---|---|
| warrior | hits 2 (3 from rank 2) | a blow, so it also carves its own Fury notch as a striking face, by the existing rule |
| rogue | hits 2 (3 from rank 2) | the same; carves Edge as a strike in the Tower |
| ranger | hits 2 (3 from rank 2) | the same; carves Aim as a strike in the Tower |
| mage | wards 2 | the mage is "frail up close"; a light hit would mostly feed the careful mage's spell race |
| cleric | heals 2; **this heal doesn't feed the Watchfire** | otherwise it would count twice, with the face's own fire |

The human's "heal 1" is dropped in the variant: the calling's action replaces it, so each people keeps exactly one rule.

**What it does to strength:** a light hit of 2 per landing (the face lands about once every six faces rolled) adds about 2 damage-equivalent. That brings the average face back to about today's technique (≈ 5.5 against ≈ 6):

| people | gauge only | with the visible part | today |
|---|---|---|---|
| human | ≈ 4 | ≈ 5 | heal 3 |
| elf | ≈ 3–4 | ≈ 5–6 | hit 7 |
| dwarf | 6 by round 4, 10+ in a boss fight | ≈ 8 / 12+ | heal 4 |
| orc | 1.5–4.5 | ≈ 3.5–6.5 | hit 9 |
| voidkin | 4.5 for 3 health | ≈ 6.5 for 3 health | hit 5, heal 2 |

**Cost on the limits** (estimates to measure; today's room in brackets):
- **New players (0.08 of room at 4.92%):** about +0.1 to +0.3 over version A without the variant, back near today. Human × warrior, rogue and ranger gain a little over today's heal 3. If the measure goes over, the visible part starts at 1 instead of 2 for the three striking callings.
- **Careful mage (1.7):** the ward is the cheap choice, about +0.2 to +0.5. A hit would be about +0.5 to +1.
- **Careful cleric (1.3):** heal 2 that doesn't feed the Watchfire, about +0.3 to +0.6.
- **The dwarf's long fights** stay the most likely to run hot (dwarf × mage, dwarf × cleric). The dwarf's seam starting from the second round is the valve.

**Recommendation:** the variant. A newcomer sees something happen, the face says what its name says, and the limits stay within measuring distance.

The extra work is small: the visible part is an existing face kind (Attack 2, Defend 2, Heal 2) laid on the same face. Add about half a day, and one more measuring round if the new players come out over.

## Questions for the user

1. Version A (one Empty face, recommended) or B (all five filled, needs a counterweight on floors 1–5)?
2. The five rules as above, or the sketch as given (human "helps the next round" only)?
3. The variant of section 4 (the face also hits, wards or heals a little, by calling): yes or no? I recommend yes.
4. If a high-risk pair runs over a limit: trim that pair's notches (it then plays a little differently from the others of its people), or count the mage's and cleric's notch at half for every people (one rule stays one rule)? I recommend the second.
