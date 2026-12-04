# Calling mastery: pictures first (no code)

From Core's note `docs/proposals/tower-mastery-clan-rank.md` (claude/core, 1c8441f0).
Both pictures are real 360-wide captures of today's screens with the new parts
drawn on them (the Mage as the example; names, titles and faces are placeholders
for Narrative and Core).

## `mastery-end-360.png` — the end screen
- A new "Mage mastery" card under the Ash Marks card, in the same paper style:
  "+18 Mage mastery points" and the deeds behind it (floors 11, Warden +2, boss +5:
  the same deeds as the marks).
- A bar for the rank being climbed (rank 1 to 2: 60 before, +15 this climb in gold,
  75 full), a gold "RANK 2" seal for the rank-up moment, the rank title
  ("Mage: Spark-caller") and what it opens ("A second starting die opens. Pick it
  when you choose your hero."), and the carry-over to the next rank (3 / 75).
- No new screen; a climb that earns no rank shows the points and the bar only.

## `mastery-choice-360.png` — the hero choice, Calling step
- Under the calling's card, a rank strip: rank and title, a bar to the next rank
  (78 / 150), "5 ranks".
- "Starting die" (opened at rank 2): today's die, chosen, and the sidegrade beside it
  ("same total, other faces"), tap to swap.
- "Starting item" (opens at rank 4): today's item, chosen, and the sidegrade shown
  **locked** (dimmed, a padlock, "Rank 4 · 300 pts").
- Below rank 2 the die row is shown locked the same way; the people step is unchanged.
- A small bar under each calling on the doll's dots is not drawn (the rank strip
  carries it); say if it is wanted.

## Seen while capturing (a bug, not part of this picture)
The calling step of the doll still shows the "Mage ✦" badge for a dwarf or an orc
(over the turn hint) although their figure now turns. The shipped code never
applied the "badge only without a turntable" change (a silently failed edit in
v2.10.145). Fixed with the petals PR (v2.10.154).
