# The Tower's transitions: proposals (UX, no code, no PR yet)

Asked by the Manager for the user. Pictures: `docs/ux-shots/round-transitions/`.
Each picture has two rows at 360 x 780: **today** (real frames, taken from the
running app 0 / 150 / 300 / 600 ms after the tap, on the test clock) and the
**proposal** (a mock-up composed from the same real frames, not the app).
Regenerate with `make_strips.py`; the capture tests are kept as `capture/*.txt`
(they are not in `test/`, so nothing runs in CI).

Measured (real frames): pictures 1 to 6, 7, 8, 9, 10, 10b, 12, 13, 14, 15.
Picture 11 is the setting. The second pass (v2.10.113, 3 December) added 7 to
15. **Still not measured**, and why: the boss phase (the test hero falls in four
rounds against the 113-HP Legate's Champion, so the phase threshold is never
reached, and I will not change a number to force it; a Core test hook would
fix it), the gear-replace question in motion (the test table opened a supplies
pouch, not gear; its swap is the same step swap as picture 8, and its layout is
`docs/ux-shots/round-gear/gear-replace-step-built.png`), and the weather
change itself between floors 10 and 11 (the sky is drawn from the floor's seed;
the test seed rained on both; the plate and header change measured in picture
12).

## What exists today

- Screens move on plain `MaterialPageRoute` (start, floor, fight, end, Level Up).
  The look is the platform's default (Android: zoom and fade up, iOS: slide).
- Inside the floor screen the steps (doors, check modal, gear question, oath,
  pouches, cards, stat pick) are one long conditional: each step is **swapped in
  place**, no `AnimatedSwitcher`, no fade.
- The only authored motion is the ladder's head step (1000 ms, a tap skips it,
  nothing waits on it), the spoils view's `disableAnimations` check, and the
  dice throw.
- Nothing in the Tower reads Reduce Motion except those two places.

## The moments, one by one

### 1. Start screen -> floor (picture `s1`)
- **Today (measured):** tap "Continue the climb": at 150, 300 and 600 ms the
  screen is the petal loader (`InkLoading`: petals and a ring), then the floor.
  The header flickers; the rail, the one thing the player knows, is absent.
- **Wrong:** a wait with nothing to read; the place is lost for a moment.
- **Proposal:** the floor's frame (header, rail, snow) is up at once, filled
  from the saved run; its content fades in over 200 ms. The loader only shows if
  the data really is not there. This also covers **resume after a kill**: the
  rail opens on the saved floor, never a blank.

### 2. Doors -> the door's step (picture `s2`)
- **Today (measured):** tapping "Go through" swaps the three doors for the
  step in one frame; the rail stays (good). Foe sprites pop in at about 300 ms.
- **Wrong:** a hard cut; the door you chose vanishes, you do not see it open.
- **Proposal:** the chosen door's card grows into the step's header while the
  other two fade (220 ms); the step's content fades in under it.

### 3. Pre-fight card -> the fight board (picture `s3`)
- **Today (measured):** "Enter Battle" shows the board at once; at 0 ms a panel
  is half laid out (a stray frame), the card is gone at 150.
- **Wrong:** a hard cut, a flash of mid-layout.
- **Proposal:** the foe panel drops in from the top and the hero panel rises from
  the bottom as the card fades (250 ms). Frame 0 is the card, never a half layout.

### 4. Floor -> pre-fight card (picture `s4`)
- **Today (measured):** the default route; by 150 ms the card is up; the hero
  and foe sprites pop in between 150 and 600 ms.
- **Wrong:** the floor number and the rail vanish (the fight header repeats the
  floor in small type only).
- **Proposal:** one ink wipe left to right (260 ms) with a torn edge, the
  header's floor chip carried over. Cheap: a `PageRouteBuilder`. Sprites fade in
  with the card, not after.

### 5. Pouch chosen -> its cards (picture `s5`)
- **Today (measured):** the three pouches are replaced by the opened stack in
  one frame; the snow keeps falling, nothing opens.
- **Wrong:** the best moment of a floor (a reward) is a cut.
- **Proposal:** the chosen pouch scales up and opens, the cards fan out of it
  (320 ms); the other two pouches fade.

### 6. Card taken -> the tab it changed (picture `s6`)
- **Today (measured):** tapping a card enlarges it at once; Take applies it with
  no sign of where it went.
- **Wrong:** the player cannot tell that the gear tab, the dice tab or the stats
  changed.
- **Proposal:** the card shrinks and flies to the Stats, Gear or Dice tab (380 ms)
  and the tab pulses once. A tap skips; the tab's badge stays.

### Fight beats, first view (superseded by 10, 10b, 15 below)
- **Today (measured):** Roll greys the button at 150 ms, the die shows at about
  300 ms and lands after 600 ms. The rest is from the fight files.
- **Wrong (to confirm with frames):** the round start, the enemy's turn and a foe
  falling are not announced by the board; the boss phase is a text change.
- **Proposal:** a one-line banner per beat over the board ("Round 2", "Choir
  strikes", "Warden falls") for 400 ms, tap skips, each with the tower's ink
  stamp. Needs the fight to announce its beats (see "From Core").

### Win to climb, first view (superseded by 7, 8, 12 below)
- **Today:** the fight pops its route, the floor screen builds, spoils appear;
  Level Up is a pushed `MaterialPageRoute` (the main game's screen) and pops back
  to the cards. The ladder's head steps 1000 ms after the cards open, tap skips.
- **Wrong:** the Level Up is a full screen change in the middle of a floor; the
  weather change between floors is an instant sky swap with the new floor.
- **Proposal:** "Floor N cleared" stamps over the board for 300 ms as the fight
  closes; the Level Up slides up as a sheet over the floor (the floor stays
  visible under a dim) and the new floor's sky cross-fades during the head's
  step. Keep the 1000 ms step (nothing waits on it), shorten to 600 ms.

### 9. Death or the top -> end screen -> tally -> marks -> climb again (picture `s9`)
- **Today (measured):** a replacement route; the floor is the end screen by
  150 ms; no numeral or rail is carried.
- **Wrong:** the run's last number, the thing the player came for, is not
  followed from the floor to the end card.
- **Proposal:** the floor darkens, the floor number grows large and settles into
  the end card's "Floor N" line (360 ms). "Climb again" reuses the rail's wipe
  (picture `s4`). The picture's numeral is a stand-in (the test run's floor
  differs from the end card's).

## Second pass: measured moves

### 7. Floor cleared -> Level Up (picture `s7`)
- **Today (measured):** with a pick owed, "Continue" shows the petal loader at
  300 and 600 ms, then the main game's Level Up screen: a **cream page** with a
  red ribbon, inside a dark Tower. It is a full screen change (a pushed
  route). Taking a pick leaves the same screen up (the next pick, 3 owed here;
  a radar chart appears in one frame); the last one pops to the cards.
- **Wrong:** a bright cream screen after the dark Tower, a loader before it, and
  the floor under it is gone.
- **Proposal:** the Level Up rises as a sheet over the floor, which stays
  under a 45 % dim (300 ms); popping it lowers the sheet. Same screen, same
  picks, no loader (its data is already there).

### 8. Confirm -> the next step; the gear question (picture `s8`)
- **Today (measured):** Confirm on the spoils swaps to the next step in one
  frame (here the floor's foes); sprites and icons pop in over 600 ms. The
  gear-replace question is reached the same way (not captured, see above).
- **Wrong:** a hard cut between two steps of the same floor; icons arriving late.
- **Proposal:** the new step fades in with a 24 px rise (240 ms); sprites are
  ready before it shows (preload the floor's sprites while the spoils are open).

### 10. The fight after the first roll: your hit, the foe's answer (picture `s10`)
- **Today (measured):** Confirm sends the aim line across (about 150 to 450 ms);
  the damage floaters rise, the foe answers (-3, -3 +4), the Roll button stays
  grey until about 750 ms. The turn is readable by the figures but has no
  words, and nothing says it is now the foe's turn.
- **Wrong:** a quick player misses the answer; the grey button looks broken.
- **Proposal:** a one-line ink banner for the enemy's turn ("The Choir strikes",
  400 ms, tap skips) while the button greys; no change to the timing.

### 10b. A foe falls, Victory (picture `s10b`)
- **Today (measured):** the last blow lands; the foe fades by about 900 ms;
  the whole bottom half is replaced by one red "Victory / Return" bar. Return
  pops straight to the floor's pouches in one frame.
- **Wrong:** the win has no beat; the board vanishes on Return.
- **Proposal:** "The foe falls" for 400 ms, the Victory bar rising under it;
  Return fades the board into the floor (one frame of the spoils' stamp,
  "Floor N cleared", see 12).

### 12. The climb: Confirm on floor 10 -> floor 11 (picture `s12`)
- **Today (measured):** the spoils step is replaced by floor 11 in one frame:
  new plate, header, a merchant card; the rail head is on 11 at once, icons and
  the merchant's portrait pop in between 150 and 600 ms. The ladder's 1000 ms
  step happens on the rail, nothing waits on it.
- **Wrong:** the band changes (the Lower Stairs to the Middle Halls) with no beat.
- **Proposal:** a "Floor 11 - The Middle Halls" stamp over the cross-fade (500
  ms, skippable) while the plate and sky fade; the rail step keeps its 600 ms.

### 13. End screen -> marks shop (picture `s13`)
- **Today (measured):** a plain pushed route; the shop is the full-screen
  default look, at 150 ms already. The "Climb again" button swaps to the floor
  and its first step (a shortcut card here) with the picture popping in over
  300 ms.
- **Proposal:** the shop is a sheet sliding in from the right over the dimmed end
  card (260 ms); Back slides it out. "Climb again" uses picture 4's wipe.

### 14. After the app was killed in a fight (picture `s14`)
- **Today (measured):** tapping The Tower lands directly on the end card: "You
  left the fight: it counts as lost", marks already banked. There is no
  start screen first and no warning.
- **Wrong:** the player opens the Tower to continue and sees a defeat.
- **Proposal:** the Tower start screen opens first with a banner, "You left the
  fight (floor 4), it counts as lost", and a button "See what you earned" that
  opens the end card (a rules question for Core: it is the same outcome).

### 15. A defeat inside the fight (picture `s15`)
- **Today (measured):** the board collapses to the stage with one red "Face what
  comes" bar and no words about what happened.
- **Proposal:** the board darkens and a banner says "You fall on floor N" for
  400 ms before the bar; the bar is the same.

### 11. Where the setting would sit (picture `s11`)
`Settings`, in the Combat group, under "Combat effects": a three-way row
"Tower transitions: Full / Short / Off", the same segmented control as the Aimed
shots row ("Normal / Slow / Off"). The picture inserts the row into the real
settings screen (shifted below it); it is not built.

## Rank by value against cost

| # | Move | Value | Cost | Budget |
|---|---|---|---|---|
| 1 | Skeleton floor on entry and resume (1) | high: removes the one real wait | low: layout order and a fade | 200 ms |
| 2 | Pouch opens (5) and card flies to its tab (6) | high: the reward moment | medium: two small animations | 320 / 380 ms |
| 3 | Door opens into its step (2) | medium-high | low | 220 ms |
| 4 | Fight beats banners (7) | high | medium, needs Core's events | 400 ms each |
| 5 | Floor number carried: floor, fight, end (4, 9) | medium | low | 260 / 360 ms |
| 6 | Pre-fight card -> board (3) | medium | medium, shared fight files | 250 ms |
| 7 | Level Up as a sheet, climb sky cross-fade (8) | medium | medium-high | 300 / 600 ms |
| 8 | Floor -> fight ink wipe (4) | low-medium | low | 260 ms |
| 9 | Level Up as a sheet (7), marks shop as a sheet (13) | medium | medium | 300 / 260 ms |
| 10 | Resume-after-kill start screen (14) | low | low, needs Core's call | 300 ms |

The fight beats (7 above, now 10, 10b, 15) rank 4: the measured frames show
the figures already tell the story; the banner adds words, not logic.

## Rules for all of them

- **Budget:** nothing the player waits on over 400 ms; the ladder's 1000 ms step
  stays only because nothing waits on it.
- **Skippable:** a tap anywhere completes the running transition (the ladder
  already does this; the same `Listener` drives a shared controller).
- **Reduce Motion:** `MediaQuery.disableAnimations` turns every move into a
  100 ms cross-fade, no flight, no wipe, no banners' motion (they show in place).
- **OFF switch:** one setting, "Tower transitions: Full, Short, Off", read by one
  helper (`TowerMotion`), default Full. "Off" is the behaviour of today.
- **Sheets over snow:** unchanged; a tooltip in the event sheet over the snow
  throws a render assertion, so these moves use no tooltips.
- **Back button:** a transition in flight is cancelled by Back, which acts as it
  does today.

## From Core (nothing here changes a rule or the step order)

- An explicit `step` on the run (doors, check, gear, oath, pouch, cards, stat
  pick, cleared) so the floor can animate on a change of step, not on a rebuild.
- The fight announcing its beats with a timestamp: round start, aim, roll landed,
  enemy acts, foe down, boss phase.
- "Floor cleared" data (hp gained, level gained) available when the fight pops,
  so the stamp can carry it.
- The saved run's floor and weather readable before the tower data loads (for 1).

## What I need to go further

Your pick of the order above. I would start with 1, 2 and 3 (one PR, low risk),
then 5 once Core's events exist. A second capture pass would measure Level Up,
gear replace, the climb, the marks shop, resume and the fight beats.
