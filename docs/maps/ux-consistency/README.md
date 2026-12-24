# Does the Tower look like one game? A look audit

24 December 2026, on main 2.10.473. Asked by the user ("check consistency
across the different UX"); this is the look half, Cleanup has the words and
the behaviour. Pictures only: no code changed.

## How it was done

- Fresh stills of the real app, not the old ones in `docs/ux-shots`: QA's
  flow walk (`test/qa_tower_flow_walk_test.dart`) for nine floors of a climb
  at 360x800 in English and four floors at 360x640 in French, plus the
  picture tests of the oath, the Level Up, the Heat, the end and the marks.
- The new fight page from `claude/ux-2-round3b` and the giants' page from
  QA's `claude/qa-fight-page-pins` (the skills tool does not reach the
  giant on `claude/ux-3-giants-b`, so the giants' stills are a day older).
- A read of the code for what the stills do not show (which button widget
  each screen uses, the colour tables, the pop-ups' ways of closing).
- Five sheets, each tile cut from a still and named after its screen:
  `sheet-buttons.png`, `sheet-panels.png`, `sheet-icons.png`,
  `sheet-popups.png`, `sheet-bars.png`.

A second pass (same day) pictured what the first had only read in the code:
the door and the creation, the hero's four tabs, the market, a stall, the
store's pop-up and the smith, the Green Descent's ways down, a stop and its
won end, and the settings: `sheet-more-screens.png`. Still not pictured: a
giant's victory (its page is not on main and the tools stop before the
fight), the Descent's store by the fire (the walk met no trader), and a
shrine (no screen of that name; the clans' temple is on the first sheets).

## What a player would notice, most first

Work: S = a few lines in one file, M = one widget and its call sites,
L = several screens. "Rule" is the version I would keep.

| # | What differs | Where | Rule | Work | Owner |
|---|---|---|---|---|---|
| 1 | **The main button has two faces.** A skewed plate with serif small capitals (Fight, Place it here, Face it, Open, Climb again) and a flat rectangle in the pixel font (Take, Equip, Confirm, Continue the climb, Swear, Take the stair, Sign). Both stand on one flow: Take is flat, Change the hand beside it is skewed. | sheet-buttons, first group. 22 call sites of the skewed `InkButton`, about 30 raw Material buttons in `lib/screens/tower/` | One of the two, the user's pick. The flat one is on more screens and on both new fight pages; the skewed one is the Tower's signature. A fair split: skewed for "move on" (Fight, Climb), flat for "take this". | L | UX-3, user decides |
| 2 | **The second choice has five looks**: a white line in the pixel font (Reroll, Take the door, Refuse, Change), a gold line in serif (Leave them), a skewed black plate (Change the hand, Let the die decide), gold words in the pixel font (Not now, on the cards), gold words in serif (Not now, at the oath), grey words (Change, on the gear). | sheet-buttons, second and third groups | A white-line button for a real second choice; one style of text line for "skip": gold, one font. | M | UX-3 |
| 3 | **Health is shown six ways**, and its number is written four ways: "29 / 29", "29/29" in the bookmark, "200→197 -3" on the new page, "34 » 29 / 34" in today's fight. | sheet-bars | The new fight page's plate (thin bar, number over it, "→" for a preview) for fights; one band for the Tower's pages (the red tag after a fight and the thin bar at the bonfire are the same information). | M | UX-2 for the fight, UX-3 for the pages |
| 4 | **Gold means three things, and "chosen" has three colours.** The aimed foe has a gold line on the new page and a red one today; a held card is red, a chosen calling gold, a lit clan card white. Gold is also a link, a "keep" button, a win and "next loot". | sheet-panels (plates), code | Gold = chosen or aimed, everywhere; red = the action and danger; white = neutral. | M | UX, with UX-2 and UX-3 |
| 5 | **Pop-ups have six frames and close six ways**: a button (Vica), "Tap to close" (arrival), "Tap to continue" (sudden event), only a choice (event), two buttons and a text line (gear), by themselves (the roll, the notice); the bookmarks have the only X; the store's dialog has a wood or iron frame. Corners run from square to 14. | sheet-popups, sheet-panels first group | One frame (black, white line, one radius) and two ways out: a button when there is something to decide, a tap anywhere when there is only something to read, said the same way. | L | UX-3 |
| 6 | **Three fight pages side by side**: today's slanted ink panels, the new page's small dark plates, the story fight's blue pixel frames with an orange line. Reroll and Confirm are square on two and round on the giants'. | sheet-panels (plates), sheet-buttons | The new page for the Tower and the Descent (decided). The story fight is its own style until someone decides otherwise: say so. | none now | UX-2 |
| 7 | **Two fonts for the same kind of words.** Titles are serif small capitals; button labels and small tags are serif on some screens and the pixel font on others ("Change" exists in both on two neighbouring screens). The new fight pages use the pixel font throughout. | sheet-buttons | Serif for titles and prose, the pixel font for buttons, numbers and tags. | M, goes with 1 | UX-3 |
| 8 | **A red bar that is not health.** The Trial's chance to pass ("80%") is the same red bar as health. | sheet-bars, second group | Another colour for a chance (the paper white, or gold). | S | UX-3 |
| 9 | **The potion is a square button in today's fight and a round one on the new pages**; the leave button has two icons (a pixel sign on the floor, a Material arrow at the market). Health, armour, coins and dice each have four to six different signs across the screens. Marks have one: the model. | sheet-icons, code list | One sign per thing, the painted one where it exists. | M | UX, Art for missing signs |
| 10 | **Rarity colours come from six tables**, and the Tower bag's gear borders look to be always grey: it asks for "Rare" with a capital and the table knows "rare". Read in the code, not seen on a picture. | `lib/screens/tower/tower_inventory.dart:77,259`, `lib/widgets/ship_yard.dart:19` | One table (the Tower's halo tints). Check the bag on a phone first. | S for the bag, M for one table | UX-3; Core if the ids' case is theirs |
| 11 | **"Got it" is green** in Vica's bubble, the only green button of the Tower, on a cream bubble with a brown line unlike any other pop-up. | sheet-buttons, sheet-panels | Keep the bubble (it is a voice, not a dialog); the button in the Tower's ink. | S | UX-3 |
| 12 | **Buttons that cannot be pressed** are slate grey (Take), dark ink (skewed buttons) or dim red (the Descent's Go). | sheet-buttons, code | One: slate grey. | S | UX-3, Maps for the Descent's Go |
| 13 | **Before the fight, the die's row has an empty square** where the giants' branch shows a die. Either the Lucky Die has no picture or it did not load in the still. | sheet-icons, Dice | A picture for every die. | S | UX-3 to check |
| 14 | **Text sizes**: 25 different sizes are written by hand in the Tower's screens (8 to 64), the smallest at 8 on the skill placing page and an oath line. | code | The theme's sizes; nothing under 10. | M | UX-3 |

## What the second pass added

- **The store's pop-up is a seventh frame**: a silver pixel frame round a
  cream mat, with "Buy" flat red and "Back" as a gold line. The stall itself
  has a wood frame, round rows and a brown-line "Leave", a sixth look for a
  second choice. The frames in wood, iron and silver are a decision
  (`docs/art/ART-DIRECTION.md`): keep them as the stalls' own material, and
  bring only the buttons inside to the rule. Goes with 2 and 5. UX-3, M.
- **At the smith, every face that can be recut is a red button**: red is no
  longer "the one action of the screen". Rule: white-line rows, red for the
  one that confirms. Goes with 1. UX-3, S.
- **The hero's tabs** light the chosen tab in red (rule 4 says gold) and
  carry the Tower's only X. Health there is a ring with "34/34": a seventh
  way (goes with 3). Gold is also a skill's name on the die's list: a fourth
  meaning for gold (goes with 4). UX-3, S each.
- **The creation** has its own kit (round grey chips, dotted lines, round
  arrows, gold for the chosen calling, a full-width flat red button). It is
  one screen, seen once a climb, and it is consistent with itself: low on
  the list.
- **The Green Descent's "Go down"** is flat like one family and serif like
  the other, and dims to a dark red when it cannot be pressed. It is Maps'
  own widget (`descent_map_view.dart`): it takes whichever button the user
  picks in 1, and the slate grey of 12. Maps, S.
- **Settings** are in the app's light theme, as said: on purpose.

## The Lucky Die's empty square

Not a fault of the game. Every die has its picture
(`assets/visuals/dice/die_d4|6|8|10|12_bone_44.png`, and the game's 36 dice
have 4, 6, 8, 10 or 12 faces). The walk took its still on the page's first
frame, before the pictures were decoded: the foe's niche is missing on the
same still. A picture taken on a settled page, with a six-faced die, shows the bone
die in its slot. The die icon seen on the giants' branch is the opposite case: QA's
test die has one face, no picture exists for it, and the row falls back to a
Material die. No real die can do that today; a die of another size would.

## Mock-ups for the user's decision

`mockup-rules.png`: rules 1, 2 and 5 drawn over four real stills (floor,
reward cards, gear pop-up, event), before and after side by side. They are
pictures painted over stills, not the app: the lettering is the app's fonts,
the plates are flat where the real ones have ink texture.

- Rule 1: the flat red button for "take this", the skewed plate for "move
  on" (Fight grows to the size of the other main buttons).
- Rule 2: a white-line button for a real second choice ("Change the hand",
  "Leave them"), a gold line of text to skip or go back ("Not now",
  "Change").
- Rule 5: one frame for pop-ups: black, a white line, one corner.

## On purpose: keep

- **The giants' round buttons** with their label under (the user's choice B,
  24 December, noted in `fight_colossus.dart`).
- **The original pixel style**, and Apollo colours for skills while the
  interface stays muted (`docs/art/ART-DIRECTION.md`).
- **No arrows and no dashed lines in fights**; the bar is the main readout.
- **Rarity as a shadow, not neon**; clan cards in ink and paper with the
  clan's colour as one small spot.
- **One choice a screen** at the store; **no names on the packets**;
  **double tap or swipe** to take a card.
- **The dark end screen**, the skewed plates with snow on them there.
- **Vica's bubble** as a different voice (the button aside).
- **Marks**: one sign everywhere.
- **The settings page in the app's light theme**: it belongs to the whole
  app, not to the Tower.

## Approved and not merged: counted as the target

- `claude/ux-3-tags`: the four bookmarks get a row of their own, so they no
  longer cover the title. It removes one look fault (the tags over "Floor 2
  cleared", visible in several stills here) and adds none.
- `claude/ux-3-card-names`: the hand's three names under the fan; the chosen
  one is gold, which fits rule 4 better than the white of the clan cards.
- `claude/ux-3-descent-sign`: a locked sign on the start page with a
  Material padlock where the rest of the game uses the pixel one (goes with 9).

## French and short screens

The French walk at 360x640 shows the same families and no new one. This
audit did not look for cut or overflowing text: that is the other half.

## Decided, 24 December

The user approved the rules and the mock-ups: slanted = move on, flat = take
or confirm, and the other rules of the list. They are built after the new
fight page ships, in small steps; UX-3 takes the four screens of
`mockup-rules.png`, Maps the Green Descent's way down.

`mockup-descent-go-down.png`: "Go down" as the slanted plate, slate grey
until a way is chosen (rule 12), red once one is. A picture over a still; no
code until the manager calls for it.

## Weather you can foresee (a mock-up for the user)

`mockup-weather.png`, asked by the manager for Core-2's weather review
(`docs/simulation/weather-and-events.md` on `claude/core-weather-review`):
rule A, one weather per stretch of five floors, changing after each
guardian. Drawn over real stills at 360x800 and 360x640 in English, with one
frame in French. Nothing is built; the effects and their numbers are Core's
examples, not measured.

1. The route: a small sign per stretch, the current one with a gold line,
   the next with a white one, no others.
2. The floor sheet's weather line: "Rain until floor 5, then clear", with
   one good and one bad effect.
3. The bonfire after a guardian: the new weather and the next, on the line
   and in Vica's voice.
4. A fight's special condition on the sheet before the fight, as a red tag:
   "Ambush: foes strike first" (the game's own `tower_ambush_tag`). In
   French the mock-up says « les ennemis », the word kept for the new fight
   page; the string on main still says « les adversaires ».

The bonfire frame is a floor-1 still retitled "Floor 6": its route marker
still stands on floor 1.

## Pop-ups in pixel art (asked 24 December)

- `popups.md`: everything that opens over a page, with its frame (code or
  pixel), where it is built, how it closes and how often it is seen.
- `mockup-popup-frames-1.png`: the event and the gear pop-up in six columns:
  today, Art's A, B and C (`art/pixellab-popups/` on `claude/art`), and D, the
  game's own dialog frame in wood and in iron, with Art's buttons.
- `mockup-popup-frames-2.png`: a skill's info as a bottom sheet, a notice,
  the gear pop-up in French at 360x640 and the notice at 360x640, in the same
  six columns.

Mock-ups over stills, nothing built. On the first sheet the old content is
laid back from the real still; on the second the sheet and the notice are
drawn by hand, since the game has neither in pixel art, and the skill's text
is typed again (the still drew it as blocks).

## Decided, 24 December (evening)

- **Pop-ups:** the user chose **B, dark iron**, for every pop-up drawn in
  code; those that already wear the game's wood, iron, silver or gilt keep
  theirs. `mockup-popup-iron.png` shows B on the other kinds, with Art's
  pieces from `art/handoff/popup-iron/` (`claude/art`): a skill's info as a
  bottom sheet, a one-line notice, a tooltip, and the event in French at
  360x640. `mockup-popup-frames-2.png` (all six columns for those kinds) was
  drawn before the choice and is kept as the comparison.
- **Weather:** the display of `mockup-weather.png` is approved as drawn,
  with Vica speaking only when the next weather is a hard one.
