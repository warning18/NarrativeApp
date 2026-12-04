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
