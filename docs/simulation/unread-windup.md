# "HEAVY next turn" on a foe not read at all

In the Tower a wind-up is meant to show whatever the party reads
(`foeWindupShown`, v2.10.441). The new fight page said it only once the foe was
read a little; on a wholly unread foe the plate stayed "?" until the turn the
blow landed. Now it says "HEAVY next turn" with its number
(`unread-windup.png`, before and after: one foe, two that wind up together,
a giant). An Ambush's opening round stays blind.

## Does it move the win rates?

The simulator's players answered no wind-up at all. For this measure they were
given an answer (`simWindUpReact`, off by default, so every other figure stands):
a wind-up told that would cost a quarter of the health left makes them seek a
guard or a heal; one that would fell them, a potion. Same seeds for the three.

| | Climbs | No answer (the bot today) | Answers what 2.10.500 tells | Answers the new telling too | The new telling alone |
|---|---|---|---|---|---|
| New players | 16,000 | 3.86% | 3.76% | 3.76% | +0.00 ± 0.19 |
| Warrior | 4,000 | 25.8% | 25.6% | 25.4% | −0.2 ± 0.8 |
| Rogue | 4,000 | 27.5% | 25.6% | 25.1% | −0.5 ± 0.8 |
| Ranger | 4,000 | 24.3% | 24.0% | 23.5% | −0.5 ± 0.7 |
| Mage | 4,000 | 21.4% | 22.8% | 23.1% | +0.3 ± 0.6 |
| Cleric | 4,000 | 19.4% | 19.1% | 19.4% | +0.3 ± 0.4 |

(± is the 95% margin of the paired difference. Callings: all unlocks, Heat 0.)

No calling moves beyond the margin, and new players stay under the 4% cap. A
climb meets one such wind-up for a new player, two to five with all unlocks.

Limits: the answer is a simple one, and costs the rogue 2 points against not
answering, so a player who picks when to guard does better than this. Foes that
choose their move at their own turn are not counted ahead by the simulator.
