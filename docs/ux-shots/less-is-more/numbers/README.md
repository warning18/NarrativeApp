# The fight's numbers: one rule each (today next to new, 384x832, real-code prototype)

Boards: `board-two-foes.png` (two foes, mage with six spells), `board-giant.png` (the Caged Flame), each: today / new, before the roll, die up, spells open. `board-armour.png`: the armour test (see below).

| Rule | Pictured? | What the pictures show |
|---|---|---|
| 2. Unknown resistance: two shades and a range | yes | Rat: today "66 → 60 ?", one pale bar part; new "66 → 55–60", bright part = sure, paler part = possible. Giant: today "131 → 125 ?", new "131 → 120–125". KO is still told only when sure. |
| 4. Spells list: effect beside the cost | yes | Sharp Stroke "bolt 4", Mending Light "heart +4", Ink Ward "shield +2", Cinder Sweep "bolt 3", beside the drops; the (i) keeps the rest. |
| 1. A foe's plate shows its blow, raw | coded, NOT pictured | The tile now reads the foe's raw blow (before the hero's armour, block and resistance); the hero's bar already tells the health lost and the shield. My test hero had no armour meter on (the harness' armour option did not show a shield), so raw and net were the same number in these pictures (2 and 2). |
| 3. A face with two parts: icons and numbers | coded, NOT pictured | No dice face carries mana and shield together yet (Core's); the line draws any face with 2+ parts as "icon +n · icon +n" (checked only by analysis). |
| 5. HEAVY as a sign with a count | coded, NOT pictured | The sentence is replaced by an hourglass and 1 (next turn) or 0 (now) on the plates (ordinary and giant). No foe in my harness winds up. |

Counts for what is pictured (words / numbers on the plate and the list): foe plate, rule 2: today 66, 60, 2, 3 and a "?" = 4 numbers; new 66, 55, 60, 2, 3 = 5 numbers, no "?". Spells list: today each row = name + drops; new each row = name + drops + 1 icon + 1 number (4 spells: 4 more numbers, 0 more words).
Branch `claude/ux-2-numbers` holds the prototype. It is for pictures only: its tests are NOT re-pinned (the plates' numbers changed) and it has no version.
