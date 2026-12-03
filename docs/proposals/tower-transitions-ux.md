# The Tower's transitions: proposals (UX, no code, no PR yet)

Asked by the Manager for the user. Pictures: `docs/ux-shots/round-transitions/`.
Each picture has two rows at 360 x 780: **today** (real frames, taken from the
running app 0 / 150 / 300 / 600 ms after the tap, on the test clock) and the
**proposal** (a mock-up composed from the same real frames, not the app).
Regenerate with `make_strips.py`; the capture tests are kept as `capture/*.txt`
(they are not in `test/`, so nothing runs in CI).

Measured: the moves in pictures 1 to 6 and 9. **Not measured** (read from the
code only): Level Up, gear replace, the climb between floors, the marks shop,
resume after the app is killed, and everything inside the fight after the first
roll. Those are marked "code" below; I can capture them in a second pass.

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

### 7. Fight: roll, enemy turn, foe falls, boss phase (code, partly measured)
- **Today (measured):** Roll greys the button at 150 ms, the die shows at about
  300 ms and lands after 600 ms. The rest is from the fight files.
- **Wrong (to confirm with frames):** the round start, the enemy's turn and a foe
  falling are not announced by the board; the boss phase is a text change.
- **Proposal:** a one-line banner per beat over the board ("Round 2", "Choir
  strikes", "Warden falls") for 400 ms, tap skips, each with the tower's ink
  stamp. Needs the fight to announce its beats (see "From Core").

### 8. Win -> spoils -> Level Up -> climb (code)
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
