# The new fight page, played by people who had never seen it

24 December 2026. Six test players (AI agents told to play as someone who has
never played an RPG, from the screen alone; none saw the code, the docs or
another player's notes). Real app, 360x800 unless said, `claude/ux-2-colossus`
93215e4f9 for the first three and 1e1ec9875 for the last three. What has been
added to the page since is marked **in**, what the manager has decided **on
its way**.

## The marks

Clarity of the fight screen, out of 10. The last round (2.10.450, today's page)
gave 4.2.

| Player | Played | Ordinary fights | A giant |
|---|---|---|---|
| Carver, EN | 2 fights, then the giant of floor 25 (lost) | 6 | 4 |
| Drawer, EN | floors 1 to 4, then the giant of floor 15 (won) | 5 | 3 |
| Kindler, FR, 360x640 | 5 fights, floors 1 to 5 | 6 | |
| Inker, EN | 6 fights, floors 1 to 6, then the giant of floor 10 (won) | 5 | 3 |
| Tracker, FR, then a Kindler against three foes | floors 1 to 4 (died), then floor 21 (won) | 5 | |
| Kindler in the Green Descent, EN, 360x640 | 6 fights, depths 8 to 16 | 5 | |
| **Average** | | **5.3** | **3.3** |

The two rounds are not the same test: other players, other floors. The gain of
one point is a direction, not a measure. The second round, same players and same
climbs (`players-fight-page.txt`), will be one.

**In one line:** the player reads their own move very well, the foe's hardly at
all, and against a giant neither.

## The ten things missing or unclear

| # | What | Players | Proposed fix | State |
|---|---|---|---|---|
| 1 | **The giants' page hides the fight**: no name, no health number, no preview, no armour or statuses, no "Your turn", other buttons and one more gesture. One player died without knowing why | 3 of 3 | The ordinary page's plates, buttons and turn tag, as they are | UX-3 draws two versions |
| 2 | **What the foe will do.** Bolt, shield, hourglass, face, arrows, "?": explained nowhere. The sheet says "cannot read this enemy yet" while an icon shows, and its legend lists today's marks, not this page's | 6 of 6 | The icon's meaning at the first tap; the legend rewritten for this page | on its way |
| 3 | **What just happened to me.** Health drops with no word on who struck or with what; no log on the page | 5 of 6 | One line after the foes' turn ("Jaguar: 7, blocked 3"), or the log behind the turn tag | the log is decided, the line is not |
| 4 | **The gauge.** Tapping the pips does nothing; the (i) lists the first strokes, not what a full gauge gives. **In the Descent it is not on the page at all** | 6 of 6 | The rule at one tap; the old cores' icon and count in the Descent | first on its way, second told to UX-2 |
| 5 | **The die says 1, the word says 3.** "6" reads "Strike 15" | 5 of 6 | The sum behind the tap ("6 of the die + 9 yours") | on its way |
| 6 | **A face with no word, or half of one.** Silenced, Prayer, Dip the Nib show nothing; "Strike 2" also heals 4 | 5 of 6 | A word for every face, the second effect with it | on its way |
| 7 | **A potion is drunk at one tap**, unnamed | 4 of 6 wasted one | A second tap | on its way |
| 8 | **What a guard gives.** "+2" flashes, the shield still says 1 | 4 of 6 | The guard's number on the hero's plate | on its way |
| 9 | **Statuses.** Small icons with a number and no name; two of them alike on the hero's sheet; the name takes two or three taps | 6 of 6 | The name and effect at the first tap on the icon | not decided |
| 10 | **How to aim.** Tapping a foe does nothing until the die is tapped; no foe says who it aims at | 2 of 2 who met three foes or tried | One hint in a first fight; a tap on a foe aims the die outright | the hint is decided, the tap is not |

Fixes in the page since these fights: the weakness marks, the loss in red beside
the hero's health, the heavy blow with its turn, Elite and its affixes, the
floor, the skill's name under the die, a word on a win, and the pack that flees.

## Still missing once the decided additions are in

Numbers 3 (one line on what struck you), 9 (a status named at the first tap), the
second half of 4 (the gauge in the Descent) and the second half of 10 (a tap on a
foe aims). And four smaller ones:

- The preview is the least a strike does, and players take it for the exact
  number: "14 -> 10" then 8 looked like a mistake. A critical should say so.
- The Kindler's fire burns the foe at the end of a round without a number.
- Spell names are cut while their row has room; the list gives no amount.
- The foe on its sheet is drawn as somebody else than the foe on the scene (5
  players of 6 noted it).

## What works well

- "Strike 9" under the die with "24 -> 15" on the foe: named the best thing on
  the screen by all six.
- "Your turn" / "Foe's turn", and buttons that grey out.
- The long press on a die: every face, and "8 damage, 65 HP left".
- Casting: two taps, a list of targets with their health, "needs 2" on what
  cannot be paid, and an effect that lands on the right foe.
- The giants' art.

## Outside the fight

Seen on the way, not asked for:

- The STATS / GEAR / DICE / SPELLS tags cover the titles under them from floor 4
  on ("Choose a cla", "Floor 5 cleared", the weather's line): 5 players of 6.
- The reward cards overlap until their names cannot be read: 4 of 6.
- French screens keep English words: "Cancel", "Light", "Water", "Earth", and
  SKL / ATK / DEF / HEAL on the dice.
- The Green Descent is never mentioned before it opens (#1875); in it, the
  callings' tips describe the Tower's rules (#1876).
- The foe's sheet shows "1048576" for Chill and Shock (#1874).

## Limits

The players stopped on their budget, not on boredom: floor 6 is the highest an
ordinary climb went. Floors 7 to 20 were not played, and three foes were met
once. Pictures were taken at intervals, so "nothing was shown" can mean "nothing
stayed". Six agents share one way of reading a screen; a person's eye may differ,
above all on size and contrast.
