# The Goblins' five devices: proposal

For the user's answer. Nothing is switched on: the devices exist in the
simulator only (`lib/combat/goblin_device.dart`, `goblinDevicesOn` false).

## 1. The rule

A device stands beside the hero and works by itself at the end of each of the
hero's turns. It may break after working, and each turn is riskier than the
one before. Broken, it gives 1 part back.

| Question | Proposal |
|---|---|
| How the hero gets it | **A learned skill**, one per calling, goblins only. It comes as a skill card at a Level Up, in place of one of the usual skill cards, and is set on a face of the die like any skill. |
| How often | At each Level Up, 70 % chance that one clan pouch of those shown holds it, until the hero has it. |
| How it is built | Keep that face. The hero does a plain hit, and the part a face normally adds goes into the device. No part is taken from the weapon. |
| The face kept again | The device is repaired: its risk starts again from the first turn. Never two at once. |
| Turn order | The die, the spells and the weapon; then the device works (the turn it is built too); then the break roll; then the enemies. |
| The hero stunned | The device still works. |
| End of the fight | Taken apart: its part comes back, as when it breaks. The next fight starts without it. |
| The Descent | The same rule and numbers. |
| The weapon and its eight cards | Both work side by side. The cards change the weapon only: Steady Hands does not lower a device's risk, the Bigger Magazine adds no part to this face. |
| Rank-ups | +1 on the device's number for each rank. |

Why a skill and not the two others: a clan offer comes on top of the Level
Up's card, so it would be extra power; the goblin's own face already feeds the
weapon.

## 2. Numbers

| Turn the device works | 1st | 2nd | 3rd | 4th | 5th and later |
|---|---|---|---|---|---|
| Risk that it breaks after it | 10 % | 25 % | 50 % | 75 % | 95 % |
| Chance that it is still there | 90 % | 68 % | 34 % | 8 % | under 1 % |

| Device | Each turn | |
|---|---|---|
| Steam Ram (warrior) | 6 damage to the front enemy | halves its guard first |
| Clockwork Turret (ranger) | 4 damage to the aimed enemy | |
| Clockwork Rat (rogue) | 2 damage and poison 2 for 2 turns | breaking, it explodes: 6 damage to every enemy |
| Mending Arm (cleric) | heals 7 | what goes past full health becomes block |
| Lightning Coil (mage) | 12 damage to the aimed enemy for each spell cast | nothing in a turn without a spell |

In the simulator a device works about 2 turns each time the face is kept,
because fights are short.

## 3. Every limit

The same climbs with and without the devices. The simulated player takes the
device nearly every time it is offered.

| Limit | Ceiling | Today | With devices | Climbs |
|---|---|---|---|---|
| Wins, every unlock | 30 % | 29.1 % | **28.5 %** | 12,000 |
| Wins, new players | 5 % | 4.71 % | **4.62 %** | 8,000 |
| New players' middle floor | 16 | 16 | **16** | 8,000 |
| New players reaching floor 20 | 38 % | 36.1 % | **36.4 %** | 8,000 |
| Careful mage | 27 % | 26.2 % | **25.8 %** | 12,000 |
| Careful cleric | 27 % | 24.0 % | **24.0 %** | 6,000 |

The thin one is the new players' middle floor: 50.3 % of them stop at floor 16
or lower (50.5 % today), and the limit breaks under 50 %.

The first two rows, the middle floor and floor 20 are put together from two
full runs, calling by calling (the devices of one calling do not touch the
climbs of another).

## 4. Goblins, calling by calling

| Wins | Tower today | Tower with devices | Descent today | Descent with devices |
|---|---|---|---|---|
| Warrior | 34.8 % | 36.1 % | 48.3 % | 48.0 % |
| Ranger | 34.7 % | 30.9 % | 50.8 % | 53.1 % |
| Rogue | 35.0 % | 33.6 % | 32.6 % | 34.1 % |
| Cleric | 26.8 % | 26.6 % | 36.1 % | 33.4 % |
| Mage | 33.7 % | 32.0 % | 52.7 % | 58.1 % |

Tower: every unlock, 3,000 climbs a number, about 1 point of error either way.
Descent: no unlock, 1,500 a number, about 1.3.

Two points to know:

- **The mage gains 5 points in the Descent.** No limit covers the Descent's
  wins. Lowering the coil there would weaken it in the Tower, where it is
  already a little under the skill it replaces.
- **The ranger loses 4 points in the Tower.** The simulated player takes the
  card even when a better skill is beside it; a turret at 5 brings the ranger
  back to about 32 %, and the new players' middle floor closer to its limit.

## 5. What is not done

The app's fight, the picture of each device, the French and English words, and
the rules number for climbs already begun. The simulated player does not plan
around the device, so a good player may get more from it than these figures
show. The limits are measured again on the finished version before any switch.

## 6. Commands

`RDEV` in `test/sim_job_people_test.dart`:
`chance=70;worth=7;facePart=0;venom=2;risk=10/25/50/75/95;ram=6;bolt=4;bite=2;burst=6;mend=7;zap=12`
