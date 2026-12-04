# Calling mastery: pictures first (no code), corrected 4 Dec

From Core's note `docs/proposals/tower-mastery-clan-rank.md` (claude/core) and the
Manager's correction: **no starting item**. Rank 2 is the sidegrade die, rank 3 an
epithet under the hero's name, rank 4 the calling's weapon accent on the doll and its
banner trim (a look only). All pictures are real 360-wide captures of today's screens
with the new parts drawn on them (the dwarf mage as the example); names, epithets and
faces are placeholders for Narrative and Core.

## `mastery-end-360.png`: the end screen (rank 3 reached)
- A "Mage mastery" card under the Ash Marks card, in the same paper style.
- **The hero's name with the epithet under it** ("The Dwarf Mage", "Ember-handed", a
  gold NEW tag), the figure beside it.
- "+18 Mage mastery points" with the deeds behind it (the same deeds as the marks),
  a bar for the rank being climbed (rank 2 to 3, +10 this climb in gold), a gold
  "RANK 3" seal, and the carry-over to the next rank.
- A climb that earns no rank shows the points and the bar only.

## `mastery-choice-locked-360.png`: the hero choice at rank 1
- A rank strip under the calling's card (rank, title, bar to the next rank).
- "Starting die": today's die (chosen) and the sidegrade **locked** (dimmed, a
  padlock, "Rank 2 · 75 pts").

## `mastery-choice-rank4-360.png`: the hero choice at rank 4
- The die row **unlocked** ("Ember die: same total, other faces", tap to swap).
- **The doll with the weapon accent**: a gold glint and sparkles on the staff, labelled
  "RANK 4 · weapon accent"; the banner trim as a small red banner with gold edging at
  the end of the rank strip.

## Seen while capturing (a bug, not part of this picture)
The calling step of the doll still shows the "Mage ✦" badge for a dwarf or an orc
(over the turn hint) although their figure now turns. The shipped code never applied
the "badge only without a turntable" change (a silently failed edit in v2.10.145).
Fixed with the petals PR (v2.10.154).
