# What the competent player's die rating misses (2.10.546)

A short note, no study run: the manager's call (c) of 28 December 2026.
The test that reads the order competent < typical is
`test/sim_competent_order_test.dart`.

## What we saw

Tries lost over four story runs a seed (warrior, mage, rogue, ranger),
the app's fight (momentum, Echo, the shield's ward, bonus rolls):

| Seeds | Typical | Competent |
|---|---|---|
| 7 to 24 | 218 | 199 |
| 7 to 36 | 380 | 323 |

Summed, competent stays under typical; seed by seed it is a coin flip
(seed 7: 3 against 17; seed 29: 25 against 5).

Turning one of the competent player's choices off at a time (seeds 7 to
24, a local study switch, not shipped):

| Switched off | Tries lost |
|---|---|
| nothing (competent) | 199 |
| die choice (keeps its die) | 175 |
| banner choice | 233 |

So the banner choice earns its keep, and the die choice costs tries: the
competent player would do better keeping the die it has.

## Why the die choice goes wrong

The competent player picks a die by `simDieValue` (`lib/data/sim_policy.dart`),
then confirms it with a die trial (`simDieTrialFights` fights with each die,
same seeds). The rating was tuned in v1.1010, before the app's fight
became the simulator's default (2.10.543), and it still misses:

- **Momentum.** A landed strike builds momentum, so a die with more
  striking faces is worth more than the sum of its faces. The rating
  prices each face alone.
- **Echo.** The rating counts an Echo face as the face it repeats
  (`simFaceValue`); under the app's fight a repeated strike also builds
  momentum, which the rating doesn't see.
- **Bonus rolls and the shield's ward.** The rating prices a Defend face at
  most of its block; with the ward biting back and the bonus rolls, a
  Defend face is worth more than its block, by an amount never measured.
- **The trial is short.** Twelve fights with each die can't separate two
  dice a few tenths apart; the noise picks the switch about as often as
  the better die does.

## What fixing it could move

- **The story's competent player.** At best it would lose no more tries
  than with its die choice off (175 on seeds 7 to 24), and the order test's
  margin would widen.
- **The Tower too.** `simDieValue` is shared with the Tower hero: the
  skill face placement (`tower_skill_face.dart`) and the rare cards' best
  die and fuse cards (`tower_rare_cards.dart`). A change to the rating
  moves which face a skill lands on and which fuse a card offers, so every
  Tower pin (`descent_pin`, `qa_tower_live_pin`, the careful caps) would
  need a fresh measure and QA's yes.

Not scheduled: the user's focus is the Tower, and a rating change there
is a balance change that needs their yes.
