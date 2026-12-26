# The fight's numbers: one rule each (today next to new, 384x832, real-code prototype)

Boards: `board-two-foes.png` (two foes, mage with six spells), `board-giant.png` (the Caged Flame), each: today / new, before the roll, die up, spells open. `board-armour.png`: the armour test (see below).

| Rule | Pictured? | What the pictures show |
|---|---|---|
| 2. Unknown resistance: two shades and a range | yes | Rat: today "66 → 60 ?", one pale bar part; new "66 → 55–60", bright part = sure, paler part = possible. Giant: today "131 → 125 ?", new "131 → 120–125". KO is still told only when sure. |
| 4. Spells list: effect beside the cost | yes | Sharp Stroke "bolt 4", Mending Light "heart +4", Ink Ward "shield +2", Cinder Sweep "bolt 3", beside the drops; the (i) keeps the rest. |
| 1. A foe's plate shows its blow, raw | coded, NOT pictured | The tile now reads the foe's raw blow (before the hero's armour, block and resistance); the hero's bar already tells the health lost and the shield. My test hero had no armour meter on (the harness' armour option did not show a shield), so raw and net were the same number in these pictures (2 and 2). |
| 3. A face with two parts: icons and numbers | coded, NOT pictured | No dice face carries mana and shield together yet (Core's); the line draws any face with 2+ parts as "icon +n · icon +n" (checked only by analysis). |
| 5. HEAVY as a sign with a count | coded, NOT pictured | The sentence is replaced by an hourglass and 1 (next turn) or 0 (now) on the plates (ordinary and giant). No foe in my harness winds up. |

Counts for what is pictured (words / numbers on the plate and the list): foe plate, rule 2: today 66, 60, 2, 3 and a "?" = 4 numbers; new 66, 55, 60, 2, 3 = 5 numbers, no "?". Spells list: today each row = name + drops; new each row = name + drops + 1 icon + 1 number (4 spells: 4 more numbers, 0 more words).
Branch `claude/ux-2-numbers` holds the prototype. It is for pictures only: its tests are NOT re-pinned (the plates' numbers changed) and it has no version.


## Round 2: QA's own fight (journey B: floor 6, a cleric hurt 22/40, armour meter, a bandit that winds up, a rat)
`board-journey-B-today.png` and `board-journey-B-new.png` (384x832): before the roll, Mana face up, a skill aimed at the rat, spells open. Built on the merge of `claude/ux-2-leftovers` and `claude/core-attack-told` (7cdb91df0); "today" is that merge without my prototype. My harness reproduces the scenario by hand (seed 239 is not QA's script: the script is not in the repo), so numbers differ a little (mana 4/4, armour 8).
- Rule 1: today the bandit reads "hourglass 0" and the rat "bolt 0" (the armour took them); new: the bandit's 6 and the rat's 2, which never move; the hero's bar tells the shield (8 to 9).
- Rule 2: today "27 -> 25 ?", new "27 -> 23-25" and the bar in two shades.
- Rule 3: today "Mana +1"; new "mana +1 . shield +1" (icons), the armour the meter takes from the mana.
- Rule 4: Mending Light "heart +4", Purge an icon with no number (a status spell).
- Rule 5: today the sentence "HEAVY next turn" under the bandit; new an hourglass and 1.
Prototype branch `claude/ux-2-numbers`: pictures only, tests not re-pinned.

## Round 3 (the Manager's four fixes) - boards replaced
1. One heavy sign: a hammer and the blow (6), then a small hourglass and the count (1) inside the same box; when it lands this round the hourglass goes and the box turns red (coded, red state not pictured).
2. The hero's plate tells the coming hit before the roll, with the die up and with the spells open: shield 8 to 6, then 8 to 7 with the Mana face (+1 mana-armour, minus the rat's drain), 8 to 6 with the skill. For this I gave the rat a blow of 5 in my harness. With a blow of 2 the meter did not move, and the rule is: armour first cuts every blow by a flat 78% of itself (here 3, armourMeterFlatCut), and only what is left drains the meter. A 2 is under the cut, so it takes nothing, and the Mana face's 8 to 9 then also "includes" the rat's 2 (soaked to 0). One reason; Core confirms or corrects.
3. Both plates' tops on one line (the foe plate keeps the height of the one with its marks line).
4. Purge: the game's own sign for cleansing, the antidote, in place of the hand.

## Round 4 (the Manager's leftovers)
- `stopped-blow-shield.png`: the rat's 2 is stopped whole by the armour (net 0, raw 2): its box keeps "2" and gains a small shield. The bit comes from `_expectedHit` (raw above 0, net 0 and nothing taken from the meter: the flat cut alone stops it), no Core change needed.
- `landing-round-red-box.png`: left, the round the bandit winds up (hammer 6 and hourglass 1); right, the next round, when it lands: no hourglass, the box turns red, and the shield mark on the rat (a blow of 2 against armour 4).
- `purge-icon-spells.png`: Purge wears the sign of the antidote ring (the bandage cross); the pixel antidote picture I used first did not draw in the list.
