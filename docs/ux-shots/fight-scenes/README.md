# Tower fight scenes by line-up (picture first, no code)

Files: `0_inventory.png` (today, real captures), then for each direction `A_740`, `A_640`, `B_740`, `B_640`, `C_740`, `C_640`
(columns: 1 foe, 2 foes, 3 foes, boss, 3 foes + hero + 1 ally). French, 360x740 and 360x640. Real sprites and the real
Tower scene art; the frames, bars and chips are drawn over a real capture (header and dice board are the real ones).
`r.py` / `dirs.py` regenerate them.

## Today (inventory, real captures from 432's base)
- 1 foe: wide plate, figure small at the right, name + bar + intent + marks on the plate; hero panel repeats name/bar.
- 2 foes: plates cut to "Voyou ... #1 / #2", figures tiny under the plates.
- 3 foes: names wrap on 2 lines, intent/marks squeezed, figures ~40 px.
- 360x640: panels slim, NO figures (432), odds tags in the plate's sheet.
- Boss: tall boss panel + a strip for the hero seen from behind; fine, but the plate hides the boss's head.
- Not captured: Descent, ambush (an ambush is the one-foe layout today; I assumed no special frame, not checked).

## Three directions
A. One shared stage (recommended): one frame, all figures stand on one floor line; foes right, hero and ally left;
   a slim bar under each figure; the intent chip sits above each foe's head; the aimed foe gets gold brackets and its name.
B. Comic page: the aimed foe's panel is big (62%), the others small panels beside it; heroes in a row below.
C. Two bands facing each other: a foes' band over an allies' band, figures on each band's floor, bars on the floor line.

Why A: figures stay large at 3+2 fighters and at 640 (the scene takes the room the slim panels took, so 640 gets figures back),
no panel is repeated per fighter, 3 foes + hero + ally is the same drawing as 1 foe (only the spacing changes).
B reads best for one foe but a 4th/5th fighter becomes thumbnails and the aim target changes size when it changes (hard to hit, 48 px).
C is the closest to today and cheapest, but two frames cost 8 px of gap + two borders and foes' band is shorter than the scene in A.

## Info per fighter: kept / moved / removed
Kept on screen: health bar (number only on the hero and the aimed foe), shield (a chip only when > 0), the foe's intent chip above its head,
the lethal/preview ghost on the aimed bar (435), the big-hit word (441/444 land on the aimed foe).
Moved to a tap or long press (a sheet that already exists for each): foe name (only the aimed foe shows its name; others by tap), level bars,
role icon, weaknesses x3/x1/2 marks (shown in the aim sheet and lit only when the held die matches), status icons (a dot with a count; full list in the sheet),
the (i) button (long press on the figure), the hero's dodge/critical/block tags (long press on the hero; already in the plate's sheet under 700 px since 432).
Header row: the six buttons become one line: objective 0/3, one "Terrain · Météo" chip (opens battlefield, weather and snow in one sheet), and the retreat flag.
Removed: the hero's "Vous" panel title (the hero is the figure on the left with its bar), repeated names on the hero/ally plates, the foe #1/#2 suffixes.
Ally (clan fighter test case): small die tile beside its bar, not tappable (not one to keep), plate lit only for its blow.

## Kept as asked
Ink frame and Apollo palette, 48 px aim targets (the figure plus its bar make the target; drag a die onto a figure), the best-face ring (on the die board, untouched),
432's short-phone rules (dice board keeps its room; the kept strip carries the hint), room for 435's preview, 441 and 444 on the aimed foe's bar and head.

## Art needed
A: nothing (a floor line per band is already in the scene art). B: nothing. C: nothing. For the ally: one standing figure per clan (already listed).

## Open points to settle with UX-3 (asked, no answer yet)
The constraints they met in 432 beyond what is in the diff: odds tags under 700 px, the dice-board room, the kept strip hint, FR overflow at 360.

## UX-3's constraints (received after the board; folded in)
- Heights: towerTagsUnderH = 700 (full panels with figures at 700+, slim without figures under); foe panel 128 lone / 184 several; hero 142; under 700 foe 96 (84 under 620), hero 90, no odds tags, the hint moves into the Kept strip (min 40, 3 lines) only when it says it. Phones: 360x780 FR, 320x640 FR text x1.3, 412x915; dice board keeps room for the die cube + hint at 320x568 (#1141).
- Three foes: plates about a third wide (<135 = narrow): plain name on 2 lines, role icon, one row of marks (FittedBox).
- Taps: 44x36 text buttons, 48 primary; the foe's die chip 26-34 square in a 2 px padded opaque detector; header tabs reserve 160 dp at the right of the title (nothing under them).
- Guards: ux_tower_short_board, ux_tower_targeting (odds plates; foe_blow_preview on the foe's bar), ux_tower_tabs_header, fr320_words, tower_cards, season_layer (wrap new text in InkSeasonBehind), tower_keys (tower_*, foe_die_chip_*, die_tile_*, fight_roll), fight_read (number under a foe's bar = its die), core_words_story, boss_scene, tower_anchors (every fighter has a FigureAnchor), contrast 4.5:1 for calling words.
- Coming: 441 swaps the foe's "?" die chip for a big-hit sign; 445 hides the top row and the "?" on floors 1-2 of a first climb; the manager asked UX-3 not to restyle the layout meanwhile.

What this changes in my boards: (1) the foe's intent chip is the foe's die chip (keep its key and 26-34 px size, not my small "ATQ 6" tag; 441 replaces its "?"). (2) The header row stays where the tabs are (160 dp reserved right of the title); my one-line header must keep that reach. (3) The odds tags have no place under 700 px today (in the plate's sheet); direction A keeps them there. (4) Direction A removes the slim/tall split: one scene height per phone (610 px at 740, 495 at 640 in my drawings, 2x), so ux_tower_short_board / targeting guards would be rewritten, not just adapted: a cost to count. (5) Each figure needs its FigureAnchor and the 48 px target = figure + its bar.
