# Hand check of the new fight page (2.10.457 the header, 2.10.458 the dice sheet, 2.10.459 the scene)

Ready, not begun: the Manager calls it. Story fights must stay as they are. No aim line: the user said so again on 23 December 2026.

| Version | Look at (the numbers below) |
|---|---|
| 457, the header | the title and the floor whole on a short phone, every button of the top row, the trophy in the menu; then 10 and 11 |
| 458, the dice sheet, still under the old plates | 3, 6, 9, 10, 11, and the hero's bar of 2 |
| 459, the scene | all of them again, 1 to 11 |

## The saves

`QA_SAVES=<folder> QA_SAVES_SEEDS=150 flutter test test/qa_tower_make_saves_test.dart` writes one save a situation and a calling, each one step before what has to be
seen, on the bot's own climbs. `qa_tower_hand_test.dart` opens them (`QA_HAND=<folder>/<name>`). Made again on the branch under check, so they follow its rules.

| To see | Save | With |
|---|---|---|
| One foe | `*_tower_1foes`, `*_descent_1foes` | all five callings: Fury, ink, Edge, Fire, Aim |
| Two foes | `*_tower_2foes`, `*_descent_2foes` | long names at 360 px (#1766) |
| Three foes | `*_tower_3foes`, `*_descent_3foes` | plates, names, who is aimed at |
| Bosses | `*_tower_boss10` to `boss30`, `*_descent_boss6` to `boss24` | the whole die and its number (#1764), a wind-up, a second phase |
| Clan fighter | to be made once the fighter is in | |
| Merge, oath | `*_merge`, `*_oath` | the moment before a fight |

## Sizes

412x860, 360x740, 360x640 and 320x640, English and French, text 1.0; text 1.3 at 360x640.

## What to look at, in each

1. Each foe: name whole or cut with "...", health and its number, shield, its coming blow, its afflictions.
2. The hero: the same, and the calling's bar with its arts.
3. The die: whole, its name and its number readable, before and after a hold; the hint never on them.
4. Aim at each foe in turn: is it clear who is hit, and for how much? Gold brackets on the figure, the ghost on the bar, and from 459 the ring at the feet and the gold plate; no line.
5. All afflictions on one foe, more than the row holds: is "+n" there, and does it open?
6. The foes' turn: which foe acts, with which die.
7. A wind-up: seen without Perception, and gone once broken.
8. A big hit, a heal, a kill, a victory, a death: the numbers sit on the right figure.
9. Spells, potions, the "i" sheets, Vica's lines: open, readable, closed again.
10. Close the app in the fight and come back (2.10.436).
11. One story fight, picture against picture with the version before: nothing moved.
