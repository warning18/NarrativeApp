# Giants' page: the red Roll button, and what a plain tap does

Board: `giants-roll-button-384en-360fr.png` (left pair 384x832 EN, right pair 360x640 FR; before the roll, then die up). Real code on branch `claude/ux-2-giant-roll` (from main 0e993e177): before the roll the die is the same `FightDieRow` as the ordinary page, with the red Roll button at the right (the die still rolls on a tap).

## The one question the player answers here
"What do I throw?" Before the roll: roll. Die up: keep it, or reroll, and who gets it.

## Elements before the roll (giants' page)
| Element | Verdict | Why |
|---|---|---|
| Giant's plate (name, bar, 131/131, blow chip, weak mark) | KEEP | the foe's state |
| Hero's plate (900→894 −6) | KEEP | the lost part is the decision's number |
| "Your turn" word (top left) | REMOVE (as on the ordinary page) | the lit red Roll button says it; "Foes' turn" stays |
| Ink pool "4/4 ●●●● FULL" | MERGE: "4/4" with the drop, gold when full, no dots/word | said twice |
| Potion ring | KEEP, only when a potion is owned | |
| Die (tap to roll) | KEEP, plus the red Roll button | a die with no button is not read as a button |
| Round rings (Reroll / Confirm) | MERGE into the same red/outlined boxes as the ordinary page (not done here) | one look for one action |
| Spells ("Traits 6/6") at the foot | KEEP; the n/m badge ON TAP (the list says it) | |

## A plain tap: do something visible, or look untappable
Today a plain tap on the foe or the hero does nothing visible on the ordinary page before the throw (the sheets open on a long press), and nothing on a giant. Proposal, all one rule:
1. A plain tap on a foe, its plate, or the hero's plate opens that fighter's sheet (the same strip sheet as the long press). A tap on a foe while a die is up still aims it (the die's target), as today; the sheet is then one tap on the plate.
2. A fighter's plate carries a tiny "i" corner mark at its top-right, 12 dp, only until its sheet has been opened once (teach once, then silent).
3. What is not tappable gets no frame/ring/shade: the round rings stay boxes with words.
No rule or number changes.

## Not pictured (to say it straight)
The die over the gauge row's free middle at 360x640 (Manager's suggestion, no taller strip): I tried a quick composite and it was not honest enough to show; a real try needs the die row's height changed in the giants' page: ask me to build it if you want it before the user decides.
