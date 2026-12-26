# Everything that opens over a page

24 December 2026, on main 2.10.473. Asked by the user: every pop-up drawn in
code should be in pixel art, like the rest. This is the list to work from.
Read in the code (searched for every way Flutter opens something over a
page); five claims were checked by hand; nothing was run. The pictures of
many of them are on the audit's sheets (`sheet-popups.png`,
`sheet-panels.png`, `sheet-more-screens.png`).

Paths: T = `lib/screens/tower/`, F = `lib/screens/fight/`, W = `lib/widgets/`.
"On tap" means the player opens it, so how often is a guess.

## The main finding

Whether a dialog has a pixel frame depends on the page it opens from, not on
the dialog.

- The theme gives every standard dialog a pixel frame cut in nine pieces
  (`FrameBorder`, `lib/theme/stitched_ink.dart:438`) only when the page's
  theme carries a frame style. Without one it is a plain box: 4 px corners
  and a 1 px line.
- The Tower's door, floor, Heat, marks, end and Descent pages carry one
  (`TowerNight`, `T/tower_look.dart`): wood on floors 1 to 10, iron on 11 to
  20, silver after, gilt once a climb is won. That is the store's silver
  frame on the audit's sheet.
- The Tower's fights and the practice fight switch the frames off
  (`frames: false`, `T/tower_fight_launcher.dart:162`,
  `lib/tutorial/practice_fight.dart:325`), and the rest of the app never had
  them. The same dialog is a plain box there.
- Bottom sheets, notices, tooltips and menus have no pixel version anywhere.

"Pixel*" below means that frame of the theme. "Code" means boxes and lines
drawn by the program.

## A. The Tower and the Green Descent

### Outside the fight

| What | Kind | Frame | Where | How it closes | How often |
|---|---|---|---|---|---|
| Floor arrival (effects, weather) | over the page | Code: black, 2 px paper line, corner 10; the picture inside is pixel art | `T/tower_arrival.dart:241` | tap or 1.5 s; "Got it" when it scrolls | most floors |
| "Floor N" banner | over the page | Code: black, 1.5 px line | `T/tower_arrival.dart:200` | tap or 0.8 s | plain floors |
| Ambush banner | over the page | Code: black band, red lines | `T/tower_popins.dart:29` | tap or 1.6 s | some floors |
| Sudden event card | over the page | Code: black, 3 px line, corner 14; pixel picture | `T/tower_popins.dart:193` | tap | some floors |
| Event to choose (trial, shortcut, parley, bargain) | over the page | Code: black, 2 px line, corner 10 | `T/tower_floor_screen.dart:2060` | only by choosing | some floors |
| The d20 of a trial | over the page | Code: black, 2 px line, corner 10 | `T/tower_check_roll.dart:150` | by itself | once a climb or less |
| "Ambush!" after a failed trial | over the page | Code: red screen edge, black plate | `T/tower_check_roll.dart:208` | tap | rare |
| Gear swap | over the page | Code: black, 2 px line, corner 10; two tiles inside | `T/tower_gear_replace.dart:26` | Equip / Leave them / Change | each gear picked |
| Clan oath | whole page | Code: a colour wash, no frame; pixel banner | `T/tower_oath_moment.dart:24` | Swear / Not now | a few a climb |
| Clan card at the temple | over the page | Code: paper sheet, 2 px black line, clan-colour top | `T/tower_pantheon.dart:350` | Back / Open | some floors |
| Gear / Stats / Dice / Spells panel | over the page | Mixed: pixel top edge (`tower_ink/ink_panel_edge.png`), flat black body | `T/tower_bookmarks.dart:292` | its tab, or the X | on tap, likely most floors |
| Next foe's plate at the flag | bubble | Code: black, 1.5 px gold line | `T/tower_foe_banner.dart:78` | a second tap enters the fight | every bonfire floor |
| "Tap the merchant" | bubble | Code: black, 1.5 px gold line | `T/tower_merchant_hint.dart:9` | opening the store | each merchant floor |
| Merchant's stall | dialog | Pixel: wooden awning, sign, posts, counter (`shop_*.png`); the middle and the Leave button are code | `T/tower_market_screen.dart:119` | Leave, or outside | some floors |
| Store: buy a good | dialog | Pixel* | `T/tower_store_menu.dart:196` | Buy / Back / outside | each purchase |
| Smith and True Cut: a die, then a face | two dialogs | Pixel* | `T/tower_store_menu.dart:238,256` | a choice / Back | some climbs |
| Blood price | bottom sheet | Code: flat black | `T/tower_blood_picker.dart:26` | a choice, or swipe | rare |
| Pedlar: buy a potion? | dialog | Pixel* | `T/tower_floor_screen.dart:342` | Yes / Go on | some floors, with the Purse perk |
| Change the hand | dialog | Pixel* | `T/tower_coin_view.dart:159` | a choice / Back | on tap |
| Banish this card? | dialog | **Code, on purpose over the theme**: black, 1.2 px line, corner 4 | `T/tower_coin_view.dart:125` | Yes / Back | rare |
| Skill info | dialog | Pixel* | `T/tower_skill_info.dart:45` | Close, or outside | on double tap |
| Spell info | dialog | Pixel* | `T/tower_spells_view.dart:109` | Close, or outside | on double tap |
| A stat explained (Level Up) | dialog | Pixel* | `W/level_up_stats.dart:283` | Close | on tap |
| Ability sheet (the radar) | bottom sheet | Code: the theme's sheet | `W/stat_sheet.dart:26` | swipe, or outside | on tap |
| A die's faces | bottom sheet | Code: flat black | `T/tower_die_sheet.dart:32` | swipe, or outside | on long press |
| Map scrap | bottom sheet | Code: flat black | `T/tower_map_scrap.dart:39` | swipe, or outside | rare (a bought item) |
| Skill fusion | a moment | No box: three cards, a ring and a ribbon drawn in code | `T/tower_fuse_moment.dart:28` | tap, or by itself | rare |
| Gamble revealed | a moment | No box: a card turns | `T/tower_rules4_views.dart:195` | tap | rare |
| Clan standing changed | notice at the foot | Code: the theme's | `T/tower_offer_view.dart:606` | by itself | each clan gift |
| Other notices (choose a boon first, perks locked, fight restarted) | notices at the foot | Code: the theme's | `T/tower_market_screen.dart:318`, `tower_marks_shop.dart:210`, `tower_start_screen.dart:240` | by themselves | rare |
| Weather tag, card and face tips | tooltips | Code: the theme's | `T/tower_weather_tag.dart:89`, `tower_place_skill.dart:207`, `tower_face_disc.dart:219` | by themselves | on tap or long press |
| Leave the climb? | dialog | Pixel* | `T/tower_floor_screen.dart:651` | Yes / Cancel | once a climb or less |
| End the saved climb? | dialog | Pixel* | `T/tower_start_screen.dart:114` | Yes / Cancel | rare |
| Start sworn to a clan | bottom sheet | Code: flat black | `T/tower_clan_rank_view.dart:274` | a choice, or swipe | once a climb, late |
| Curses in force (Heat) | dialog | **Code, over the theme** | `T/tower_heat_view.dart:304` | outside | on tap |
| A perk for a slot | dialog | **Code, over the theme** | `T/tower_marks_shop.dart:283` | a choice / Back | on tap |
| Play a practice fight? | bottom sheet | Code: parchment, 2.5 px edge, corner 18 | `W/practice_offer_sheet.dart:19` | Play / Skip | before each climb until muted |
| The creation's pop-ups (compare, details, belongings, elements, confirm, name) | 3 dialogs, 4 sheets, 1 notice | dialogs Pixel*, the rest Code | `lib/screens/race_profession_screen.dart` | buttons, or outside | on tap; which ones show in the Tower was not checked |
| Vica's bubble | over the page | Code: parchment, 2.5 px edge, corner 12, a tail, a gold ring on what it points at | `W/practice_overlay.dart:309`, `T/tower_vica.dart:203` | "Got it", or a tap on the thing | first climbs only, each line once |

### In the fight (all code in the Tower: the frames are off there)

| What | Kind | Frame | Where | How it closes | How often |
|---|---|---|---|---|---|
| "Foes' turn" banner | over the page | black, 2 px line | `W/foe_real_die_throw.dart:172` | by itself | every round |
| "Round N rolled" stamp | over the page | black, 1.5 px gold line | `F/fight_auto_roll.dart:70` | by itself | every fight with the first roll thrown for you |
| "+N" over a meter | over the page | a coloured chip | `W/core_pop.dart:77` | by itself | each gain, some callings |
| Anomaly notice (omen, then break) | notice at the top | black, 2 px gold or red line, corner 6 | `F/fight_ground.dart:618` | 2.4 s | fights with an anomaly |
| One effect; all of a fighter's effects | pop-ins | dark violet, 1 px line, corner 14 | `W/fight_effect_icons.dart:522,676` | tap anywhere | on tap |
| Foe's sheet | bottom sheet | the theme's sheet | `F/fight_cards.dart:702` | swipe, or outside | on tap |
| Hero's sheet | bottom sheet | flat black, square | `F/fight_tower_panels.dart:781` | swipe, or outside | on tap |
| Foe's die | dialog | the theme's plain box | `W/foe_die.dart:622` | Close, or outside | on tap |
| A die's face | bottom sheet | the theme's sheet | `F/fight_view.dart:1765` | swipe, or outside | on tap |
| Spell list | panel | theme surface, 1 px line, corner 14 | `F/fight_controls.dart:586` | a cast, or outside | casters, most rounds |
| Spell info; the target pickers | three sheets | the theme's sheet | `F/fight_controls.dart:1164`, `F/fight_actions.dart:490,518` | a choice, or outside | on tap |
| Starters, the Rime passive, the Fury chip | four sheets | the theme's sheet | `F/fight_controls.dart:137,190,778,1097` | swipe, or outside | on tap, by calling |
| Battle log | bottom sheet | the theme's sheet | `F/fight_controls.dart:224` | swipe, or outside | on tap |
| "No retreat", "the die is sealed" | notice in the middle | corner 16, 1.5 px line | `W/immersive_notice.dart:10` | 2.2 s, or outside | rare |
| A potion at full health | notice at the foot | the theme's | `F/fight_actions.dart:16` | by itself | rare |
| Tooltips of the fight | tooltips | the theme's | 15 in F, plus the ink marks and chips | by themselves | on tap or long press |
| First-face tip | bubble | black, 1.5 px gold line | `F/fight_board_view.dart:1216` | picking another die | once ever |
| Vica at the top of a fight | over the page | parchment, as her bubble | `T/tower_vica.dart:324` | "Got it" | first climbs only |
| Practice coach | over the page | the same bubble | `lib/tutorial/practice_coach.dart:125` | Next | the practice fight |
| "You died" | whole page | no box: painted blood and the slanted button | `T/tower_death_moment.dart:28` | Continue | once a lost climb |

Not counted as pop-ups: the skill-placing page, the Market's room, the
Descent's store and the Descent map's cards are pages or parts of one. The
new fight page and the giants' page are not on main; their sheets are the
fight's ones above.

## B. The story, the menus and the rest (all code)

Counts are matches in the code outside the Tower and the fight; some belong
to the editor.

| Kind | Frame | Count | Examples |
|---|---|---|---|
| Standard dialogs | the theme's plain box | 48 | retreat, fate coin, clan offer, level up, mercy, chests, save, settings |
| Confirm dialogs (`showInkConfirm`) | the same box | 6 | menu, harbour, save slots |
| Detail dialogs (`showDetailDialog`) | the same box | 7 | skill tree, loadout, perks |
| Bottom sheets | the theme's sheet | about 51 | map legend, forge, item details, town services, ship battle |
| Notices in the middle | corner 16, 1.5 px line | 28 | purchases, quests, unlocks |
| Notices at the foot | the theme's | 44 | goal reached, town handover; most are settings and the editor |
| Reward card | corner 14, 1 px line | 3 | `reward_card.dart` |
| Moments with their own art (ability roll, forge, seal, chapter card) | mostly no box | about 10 | `ability_roll_dialog.dart`, `moments.dart` |
| Speech bubbles (tour, companions, walk) | corner 6, gold line | 3 widgets | `speech_bubble.dart`, `walk_bubble.dart` |
| "You're back" banner | corner 8, gold line | 1 | `return_notice.dart` |
| Tooltips | the theme's | 58 | ship battle, inventory |
| Menus and drop-downs | the theme's | 23 | shop sort, settings |
| Feedback sheet | the theme's sheet | 1 | on every screen |

## Pixel frames that already exist

- `assets/ui/frames/{wood,iron,silver,gilt}/`: `dialog.png` (the Tower's
  dialogs above), dark and parchment panels, buttons. A HUD panel and a chip
  are declared and, as far as found, not used for a pop-up.
- `assets/ui/frames/env/`: edge decorations (night, stone, void, frost…).
- `assets/visuals/ui/fight_plaque.png`: a dark plaque that takes a tint, on
  the page before the fight. `fight_button*.png` has a widget and no caller.
- `assets/visuals/ui/shop_*.png`: the wooden stall.
- `assets/visuals/ink/ink_wideframe.png`: a ragged paper frame (the home
  menu, the marks page).
- `assets/visuals/tower_cards/frame_tarot.png`: the card's frame.
- `assets/visuals/tower_ink/ink_panel_edge.png`: the stone top edge of the
  hero's tabs.

## Where one change reaches many

1. **The dialog theme** (`stitched_ink.dart:438`): nearly all of the 53
   dialogs follow it. Giving the fight and the main app a frame style covers
   them at once. Three Tower dialogs set their own shape and would not
   follow (banish, curses, perk slot). Only the confirm and choice helpers
   keep their text clear of the frame's ring; the others need a look.
2. **The sheet theme** and `showInkSheet`: 52 sheets go through the helper,
   14 do not (four Tower sheets only change the colour; the hero's sheet and
   the practice offer have their own look).
3. **The notice and tooltip themes**: about 50 and 82 uses. A tooltip takes
   any decoration, so a pixel frame fits.
4. **`showImmersiveNotice`**: one widget, 30 calls.
5. **One by one, no shared helper**: about 20 widgets. The Tower's black
   boxes (arrival, banner, ambush, sudden event, event to choose, the d20,
   gear swap, clan card, the two bubbles), the fight's notice, stamp, turn
   banner, tip, spell list, two effect pop-ins and "+N" chip, and the three
   parchment bubbles (Vica, the coach, the practice offer). Several share
   the same "black, 2 px line, corner 10" box: one framed panel could serve
   them all.

## What this means for Art's three proposals

A proposal has to say how it looks as: a dialog with buttons (store, leave),
a box over the page with a picture (event, arrival), a bottom sheet (the
fight's info sheets: the most numerous), a one-line notice, a tooltip, and
Vica's bubble if she is to change. The stalls' wood, iron and silver are a
recorded art decision (`docs/art/ART-DIRECTION.md`): a new frame should say
whether it replaces them or sits beside them.
