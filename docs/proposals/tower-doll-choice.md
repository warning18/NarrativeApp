# Tower: choose the hero like a doll (picture first, no code)

User's request: the Tower's People and Calling cards (the list today, from
`RaceProfessionScreen` under `TowerNight`) become a figure chosen by swiping
left and right. Picture: `docs/ux-shots/round-doll/doll-choice-360.png` (real
360 chrome from the app, the figure area drawn with the real sprites scaled 7x,
pixel-perfect).

## The screen
- Two steps, one choice per screen: People (1), then Calling (2). The tabs
  "1 · People / 2 · Calling" stay on top and show what is chosen; Compare and
  the random die stay on their row.
- A stage plate with the big figure in the middle, a round arrow on each side
  (swipe works too), dots for the position (5 peoples, 5 callings), a small
  "Swipe, or tap an arrow" hint.
- Under it: the name, the tag chip, one line of lore, the stat chips (the same
  ones as today's cards; negative ones in red), and a red button "Choose the
  Dwarf". A choice moves on to the Calling step; both chosen = Climb red.
- Motion: the swipe slides the figure out and the next in (about 200 ms, under
  the 400 ms rule); a tap on an arrow does the same; Reduce Motion cuts.

## What the game has today (the honest state)
Figures: `assets/visuals/heroes/<name>_idle_east.png` for warrior, mage,
rogue, cleric, ranger (callings) and dwarf, orc (peoples). `heroSpriteFor`
gives a dwarf or an orc their own figure whatever the calling; elf, human and
voidkin wear the calling's figure. Before a calling is chosen they have none.
So in the People step:
- Dwarf, Orc: their own figure (picture, Dwarf).
- Elf, Human, Voidkin: a silhouette (the ronin's) carrying the people's emblem
  and "The Elf figure waits for your calling" (picture, Elf).
In the Calling step:
- Elf, Human, Voidkin: the calling's figure (picture, Mage for an Elf).
- Dwarf, Orc: their own figure stays, with a "Mage ✦" badge, and "Dwarf and
  Orc keep their own figure" (picture). The calling swipe changes the stats and
  the badge, not the figure.

## What Art would need to make it a real doll
A figure per people × calling would be 15 (5 callings × 3 peoples without their
own) plus dwarf and orc by calling (another 10) = 25 figures. Cheaper steps,
Art's call: (1) elf, human and voidkin each get one base figure (3) that the
calling's gear is drawn over as a layer (5 gear sets) = 3 bases + 5 overlays;
(2) or one figure per people (5) with the calling shown only as the weapon in
hand (5 small sprites). Both keep the 48 x 48 east idle frame. Until then the
screen ships as in the picture with the silhouette.

## Keeps
Compare, the random die, the locked callings (padlocked, as today) and the
Climb button. The cards' long descriptions move under the figure; nothing is
removed.

## New strings (drafts for Narrative)
tower_doll_swipe_hint ("Swipe, or tap an arrow" / "Glissez, ou touchez une
flèche"), tower_doll_choose ("Choose the {name}" / "Choisir {name}"),
tower_doll_waits ("The {people} figure waits for your calling" / "La figure
{people} attend votre vocation"), tower_doll_keeps ("{people} keeps their own
figure" / "{people} garde sa propre figure"). FR in the picture is a draft.
