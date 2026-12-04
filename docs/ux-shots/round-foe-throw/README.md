# Slower foes, thrown like real dice (storyboard first, no code)

The user's feedback: "slow down the enemies' play, and make it a dice throw". Two
variants, 6 frames each, real 360 captures of the fight with the new parts drawn on
them: `storyboard-A-360.png` and `storyboard-B-360.png`.

## Today (from the code)
- At the start of a round the foes' dice are thrown into the tray and read: **250 ms**
  (150 ms throw + 100 ms to validate), then they fly to their icons: **130 ms**. About
  **0.38 s, whatever the number of foes** (`fight_foe_dice.dart`).
- The foes' blows resolve in one step after your roll (`fight_enemy_turn.dart`); only
  their effects are staggered, **220 ms per foe**, each blow's impact about 450 ms after
  its start.
- The hero's own throw is far slower: 1.7 s base + 0.45 s resting (`diceThrowBase`,
  `diceLandBase`), divided by the Dice speed setting (x1, x2, x4).

## A: all the foes throw together, then each acts in turn
1. 0 s: the foes' dice leave the edge together (banner "Foes' turn").
2. 0 – 0.9 s: they tumble, bounce and turn over across the tray (the hero's physics).
3. 0.9 – 1.25 s: they land and are read at the Perception tier.
4. Then foe by foe, left to right: its die flies to its icon with a gold ring, its card
   glows (0.25 s), its blow lands (about 0.45 s): **0.7 s a foe**.
5. **0.6 s pause** between foes (its die dims, "done"), so each blow can be read.
6. After the last blow, your turn.

## B: each foe throws its own die, then acts
Per foe: throw **0.7 s** + read **0.3 s** + act **0.7 s** = 1.7 s, a **0.5 s pause**
between foes, the banner naming whose die is in the air.

## Total time of a foe turn (from the first die to the last blow)
| Foes | Today | A | B |
|---|---|---|---|
| 1 | 0.8 s | 2.0 s | 1.7 s |
| 2 | 1.1 s | 3.3 s | 3.9 s |
| 3 | 1.3 s | 4.6 s | 6.1 s |

(A: 1.25 + 0.7 n + 0.6 (n-1). B: 1.7 n + 0.5 (n-1). Today: 0.38 + 0.45 + 0.22 (n-1).)

## What stays
- **Perception tiers** (the die shows what the party reads): none "?" (stays "?" after
  it lands), target (the target mark), category (the move's icon), full (its name and
  number). **The golem's die lands face down and stays face down**; its highlight and
  its blow still play.
- A wind-up still shows its big red plate, a broken charge grey and struck, a stunned
  foe "zz", a fallen foe's die gone (they follow the foe, as built in v2.10.141).
- The pop-in on a tap on an icon.

## FAST, skip and the settings (both variants)
- **FAST pill** (`_fastOn`), the quick resolve (`_quick`): no throw, no pauses: the
  dice are simply on the icons and the blows land together, as today.
- **Reduce Motion** (`_still`): no tumble; the dice fade in at rest (0.12 s) and the
  reads, highlights and pauses stay (a pause is not motion): A about 1.0 s shorter.
- **Tap anywhere** skips the step in progress (the throw to the landed dice, a pause
  to the next foe): the Tower's tap-skip rule.
- **Dice speed** (x1, x2, x4): divides every time above, as it does the hero's throw.

## Recommendation
**A.** One throw is easier to read than a throw for each foe, the pause between foes
is where the slowing is felt, and 3 foes stay under 5 s; B reaches 6 s with 3 foes
(a faster B, 0.5 s throw + 0.2 s read, would be 1.4 s a foe, 5.0 s for three).
Whichever is picked: a Settings choice for "foes' pace" (Normal / Quick) is cheap to add
if the user wants the old speed back.
