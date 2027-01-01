# The goblin's machine: figures for the user's decision

Rules 40, 1 January 2027, branch `claude/core-2-goblin`. The switch is off:
nothing here is live until the user has decided and QA has checked.

The rule: each turn the face kept does its normal job and adds 1 part; the
goblin's own face lands the plain hit and adds 2. Parts carry from fight to
fight. Once a turn, on top of the die, the hero may fire and spend all the
parts. Up to 4 parts; the clans' cards raise it to 7.

## 1. The figures, by parts (first → tuned)

| parts | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Risk, first | 0 % | 5 % | 10 % | 20 % | 30 % | 40 % | 50 % |
| **Risk, tuned** | 0 % | 5 % | 15 % | 25 % | 35 % | 45 % | 55 % |
| Boom Hammer (warrior), damage, first | 4 | 8 | 12 | 16 | 21 | 27 | 34 |
| **tuned** | 1 | 5 | 10 | 15 | 20 | 26 | 34 |
| Auto-Crossbow (ranger), arrows × damage, first | 1×4 | 2×4 | 3×4 | 4×4 | 5×4 | 6×4 | 7×4 |
| **tuned** | 1×1 | 2×2 | 3×4 | 4×5 | 5×5 | 6×5 | 7×5 |
| Stink Bomb (rogue), poison a turn on every enemy, first | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| **tuned** | 1 | 1 | 2 | 3 | 3 | 4 | 5 |
| Healing Machine (cleric), heal, first | 3 | 5 | 8 | 11 | 14 | 18 | 22 |
| **tuned** (2 parts to fire) | – | 2 | 4 | 6 | 8 | 10 | 12 |
| Ink Pump (mage), ink, first | 1 | 1 | 2 | 2 | 3 | 3 | 4 |
| **tuned** (2 parts to fire) | – | 0 | 1 | 1 | 2 | 2 | 3 |
| Ink Pump, next spell, first | – | – | +3 | +3 | +6 | +6 | +10 |
| **tuned** | – | +2 | +2 | +4 | +5 | +7 | +9 |

One part does nothing for the Healing Machine and the Ink Pump, so those two
fire from 2 parts.

## 2. The bonuses (they add up) and the backfire

A backfire works at half strength, gives no bonus, and costs the hero the price
below (never the last health point). **Bold** is what changed from the first
figures.

| | 3 parts | 5 parts | 7 parts | backfire at 1-3 / 4-5 / 6-7 parts |
|---|---|---|---|---|
| Warrior | breaks guard | +2 Strength this fight | stuns a turn (not bosses) | lose 2 / lose 4, next guard halved / lose 7, -2 Strength this fight |
| Ranger | arrows left move to the next enemy | through guard | +2 Dexterity this fight | lose 1 Aim / **3** health / **6** health |
| Rogue | next enemy attack **-15 %** (was -25) | +2 Dexterity this fight | poison lasts 5 turns (3 before) | poison 1 / 2 / 3 on the hero |
| Cleric | removes a bad effect | block 5 | **+2 on every heal** this fight | enemies healed 3 / 6 / 10 |
| Mage | the next spell's bonus is in the table above | | | lose **2 / 3** / all ink |

- The cleric's heal above full health becomes block for the turn, 6 at most.
  Without it about 60 % of the heal was lost.
- What +2 in a stat does in a fight: Strength, +2 damage a hit. Dexterity, +2
  damage and +4 % dodge. Wisdom did nothing one could see, so it is +2 on every
  heal instead.

## 3. Wins, 565's goblins → the machine

Every unlock, 2,000 climbs a number (about 1 point of error either way). "Best"
is the best of the plans in section 4.

| | 565 | 4 parts, best | with its calling's card | the bot takes every goblin card | Descent, 565 → new |
|---|---|---|---|---|---|
| Warrior | 33.5 | **35.0** | 33.0 | 32.9 | 44.4 → 48.5 |
| Ranger | 30.4 | **32.9** | 32.7 | 30.7 | 43.5 → 50.0 |
| Rogue | 28.4 | **31.2** | 33.9 | 31.1 | 24.4 → 30.4 |
| Cleric | 24.9 | **28.7** | 28.5 | 22.1 | 28.4 → 36.4 |
| Mage | 30.9 | **34.5** | 36.0 | 31.7 | 43.7 → 55.5 |

- The target was about 3 points. Warrior, ranger and rogue are inside it. The
  cleric (+3.8) and the mage (+3.6) are just over.
- **The Descent gains more, 4 to 12 points.** For comparison, the other four
  peoples there reach 42-52 (warrior), 36-55 (ranger), 25-40 (rogue), 21-31
  (cleric) and 40-55 (mage). The goblin cleric is above its range and the mage
  at the top of it.
- New players (no unlock, 16,000 climbs on each side): 5.5 → 5.3 on average.
- Turns a fight: warrior 4.7 → 4.5, ranger 4.7 → 4.5, rogue 4.3 → 4.5, cleric
  4.4 → 3.8, mage 3.6 → 3.3. The old count leaves out fights where a card
  covered the goblin's face, so read it as a tendency.

With the **first** figures (1,000 climbs, before the last changes to the code)
the best plan won 41.8 (warrior), 36.3 (ranger), 37.2 (rogue), 31.3 (cleric) and
53.2 (mage), and firing at 1 part every turn was the best or nearly for the
warrior and the ranger. That is why they were tuned.

## 4. When to fire

The bot always fires at the same number of parts, or reads the situation (fires
earlier when a shot would finish an enemy or when in danger).

| wins when firing at | 1 | 2 | 3 | 4 | by the situation |
|---|---|---|---|---|---|
| Warrior | 26.4 | 32.0 | **35.0** | 32.6 | 33.4 |
| Ranger | 20.7 | 27.9 | **32.9** | 31.6 | 30.6 |
| Rogue | 25.8 | **31.2** | 31.1 | 29.9 | 30.1 |
| Cleric | – | 26.9 | 28.4 | **28.7** | 27.4 |
| Mage | – | 24.3 | **34.5** | 32.2 | 33.8 |

- Firing at 1 part every turn is clearly worse.
- 3 and 4 parts are 0.3 to 2.4 points apart: a real choice. 2 is as good as 3
  for the rogue, 3 to 5 points behind for the warrior and the ranger, and 10
  behind for the mage, whose ink starts at 3.
- The bot that reads the situation does not beat "always at 3". The choice costs
  little either way; the simulator does not show that reading the fight pays.
- At 3 parts the hero fires about every 3 turns and 17 % of the shots backfire;
  at 4, every 4 turns and 25 %.
- With 7 parts given free, always waiting for 7 wins 27.3 (warrior), 34.1
  (ranger), 31.1 (rogue), 31.2 (cleric), 27.2 (mage). It beats the calling's best
  only for the ranger (+1.2) and the cleric (+2.5), and reaching 7 costs three
  Level Up cards, which this does not count.

## 5. The clans' eight cards

For goblins on these rules only. 30 % of the clan pouches opened at a Level Up
hold one more card, last. Like a skill card it also gives +1 to the calling's
damage stat: without it a card was worth less than the one given up for it. The
clan choice page does not change.

| card | does | rarity | clans | how many |
|---|---|---|---|---|
| Bigger Workshop | +1 max part | uncommon | Cinder Compact, Lantern Dominion | 3 |
| Steady Hands | -10 points of risk (never under 5 % from 4 parts) | uncommon | Grey Vigil, Ashen Penitents | 2 |
| Spare Parts | once a fight, a part for 2 coins | uncommon | Salt Crows, Mire Courts | 1 |
| Heavier Head (warrior) | the hammer also hits the other enemies for half | rare | Cinder Compact | 1 |
| Bigger Magazine (ranger) | the goblin's face adds 3 parts, not 2 | rare | Salt Crows | 1 |
| Sticky Mixture (rogue) | poisoned enemies hit 15 % weaker while the poison lasts (25 % was too strong: +6 points) | rare | Mire Courts | 1 |
| Safety Filter (cleric) | a backfire no longer heals the enemies | rare | Grey Vigil | 1 |
| Ink Tank (mage) | casting a spell adds 1 part | epic | Ashen Penitents, Lantern Dominion | 1 |

The bot is a poor shopper: it takes every goblin card dealt, even a second
Bigger Workshop it never fills. The cleric pays most for that (22.1), because its
other Level Up cards matter more. Taken alone, the calling cards are worth
between -2 and +3 points. Safety Filter is the dullest (no measured gain).

## 6. Not done

- The bot buys a spare part only when it brings 2 parts to 3; a player may do
  better.
- The caps of the live rules were not measured again: with the switch off the
  live rules are not touched.

Runs: `test/sim_job_people_test.dart` (`RRACE=dwarf RR=40 RGAT=3 RC=mage …`).
