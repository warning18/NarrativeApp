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

The foes' throw (below, first), then numbers 3 (one line on what struck you), 9 (a status named at the first tap), the
second half of 4 (the gauge in the Descent) and the second half of 10 (a tap on a
foe aims). And four smaller ones:

- The preview is the least a strike does, and players take it for the exact
  number: "14 -> 10" then 8 looked like a mistake. A critical should say so.
- The Kindler's fire burns the foe at the end of a round without a number.
- Spell names are cut while their row has room; the list gives no amount.
- The foe on its sheet is drawn as somebody else than the foe on the scene (5
  players of 6 noted it).

## The skills

`claude/ux-2-colossus` 1e5909ea6, 360x800. Every skill, merge and spell a hero
can own and every foe's skill, played once each by a tool against one, two or
three foes (157 cases), the ones that reach several foes again against three, and
ten of the hero's on a giant; the pictures looked at by eye.

**Right:** every blow, heal, ward and status lands on the right figure, none
leaves the screen, none is left from the old page. Spells on several foes (Ember
Wave, Arrow Volley) draw on each. On a giant the effects sit on the face, the
heals and wards on the hero.

**To correct** (pictures: `fight-page-skills.png`):

1. **The damage number has no outline and sits on the figure's face.** On a pale
   foe the minus vanishes ("-2" reads "2"). The effect then covers its first
   digit: Venomous Ambush's "-12" reads "2". Fix: a dark outline, and the number
   above the head, over the effect.
2. **The number comes before the effect** (0.4 s against 0.8 s) for the drawn
   effects: Fireball, Holy Light, Smite, Purify, Dawn Lance. Fix: the number on
   the impact.
3. **A blow that also hits the neighbours draws a target on them**, whatever it
   is: Chain Lightning, Stormcaller, Rain of Arrows. Fix: the same effect as on
   the first foe.
4. **A face that only guards or prays draws a miss on the foe**: Prayer, Second
   Dawn, Tidal Wash, Channel, Glacial Ward, Lantern Ward, Thornwall, Winter Hush.
   Fix: nothing on the foe when the face deals no damage by nature.
5. **Several blows in one run into the hero's plate**: Wrath of Dawn's third
   number lies on the hero's health. Fix: spread them sideways.
6. **Venomous Ambush is too big**: the serpent is taller than the foe, over the
   hero's plate, and when a foe plays it, over the dice strip.
7. **A foe healed at full health says "+0".** Fix: no number.
8. **Winter Hush stuns all the foes and draws on one.** Fix: on each.
9. **Whirlwind says "every foe in reach" and hits one.** Not the page's: the text
   or the rule is wrong, on today's page too.

Not covered: the giants' own blows (the tool does not see them yet; UX-3's page
is about to replace this one), and the Carver's three spells, which have no
button in the Tower because Fury stands there, as today.

## The speed

Three foes, floor 21, snow, a Carver of 87 health, each page twice, same seed.

| | Today's page | New page |
|---|---|---|
| Taps for a turn (roll, confirm) | 2 | 2 |
| Taps more to aim at another foe | 2 | 2 |
| Roll to Confirm | 3.2 s | 3.2 s |
| Confirm to the next Roll | 23.2 s | 23.2 s |
| Work of a frame, middle / slowest tenth | 5.6 to 9.9 / 10 to 18 ms | 1.8 to 2.5 / 4 to 5 ms |
| Drawing a frame, middle / slowest tenth | 33 to 39 / 44 to 51 ms | 27 to 30 / 37 to 40 ms |

A debug build without a graphics card: only the ratio counts. The new page is the
lighter one.

**It is not quicker, and four seconds of it are empty.** After the foes' blows
the game throws their dice for the next round. Today's page shows it: three dice
tumble and say "Strike -10", "Strike -10", "Strike -6". The new page keeps the
wait and draws nothing: 4.2 s of a still picture under "Foe's turn", with Roll
grey. Either show the throw, small, on each foe's plate, which also answers
number 2 above, or drop the wait and save 4 s of every round. A tap cuts it, but
nothing says so.

The rest of the 23 s: 2.9 s for the hero's blow, then 2.2 s per foe and 0.7 s
between them, twice over here because the hero was stunned. A round without a stun
is about 15 s against three foes.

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

# Round two

24 December 2026, `claude/ux-2-colossus` f9b02ef00: the same six players' briefs,
climbs and saves, plus the late floors (16, 17, 21).

## Ordinary fights: 6.1 (5.3 in round one)

| Player | Round one | Round two |
|---|---|---|
| Carver, EN | 6 | 6 |
| Drawer, EN | 5 | 5.5 |
| Inker, EN | 5 | 6 |
| Tracker, FR, then three foes | 5 | 6 |
| Kindler, FR, 360x640 | 6 | 6 |
| Green Descent, EN, 360x640 | 5 | 7 |
| **Average** | **5.3** | **6.1** |

As first handed in, round two gave 5.7. My tool drew the new pop-ups (the foe's
next move, the statuses) as black blocks: it lacks the phone's own serif font. A
phone shows the words. Each player was told so afterwards and asked for their
mark again: that is the 6.1. They judged words they had been told, not seen, so
the truth lies between the two. The tool is mended.

## What is better

The potion's two taps ("exactly right"), the heavy blow announced a turn ahead,
a tap on a foe to aim, the marks of weakness, three foes told apart at a glance,
nothing essential cut at 360x640. None of these was complained of again.

## What to correct, in order

| # | What | Players | Proposed fix |
|---|---|---|---|
| 1 | **A spell's price in health is not drawn.** With no ink left, "-6 health" gets 12 pixels of the 51 it needs: only an empty red ring shows, and the tap costs 6 health. New since 27195b09b | the Drawer, checked | the price keeps its room; guard `qa_spell_blood_price_test` |
| 2 | **The line "who struck you" is covered**: the potion's button hides the end ("blocked 1" for "blocked 12"), the potion's hint is written over it | 3, checked | the line above the hero's plate, or ending before the buttons |
| 3 | **"Stoneskin 42, Heal 6": the 42 is damage** and reads as armour | 5 of 6 | "Stoneskin: Strike 42, Heal 6" |
| 4 | **The gauge's rule is still not given**: the tap and the (i) open "First strokes" | 5 of 6 | the rule first (how it fills, what full does), the strokes under it |
| 5 | **The die says 1, the word 14**; no sheet gives the sum | 6 of 6 | "1 on the die + 13 yours" in the long press |
| 6 | **No number on the foe's ordinary blow.** A rule (Perception), but the sheet says "cannot read this enemy" beside a sign that does show | 6 of 6 | the pop-up says it: "Attack. Your Perception does not read how hard" |
| 7 | **A guard, a heal or a mana face lights the foe in gold**, and "Tap a foe to aim" shows; nothing shows on the hero | 4 of 6 | gold on the foe only when the face strikes; "+4" on the hero's plate |
| 8 | **Nothing is said when the foe does nothing visible**: it guards, its heavy blow is lost, a burn or a poison bites | 4 of 6 | the same line: "White Soldier: heavy blow lost" |
| 9 | **The legend describes today's page** (squares above the foe, a violet tile, stars, Momentum) | 5 of 6 | its own legend |
| 10 | **"Bandit: dodged"** reads as if the bandit had dodged | 2 of 6 | "You dodge the Bandit" |

Also: an art spends Fury for nothing (Shoulder In at 0 armour, Brace at the cap);
"Silenced" does not say by whom nor how long; the cup shows more potions than the
death recap (8 and 5, 1 and 0); the antidote is used at one tap, where the potion
stood a moment before; in the Descent the Watchfire's text is the Tower's (#1876):
it promises 1 fire for each spell, and none comes.

## The questions asked at the end

- **The heavy blow a turn ahead?** Yes for the three who noticed one ("HEAVY next
  turn", the hourglass). None saw it land, and nobody was told why. The three
  others noticed none.
- **Who struck you, and for how much?** Mostly yes for 2, sometimes for 2, mostly
  no for 2.
- **A foe that heals?** None saw one.
- **The pace?** Their own turn: quick, for all. The foes' turn: long for 3 (over
  ten seconds against three foes), fine for 3. Two find late fights long in
  rounds.
- **A tap to hurry?** None did it on purpose, none knew it was possible.

## The giants: 6.0 (3.3 in round one)

Same saves, EN, 360x800, the pop-ups' words drawn. All three won.

| Giant | Round one | Round two |
|---|---|---|
| Floor 10, the Blank Judge (Inker) | 3 | 6 |
| Floor 15, the Caged Flame (Drawer) | 3 | 6 |
| Floor 25, the Empty Hood (Carver) | 4 | 6 |

Better: name, health, preview, turn, buttons with their words, the potion, the
giant's own sheet. "The giant itself: instantly, this is a boss."

To correct, in order (pictures: `fight-page-playthroughs/giants-round-two.png`):

1. **A giant's change of phase is not said, nor the tenth of its health some win
   back.** Three of three changed phase unseen ("Sanction", "The Cage Opens",
   "White Out" stand only in the sheet). The two that heal by it did so without a
   number: "-19" and only 11 lost, 72 to 95 of 233; none understood. The only sign
   is a red ring without a word. Fix: the phase's name across the scene, its "+23",
   then the next turn. (The Judge's 40 to 48 is a move of its own, Second Wind; its
   "+8" may have played between two of the player's pictures, but no word stays.)
2. **Blood Price breaks the Carver's row**: an overflow of 6 pixels
   (`fight_controls.dart:1013`) each time it is offered; cut on a phone, striped
   in a test build.
3. **The Carver's armour is not on the giants' page**: Brace, Shoulder In and Ram
   speak of a meter nobody sees; the giant's blows went from 1 to 8 without a
   reason.
4. **The storm, the poison and the giant's blow look the same**: a red number,
   no name (3 of 3). The line "who struck you" should be here too.
5. **The word under the die is cut**: "Precision Thrust ..." loses its number,
   "Celestial Ward 15, ..." its second effect.
6. The health price not drawn, and the gauge's rule: as above.

The questions: heavy blow a turn ahead: none met one in the fight. Who struck: the
only foe there is, so yes; how much, from the bar. The healing: seen by 2, taken
for a wrong number by the third, understood by none. Pace: the giant's turn a bit slow, the
figure stands still. Taps to hurry: none.

# Third pass: 6.5

24 December 2026, `claude/ux-2-round3b` 8d96e7f9b. Two players, to check the fixes:
the Drawer gives **6** (5, then 5.5), the Carver **7** (6, then 6; French at 360x640
for half of it). The two together: 5.5, 5.75, 6.5.

**Fixed, seen by the players:** the spell's price in red, "HEAVY next turn" and
"Its heavy blow is broken" ("the best moment of the run"), "Blow: 3, blocked 2",
the health number always free, the hero lit by a guard, the sum under the die for
the one who tapped the word, no English word left in the French fight.

**To correct, in order** (pictures: `fight-page-playthroughs/round-three.png`):

1. **The shield on the hero's plate is not the armour that counts.** It is the
   gear's fixed armour (`fight_simple.dart:893`); what stops blows in the Tower,
   and what Brace, Shoulder In and Ram use, is the armour meter, which starts full
   and drains. It is nowhere on the page. So: Ram took 4 Fury with "6" showing and
   added nothing (the meter was empty), "blocked 2" beside a shield of 1, 44 health
   to 6 without a reason. It answers the armour questions of the earlier rounds
   too.
2. **The dead come back.** While any effect plays, every fallen or fled foe is
   drawn again, figure and plate (2 of 2). Guard: `qa_fight_fallen_foe_test`.
3. **The sum of a face that does not strike is nonsense**: "Dip the Nib" says
   "Skill -2, You 2, = 0". Say what it gives ("+2 ink"), under the die as well.
4. **"Tap to hurry" and "Tap a foe to aim" lie on the hero's health.**
5. **The Carver's Fury has no rule at a tap**, where the other callings' gauges now
   have one.
6. Three foes in one line ("3 foes: 5, blocked 24") name nobody.

Still open by rule or by choice: no number on an unread blow, one bolt for three
meanings, the sum's tap that only one of two found.

**The questions.** Heavy blow a turn ahead: yes for the Carver, none met by the
Drawer. Who struck: while watching, by the gold corners; not afterwards with three
foes. Pace: their own turn quick, the foes' turn still slow for both. Taps to
hurry: none, though one had read the hint.
