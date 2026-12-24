# The new fight page, state by state

24 December 2026, `claude/ux-2-colossus` fae0392b6 (main 2.10.460; UX-2 has fixed 1 and 5 since, in 93215e4f9), 360x800,
English, real fonts and art. Taken with `test/qa_fight_page_stills_test.dart`
(branch `claude/qa-fight-page-pins`).

- `new-and-today.png`: twelve states on the new page (top) and on today's
  (under it).
- `statuses-blows-elite.png`, `weather-and-floors.png`: the whole set on the
  new page.

## Wrong

| # | What | State |
|---|---|---|
| 1 | No spell can be cast: the list opens above the screen | the cause is told to UX-2 |
| 2 | Chill and Shock show "1048576" | fixed after this head, says UX-2; to check |
| 3 | "Your turn" is missing while Roll waits, and shown once the fight is won; "Foe's turn" shows during the hero's own blow | same |
| 4 | A foe's health on its plate drops before the blow lands | same |
| 5 | A tap that closes the foes' throw carries over to Roll | the cause is told to UX-2 |
| 6 | A full Fury that overflows: "OVER" and the die's word lie over one another | open |
| 7 | An Elite's name is cut before the foe's own name; nothing says Elite | open |
| 8 | Floor 5, three foes: the outer plates are cut by the screen's edges | open |
| 9 | Floor 15: the dust still falls over the die and the buttons | open |
| 10 | Three foes: over a lantern, a banner or the snow the plates are hard to read, being half see-through | open |

## What today's page shows and the new one does not

In the order a player would miss it.

1. **The heavy blow to come, a turn ahead with its damage**: "Big hit! -8,
   next turn". The new page has a white hourglass with no number; the number
   comes only on the turn it lands.
2. **What a foe is weak to (x3) and, once tried, what it resists (x1/2).**
3. **The name of a foe's next move** ("Plague Bite -3", "Void Drain -3"): the
   new page has one skull for both.
4. **What the die's face does**, at the first tap ("Attack: Deals 4 damage"),
   and the face's name.
5. **The hero's Dodge, Critical and Block odds.**
6. **The size of the blow** beside each bar ("-8"): the new page has "90 -> 82"
   and leaves the sum to the player.
7. **The hero's armour when it is 0**, and the calling's meter on the hero.
8. **The floor's number** and the place's name.
9. **The fight-wide marks**: the ground, the weather's effect, the momentum
   (0/3), the round and the log.
10. The hint line ("Drag a die onto a fighter..."): nothing says that a foe can
    be tapped to aim, or a die to be kept.
11. A win says "Victory! Return"; the new page just leaves.

## Fine

A resumed fight starts again as it was. A target can be chosen among three
foes by its plate or its figure. Rain, snow, dust, ash and fog stop above the
strip in a real climb (floor 15's own dust does not, see 9). The feet stand on the floor on every plate,
with one foe and with three.
<<<<<<< HEAD

## The final sheets

24 December 2026, real app: the fights on 258555b31 (the frozen head), the giants on the
release branch 20e360841 with `claude/ux-3-giants-e` d06fa7c53 (floor 10 from a real climb); no
debug ribbon. `final-fights-*` (one, two and three foes, an Elite, a heavy blow
announced and landing, after the foes' turn, the Descent) and `final-giants-*` (the
six giants, a change of phase and the turn after), each in English and French, at
360x800 and 360x640. Made with `QA_STILLS_ONLY='^0-|^2-|^3-|^g-|^h-25'`.

`icon-sizes-*`: the icons before (4c0e5c17c) and after (4c0e5c17c + the repo's
icon scale, b98fa1327): one fight, one giant. Every mark still reads. The cup and
the plaster look small in their rings; the armour's icon is not in these scenes.
=======
>>>>>>> origin/main
