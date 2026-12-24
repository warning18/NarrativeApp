# Does the Tower look like one game? A look audit

25 December 2026, on main 2.10.473. Asked by the user ("check consistency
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

Not pictured, read in the code only: the merchants' stalls and the store's
dialog, rest / forge / shrine, the hero's four tabs, the settings page, a
victory with a boss, the Green Descent's stops. Treat the lines about them
as "to check on a picture".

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
