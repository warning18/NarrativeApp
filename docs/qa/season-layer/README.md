# The season guard

`test/qa_tower_season_layer_test.dart` checks that the season's accents never
hide the Tower's controls or their words. It was written after a UX picture of
5 December 2026 showed a leaf over a card's title and another on the Take
button.

## The accents

| Accent | Painter | Kind |
|---|---|---|
| Leaves, petals and blossom that fall | `InkSeasonPainter` (`lib/screens/tower/ink/ink_seasons.dart`) | over the whole screen |
| Leaves and petals that rest on a piece, the winter's frost | `_SettlePainter` (`ink_season_settle.dart`) | one per ink piece |
| The Heat's embers | `_EmberPainter` (`ink_storm.dart`) | over the whole screen |

## The rule (the Manager's decision of 6 December 2026)

1. Nothing settles on a control. A resting leaf or petal, or the frost, lays
   no ink on the body of a button, a card or a pill, and none on any text of
   one. A rim of 3 px of the control's own box is not judged (a leaf resting
   on a top edge is a cap, like the snow's).
2. A falling leaf, petal or blossom may pass over a control's body, never
   over its text (two pixels of a text's box are a fault).
3. An ember may cross a text: it is a spark of 4 to 6 px that passes.
4. Leaves and embers together stay within the weather's caps
   (`test/support/weather_wash.dart`): 30% of the screen, 5% of the controls
   (in the fight, of its action bar), no slab over 20 rows.

Every season under a clear sky and under fog, and every Heat that draws
embers, on the landing, the pouches, the reward cards, a card picked, a hand
with a rare card, a door fork, the store, an event card, the arrival pop-in,
the door, the Marks shop and a Tower fight. Each case is looked at at 0, 1, 3
and 6 s (after 45 s on screen, for what settles) and the worst is kept.

## Running it

```
flutter test test/qa_tower_season_layer_test.dart
```

About a minute. Two switches, as environment variables:

- `QA_SEASON_TRACE=1` prints every case with its full list (what is under a
  piece's accent, what the fall crosses, the wash, the ink of each painter).
- `QA_SEASON_SHOTS=<folder>` saves a picture of every case with a fault, at
  its last instant.

Two constants at the top of the test hold rules 2 and 3:
`_fallMayCrossText` (false) and `_embersMayCrossText` (true).

## What is in this folder

- `main-failing-list.txt`: every fault on main (at 46e997172) under the
  rule: the control, its text, the worst pixels and instant, the seasons.
- `ux-2-leaves/failing-list.txt`: the same on UX's branch
  `claude/ux-2-leaves`; the head it was run on is named at its top.
- The pictures are single cases, named screen-season-sky-Heat, on main (this
  folder) and on UX's branch (`ux-2-leaves/`). They are taken at the case's
  last instant, not its worst.
- `trial-fix.patch`: see below.

## trial-fix.patch

QA's proof that the rule can be met, **not a proposed design**. It applies
to `lib/` of main at 96f0209ae (`git apply docs/qa/season-layer/trial-fix.patch`).
With it the season guard, the weather guard and the fight weather guard all
pass (15 tests).

What it does:

1. `tower_look.dart`: the season's falling layer is stacked before the
   screen instead of after it, so the leaves and petals fall behind
   everything.
2. `ink_season_settle.dart`: each piece's settle painter is stacked before
   the piece's body instead of after it, so the frost is under the piece.
3. `ink_season_settle.dart`: the resting leaves and petals are not drawn at
   all. A leaf resting on a button stands above the button's box, over the
   control above it (the leaves on Change the hand cover the foot of Take),
   and painting it behind its own piece does not stop that.

The embers are left where they are: under the rule they may cross a text,
and alone they stay far under the caps.

What it costs to the eye:

- The fall is hidden wherever the screen paints something opaque: it shows
  only over the floor's picture and through what is see-through. No leaf
  ever passes in front of a panel.
- No leaf or petal rests on a panel or a button any more, in spring and in
  autumn; a tap has nothing to knock off.
- The frost shows only where a piece's body is see-through or where it
  reaches past the piece's edge.

A real fix will want to keep more of the look than this does (the fall
clipped out of the controls and their texts instead of put behind
everything; resting leaves kept where they cannot reach a neighbour).
