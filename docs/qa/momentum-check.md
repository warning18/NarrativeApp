# Momentum: the app's fight against Core's study

A cross-check of `docs/simulation/sim-app-fight.md` (`claude/core-sim-fight`
@923f708d3). Report only: nothing live, no cap or pin moved.

## Does the app play it? Yes, in the Tower and in the Descent

Hero and foes as they stood on floors the bot died on, five callings, played
on the real FightScreen (Roll Dice, Confirm, a spell when the mana pays),
with a temporary recorder on each gain, loss and critical (since removed).
The fights were opened on the screen directly, not reached by climbing.

- 74 fights played (34 Tower, 40 Descent), bosses aside (next section).
- 18 full momentums were cashed in (10 Tower, 8 Descent), always at exactly 3.
  15 struck, and all 15 were criticals. The other 3 fell on a Skill face that
  deals no damage: the momentum is spent for nothing. Core's model does the
  same.
- Every gain and loss recorded added up; each blow taken cost 1.

### The bosses, played after (same recorder)

- The Tower's bosses (floors 10, 20 and 30): 40 fights, 36 full momentums, 33
  struck, all 33 criticals.
- The Descent's guardians (depths 12, 18 and 24; depth 6 not in the sample):
  50 fights, 43 full momentums, 39 struck, all 39 criticals.
- 40 more fights at depths 10 and 20 (ordinary ones): 5, 4 struck, all 4
  criticals.
- The rest were spent on a face that deals no damage, as above. Same rule
  everywhere; no gain or loss failed to add up.

## Where Core's model differs

| | The app | Core's model |
|---|---|---|
| An Inker's double hit (Flurry) | counts 1 (every blow recorded) | counts 2 |
| A damage spell that lands | adds 1 per foe hit (seen with the mage and the ranger) | adds nothing |
| A blow stopped whole | adds nothing (read in the code) | counts |

A skill of several blows did not come up in the played fights: read in the
code only (one per blow that lands).

## What the differences weigh

Same seeds, 95 % paired, momentum alone (Core's figures reproduce exactly):

| | Today's simulator | Core's model | The three differences corrected | Cap |
|---|---|---|---|---|
| new player, 16,000 | 3.93 % | 4.58 % | **4.76 %** (+0.83 ± 0.29 on today) | 4 |
| Descent, new player, 4,000 | 4.58 | 5.67 | 5.75 | |
| every unlock, Tower, 4,000 | 24.30 | 25.80 | 26.48 | |
| every unlock, Descent, 4,000 | 31.05 | 33.23 | 33.73 | |
| careful mage, greedy / spell, 2,400 | 23.04 / 17.71 | 24.29 / 18.54 | 24.67 / 18.96 | 25 |
| careful cleric, greedy / spell, 2,400 | 23.12 / 22.96 | 24.08 / 24.00 | 24.17 / 24.08 | 27 |

Between Core's model and the corrected one no gap is larger than its margin
(new player +0.18 ± 0.24). For the new player, the Inker's count alone takes
0.14 off and the spells put about 0.3 back.

The finding holds: the new player is over the cap of 4 either way. The careful
mage stays under 25, by 0.3 point, which is inside the noise of 2,400 climbs.
These are the simulator's rates with the bot's play, not rates measured on
players.
