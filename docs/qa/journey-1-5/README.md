# The first five floors, screen by screen

Real screens of one new climb (seed 681102426, a Dwarf Kindler: the hero the
game lights first), in French, 384 x 832, with a beginner's own health and
numbers. Played on the coming versions put together on 26 December 2026:
`claude/ux-2-leftovers`, `claude/core-beginner`, `claude/core-attack-told` and
`claude/ux-3-cards-519` (8599c41a7), merged in a branch thrown away since.

Fights were played by a simple rule: reroll once a blank, a guard or a mana
face, then confirm. Practice was skipped. Taps are counted from the choice of
the people; the inside of each fight is counted, not shown. Vica's first bubble
("Touchez le drapeau pour combattre") had already been read when screen 5 was
taken.

- `A1` to `A8`: the journey, 45 screens.
- `B1`, `B2`: one ordinary fight, moment by moment. The same hero on floor 6,
  against two foes. This climb had no floor with two foes so early, so its seed
  was changed to 239 there, and the hero starts hurt (22 of 40) for the spell and
  the potion to have a use.

## The same climb on the direct path (`claude/qa-direct-kill` 5173cc1d4, page of UX-3 a68befea0)

Same seed, same hero, same choices, same rule in the fights. The foes, their
health, the failed test (a 2) and the length of the five fights came out the
same. Picture: `C-before-after-522.jpg`.

| From the hero choice to floor 5 cleared | Before | After |
|---|---|---|
| Taps | 115 | 110 |
| of which outside the fights | 38 | 33 |
| Screens | 45 | 40 |
| Screens that ask nothing | 22 | 17 |
| From the flag to Roll, floor 1: taps | 3 | 2 |
| From the flag to Roll, floor 1: seconds of game time, pressing at once | 2.5 | 2.5 |

The seconds do not move: the page was reading and a tap, not waiting. Time spent
reading was not measured.

The hard cuts of the old journey:

1. **The page before the fight** (5 times): gone.
2. **The flag tapped twice** (3 times): still there. The first tap is neither
   a choice nor news: the flag says "Combattre, Soldat Blanc" at rest, the tap
   says "Prochain : Soldat Blanc, Touchez encore pour combattre". One tap
   would do: 3 taps and 3 screens less here.
3. **Two styles of floor**: still there. Floor 2 (after floor 1's loot) and floor 5
   (after the talk) still open on the old floor page.
4. **"Sudden event" after a door that was just chosen**: still there.
5. **The same thing twice**: worse on a cleared floor's fire. The old health
   band, "Etage 2 vaincu" and the coins are drawn over the new back arrow and floor
   number, and the health is told twice (32 / 34).

The hero is drawn in all five fights, and so is every foe, the Elite of floor 2 included.
In the fight the notes button lies under the phone's status bar, and the die's
swap mark touches the "i" beside it.

## Again on the finished direct path (2.10.523, `claude/ux-3-direct` 0b2ac6997)

Same seed, hero and choices. The foes and the failed test (a 2) are the same.
The fights were played a little differently (the die's words changed, and the
script reads them), so only the taps outside them are compared. Picture:
`D-before-now-523.jpg`.

| From the hero choice to floor 5 cleared | Before | First try | Now |
|---|---|---|---|
| Taps outside the fights | 38 | 33 | 28 |
| Screens | 45 | 40 | 35 |
| Screens that ask nothing | 22 | 17 | 12 |
| From the fire to Roll: taps | 3 | 2 | 1 |

Gone: the page before the fight, the flag's second tap, the old floor page
before a fight, the Level Up's second confirmation, the health told twice.

Left, both caught by `qa_direct_path_test`:

1. **The flag has no words** when the fire is reached by climbing (after the loot, or
   from a cleared floor): no "Combattre", no foe, no "DEX 65 %". Leaving the
   Tower and coming back shows them. The flag keeps the room measured on the
   page before (`towerContentFoot`).
2. **A test still to roll** ("Revers") still opens over the old floor page.

"Sudden event" after a door just chosen is still there (2.10.524).

Both were fixed the same day (2064e191e): the flag says its fight on arriving, the
test comes over the fire. Checked by the guard and by hand on floors 1 to 3.
