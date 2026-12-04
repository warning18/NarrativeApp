# Tower fight: the foes' dice, drawn at 360

Core's step 1: the foe die is a picture of the move already rolled, thrown at
the START of the player's round, no rule change. Pictures (real 360 fight
screens, dice drawn on them) in `docs/ux-shots/round-foe-dice/`.

## Where it lands
- Each foe's die lands on its own panel as the round opens: one foe = under
  the name bar at the panel's left; two foes = at the left of each half. The
  hero's die sits on the hero's panel at the right, with "Attack 5" beside
  it, so both sides of the duel are on one screen.
- Motion: the throw is a short drop onto the panel (about 300 ms), in parallel
  with the opening transition, never later than 400 ms. A tap anywhere skips
  it; FAST (and Off / Reduce Motion) just shows the die in place.

## Faces by Perception tier
`foe-dice-one-foe-360.png` (one foe), `foe-dice-two-foes-360.png` (two foes, EN
and FR draft):
- none: the die face down, a "?".
- target only: "?" plus the arrow to the figure it will strike (the arrow the
  two-foe fight already draws).
- category: the move's icon (attack sword, guard shield, charge bolt).
- full: icon plus the move's name and number on a plate ("Strike −4",
  "Brace"). A windup is a bigger, red-bordered plate: "Windup −18" with
  "releases next" under it, so it cannot be missed (the Player's fix 5).

## A foe wound up
`foe-dice-faces-360.png`, right panel: the die stays on the Windup face, gold
edge and a gold bar under it (locked, no throw), "releases next".

## Odds on long-press
`foe-dice-faces-360.png`, middle panel: a long press on a foe die opens a card
with the die's faces and counts from its blows (White Soldier d10: 2 Brace,
2 Windup, 6 Strike −4), the windup row in red. Tap anywhere closes it.

## New strings (EN, FR drafts for Narrative)
foe_die_unknown ("?"), foe_die_releases_next ("releases next" / "libéré au
prochain tour"), foe_die_faces_title ("Its faces, from its blows" / "Ses
faces, selon ses coups"), foe_die_count ("{n} of {d}" / "{n} sur {d}"),
foe_die_close ("Tap anywhere to close." / "Touchez pour fermer."). Move names
come from Core's data ("Strike", "Windup", "Brace"); the FR words in the
picture ("Frappe", "Garde") are placeholders.

## Needs
Core: FoeDieView{faces, landedFace, locked, shown}, enemyDieFacesOf. UX builds
the widget once the user OKs the pictures. Version from the Manager.

---

# Version B: a turn in two phases (the user's second idea)

Pictures beside version A's: `foe-dice-B-one-foe-360.png` (EN, one foe),
`foe-dice-B-two-foes-360.png` (EN two foes, one FR panel). Real 360 fight
screens, the foe dice drawn on them (the tray's hero die is covered while a
foe throws). The foe's die is in the foe's own colour (violet in the pictures;
each foe's accent in the build).

## The turn
1. **Foe's turn.** The round opens with the banner "Foe's turn" over the dice
   tray (B1). Each foe in turn throws its die into the same tray, it lands on
   its face with the foe's name and move under it, a short beat (the foe
   "validates" it), then the die flies up and shrinks into an icon right under
   that foe's health bar (B2). Two foes: one after the other (two-foe B1, B2).
2. **Your turn.** The banner becomes "Your turn"; the tray is the hero's again:
   roll, reroll, pick, confirm as today (B3). One small icon stays under each
   foe's bar for the whole round, with the move's name beside it at full
   Perception.
3. **Tap the icon** for a detail pop-in (B4 full Perception, B5 none): the
   move's name, damage, element, target, the die's faces. Without Perception
   the same layout is filled with "?" ("Strike −?", "Target: ?", faces "? ? ?"),
   revealing only what the tier allows: none = all "?"; target only = the
   target filled; category = target plus the move's kind and its icon; full =
   everything.
4. **A wound-up foe**: no throw; the banner says "Foe's turn", the foe's icon
   is already there, locked (gold edge) on a big red "Windup −18 / releases
   next" plate (B6 one foe, B4 two foes, with the second foe still throwing).

## Time the foe phase adds
Per foe about 380 ms: throw 150 + land and validate 100 + fly and shrink 130
(a wound-up foe adds 0: no throw). Two foes add about 760 ms, one after the
other; the cap is 400 ms per foe. A tap anywhere skips the whole foe phase to
the icons in place. FAST, Off and Reduce Motion show the icons at once (no
banner, no throw). "Roll for me" is unchanged (it starts at "Your turn").

## New strings (drafts for Narrative)
foe_turn_banner ("Foe's turn" / "Tour des ennemis"), your_turn_banner ("Your
turn" / "À vous"), foe_die_detail_target ("Target" / "Cible"), foe_die_detail_
element ("Element" / "Élément"), foe_die_detail_move ("Move" / "Coup"); the
"?" forms reuse the move strings with "?" for the unknown part.

## A against B
A shows the die on the foe's own panel and nothing in the tray; the tray stays
the hero's. B costs a visible foe phase (about 380 ms per foe) but makes the
foe's move a thing that happens, read in the same place as the hero's own die,
and leaves a small lasting icon. B needs a tray state the screen does not have
today (a foe's die, a banner) and the icon plus a detail pop-in per foe.

## Version B, with Core's notes folded in

Pictures redrawn: `foe-dice-B-tiers-360.png` (new), `foe-dice-B-one-foe-360.png`,
`foe-dice-B-two-foes-360.png`.

- **The throw shows only what Perception reads** (tiers picture): full = the
  move on the face; category = the category icon; target = face down plus the
  arrow to its target; none = FACE DOWN "?" (a face-up die would leak). The
  iron golem's die lands face down whatever the Perception and flips at its
  turn.
- **One throw for all foes**: both foes' dice are thrown together and land
  side by side, then each flies to its own icon under its bar. The foe phase
  adds one throw per round, about 380 ms (throw 150, validate 100, fly 130),
  however many foes; a wound-up foe's die is not thrown (its icon is already
  locked).
- **Roll disabled during the foe phase**: Reroll and Confirm are dimmed under
  the "Foe's turn" banner (pictures); they come back at "Your turn". Roll for
  me and FAST start after the foe phase; FAST/Off/Reduce Motion skip the throw
  and show the icons at once.
- **Icon states in the player's round** (two-foe picture): charge broken =
  grey with a slash, stunned = a "zz" badge, foe killed = its icon is gone.
- **Pop-in**: the damage line reads "4 (before Weaken)" (or the live number
  when it applies), and with Open Eyes a gold line "then: Windup −18" shows
  the next move (B4 in the one-foe picture). No Perception keeps the same
  layout with "?" in each line.

## Version B, fix for the no-Perception tiers (Manager, 4 Dec)
`foe-dice-B-one-foe-360.png` is redrawn: at tier none the icon under the bar
is a plain "?" die face and the pop-in title is "Brine Jack · ?" with every
line "?" (B7); tier target shows only the target, the icon stays "?" (B6);
tier category adds the category icon and kind ("Brine Jack · attack") and
nothing more (B5); full shows everything (B4, with Open Eyes "then:").
`foe-dice-B-two-foes-360.png`: B stays one foe after another (B1, B2, ~380 ms
each, ~760 ms for two), plus a frame "B-alt: all foes throw together" (~380 ms
in all) to compare the speed.
