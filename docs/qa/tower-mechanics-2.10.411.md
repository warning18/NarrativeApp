# The Tower's mechanics, played by hand (v2.10.411-413)

Asked by the user through the Manager on 22 December 2026: play every mechanic of the Tower, say how it is best played, then what to improve. Written without
reading Core's report on the same subject.

**Since then (main at 2.10.430, 23 December):** fixed are #1725 (the oath can be refused on a short phone, 418), #1726 (Vica now presents each new tab, 415 and 416), #1727 (three foes, three readable names, 419), #1730 (French die faces, 420),
the wall at floor 21 (430), the first Legate for a new player (426) and the Inker's practice advice (422). Still open: #1740 to #1745 and #1747. **My advice for the Inker was wrong** and is corrected below. The text describes 2.10.411 to 413.

**In short.** The Tower is good to look at and its choices between fights (doors, checks, merchants) are clear. What it does not do well is **tell a player how their calling wins.**
Each calling has a strong engine. Vica's practice fight explains most of them, once, and can be tapped through without a roll (#1747); the climb itself never repeats them, and nothing tells the Kindler's.
Four things in the climb are plainly broken, two of them serious: **the Perks can never be opened by a new player** ([#1740](https://github.com/warning18/narrativeapp/issues/1740)) and
**a boon bought in the Market is chosen for you** ([#1741](https://github.com/warning18/narrativeapp/issues/1741)).

# For a newcomer

Read as someone who has never played such a game: a new save for each calling, the practice fight accepted, floors 1 to 5, using only what the screen says. It is my reading in that role, not a test with real newcomers.

**Three answers first.** *Does the game say the goal?* **No.** The menu says "A climb apart from your story", the door "Would you like to enter?", the floor "Floor 1 of 30". Nobody says what is at the top, or that reaching it is winning.
*What happens when you die?* You find out by dying. Then the end screen is honest: "Coins left: 4 (lost)", "Ash Marks banked: 5" ([picture](tower-mechanics-2.10.411/end-screen.png)).
*What is kept?* The marks and the mastery points are shown; that **the skills, dice and gear are gone** is never said, only "The stair keeps what you could not carry".

**The lesson is good, and easy to miss.** Vica's sentences are the clearest in the game. But her "Roll your die. Go on, I will wait" has a **Next** button: tapping it leaves the die unrolled, and ten more bubbles explain a "?"
and an empty bar ([picture](tower-mechanics-2.10.411/vica-no-roll.png), [#1747](https://github.com/warning18/narrativeapp/issues/1747)). I went through all five lessons that way without rolling once. And the lesson is not in the climb: after it, the same facts are nowhere.

## In order: where a newcomer stops

| Screen | What stops them | They will believe | Lightest fix |
|---|---|---|---|
| Choosing a people | "+4 CON, +2 STR, +1 ARM": not one is explained. "Hard to kill" is clear | More plus signs is better | Keep the sentence, hide the numbers behind the (i) (S, UX) |
| Choosing a calling | "Edge sharpens two sure crits", "one piercing Called Shot", "a Watchfire that burns back". Blind choice: nothing says which is easy to start with | That Kindler is "the healer", so weak alone. He went furthest | "Good first choice" on the Kindler or the Carver; one plain sentence each: "Rerolls to charge one big hit" (S, Narrative) |
| "Weapon accent · rank 4 · 300 points" | A lock over the hero's feet, before a single fight | That something is missing | Hide it until rank 1 (S, UX) |
| Practice, first bubble | "Skip" and "Next" | That a tutorial is for reading | No Next on a gesture (S, Core) |
| Practice, starters | "Your starters. Set Your Feet works from floor 1, True Edge from floor 5, Blood Price from floor 10": six new names in two lines, no meaning | That they must remember them | Drop the step; show each when it opens (S, Narrative) |
| Practice, last bubble | "the Heat, the doors, the merchant by the fire": Heat is locked until a first win | That Heat is around the corner | "Thirty floors. The top is the prize. Fall, and you keep your marks." (S, Narrative) |
| Floor 1, the fire | "Double-tap your hero" is the only instruction, and opens an empty gear page. The flag is the way on, and says so only once tapped | That they are doing it wrong | "Tap the flag to fight", first (S, UX) |
| Before the fight | "(scaled to level 1)", "Mana 4/4 · Spells: —", "Equipped Die · Lucky Die" | That mana matters to a Carver | Cut the line when there are no spells; cut "scaled" (S, UX) |
| First fight | Squares at the top (0/3, 1), a purple tile, a tick on the health bar, "×3" by the foe, Dodge, Crit, Block 3%, "FAST OFF", "Kept 0/1" all arrive in the first three floors | That ×3 means the foe hits three times. It is its **weakness** | Show the tile and the ×3 with a word the first time: "weak to lightning" (M, UX) |
| First roll | "Attack 3": is it good? The foe's bar turning grey is the best explanation there is | | Keep it; it is the right idea |
| Rerolling | Nothing says why you would reroll a decent strike. For the Carver, the Drawer and the Tracker this **is** the game; for the Inker it is a mistake | That a reroll is for a bad roll | The bar pulses when a roll feeds it, with "+1" and, once, "rolled away faces count" (S, UX; not for the Inker) |
| First pouch | Three backs and no words until one is lifted | That it is luck | The three words under the backs: Gear, Supplies, Wager (S, UX) |
| First cards | "ARM 1", "Light Resist 1", "Earth Dmg 1" | | "Armour 1"; the resistances in small (S, UX) |
| Floor 2, weather | "Not yet legible. Enough Perception, and their dice show." | That something is broken | "Your Perception is too low to read the foes' dice." (S, Narrative) |
| Floor 2, sudden event | "A stair in the wall… an Elite stands in the fight's place" | That Elite is a rank of theirs | "a much stronger foe" the first time (S, Narrative) |
| "Choose a clan" | Three banners. "Craft, restraint, blades by invitation. Standing 0/6. STR · CON" ([picture](tower-mechanics-2.10.411/clan-info.png)). **The blindest choice of the climb** | That it is for life | See "Clans" |
| "Level 2" | "Choose one card. A skill also raises a stat by 1", a radar with eight unnamed icons, a skill that tells a story | Prettier picture, better card | The skill's effect in numbers (#1744); the radar only for a stat card (S, UX) |
| "Place your new skill" | "Tap a face to put it there. Locked faces keep their skill." and a red line: "Holy Light is lost for the rest of the climb" | That taking a skill was a mistake | "Your die has six sides. Which one becomes Radiant Judgment?" (S, Narrative) |
| Floor 4, doors | The clearest screen so far. "d20", "a Hex", "Shrine", "Parley" are new words | | "Talk your way past" under Parley (S, Narrative) |
| Death | "Wardens ask for a word. You offered a die." A joke, no reason | That it was bad luck | The reason first: "Brine Jack hit for 9 twice; you had no potion" (S, Narrative) |

## Words used before they are explained

**Never explained in floors 1 to 5:** Edge, Aim and Fire once the practice is over · crit · pierces · Flurry · Trail · Elite · Warden · Hex · affix names as "Frenzied" in a title · doctrines ("The Short Con", "The Writ") · Standing 0/6 · STR, DEX, CON, WIS, INT, CHA, PER ·
Resist · d4 to d12 · oath ("Unsworn") · Marks ("The Ash Marks you earn buy perks", which they do not, #1740) · mastery · Refusals.
**Explained, but only behind a tap nobody suggests:** Fury and Watchfire (the small flame), Momentum and the Tide (the hero's sheet), every face of the die (hold the die: a very good sheet, [picture](tower-mechanics-2.10.411/die-sheet.png)).
**Two words for one thing:** starters / First strokes · Strike / Slash / Attack · mana / ink · guard / Defend / Ward · spells / Lines · Level 2 / rank.

## The five lightest fixes for a newcomer

1. The goal, in one line at the door: "Thirty floors. Climb as far as you can; what you learn is kept, what you carry is not." (S, Narrative)
2. No Next where Vica asks for a gesture (S, Core).
3. "Tap the flag to fight" on the first landing (S, UX).
4. "Hold the die to read it", said by Vica: it opens the best explanation in the game (S, Narrative).
5. In fights, show less at first: Momentum, FAST, Kept and the odds from floor 3 or 4 on (M, UX).

---

## How it was played, and what that is worth

*Corrected the same evening:* the first version said that nothing explains faces rolled away, free lines or a scattered Aim. My first climbs had the practice fight switched off for four callings; Vica does say these. The advice stands: repeat it in the fight.

The real app, kept open and driven tap by tap (`test/qa_tower_hand_test.dart`), 412 x 860, English, on the live layout, with the real foes and real dice. New saves with nothing
unlocked. Every kind of decision was made by hand first. After the first few floors, **routine rounds were played by a small script applying the rule I had just worked out**
(for example "reroll until the meter is full, then strike"), and the last climb or two of each calling also took its rewards by a fixed order. So the lessons come from hand play; the
depth reached in the later climbs is partly the script's. My rule rerolled for the Inker's Edge, which costs him climbs, did not cast the Kindler's spells, and it drank only one potion at a time.

| Calling | Climbs | Deepest floor | What ended the best one |
|---|---|---|---|
| Kindler (human) | 1 (and one fight for the Fire) | **19** | a pack of three: 51 health to 0 in 2 rounds, 4 potions left |
| Drawer (voidkin, then dwarf) | 2 | **17** | a pack of two |
| Inker (elf) | 2 | **11** | one blow of 38 at 22 health |
| Tracker (elf) | 3 | **9** | a pack of two at 8 health |
| Carver (dwarf) | 3 | **7** | 31 health to 0 in one round |

A few climbs each: an impression, **not** a win rate. Two more climbs used a seeded save (3 wins, 600 marks, clan favour) for Heat, the shop and the Green Descent.
Five more climbs were lost on floor 1 because I closed the app during a fight, which is a finding ([#1742](https://github.com/warning18/narrativeapp/issues/1742)).

---

# The callings

## Carver (warrior): Fury

1. **Told:** "Front line: carves Fury, then a heavy blow", and, behind a tap on a small flame icon: "Each hit you land, and each blow that reaches you, adds 1. At 5 the next damaging face is a
   heavy blow x2.5". Vica's practice adds the engine, once: "a face you roll away keeps its notch". The fight never repeats it, and the Carver is the only calling with no (i) beside its bar.
2. **Best play:** roll; unless it kills, reroll twice to collect Fury from the faces that go by; at five, confirm the first damaging face, a skill if possible (Bastion Slam showed 8 and dealt
   20). **Wrong first:** I confirmed every decent strike and had two Fury by the third round.
3. **Feel:** the heavy blow lands well. Getting there is slow, and the Guard face **keeps itself and ends the rerolls**, so about one round in five (18 of 90) ended on a Guard I had not chosen. The weakest of the five
   in my hands: three climbs, none past floor 7.
4. **Bugs:** the preview leaves the x2.5 out ([#1745](https://github.com/warning18/narrativeapp/issues/1745)).
5. **Improve:** (a) an (i) on the Fury bar that says "faces you roll away count" (S, UX/Narrative); (b) the heavy blow in the preview (M, UX/Core); (c) a tap to let go of the Guard that kept itself (M, Core).

## Drawer (mage): ink and lines

1. **Told:** "Pours ink, draws lines; frail up close". The Lines page gives each line's effect and cost, the best explained thing in the Tower. Vica says to draw "between rolls, before you confirm", and that poured ink stays. The fight does not repeat
   it, and nobody says that you may draw several in a round.
2. **Best play:** each round, open Lines and draw Sharp Stroke (2 ink) before anything else, reroll to pour more ink, draw again, then confirm. It hit for 10 when a strike did 4, one-shot a 19-health
   foe on floor 4 and beat the floor-5 Warden in one round, the floor-10 boss in five. Keep Frost Flick for a third stack. **Wrong first:** I treated him as a striker. The first climb died on floor 2
   (12 health against an Elite) and the second was at 1 health on floor 3 with the ink full.
3. **Feel:** the best of the five once found: something to decide every round. Too strong next to the others, as the simulator says too (#1732). The die itself hardly matters.
4. **Bugs:** the First strokes sheet calls all three "ready" on floor 1 while the bar shows F5 and F10 ([#1744](https://github.com/warning18/narrativeapp/issues/1744)). His die says MANA, everything else says ink.
5. **Improve:** (a) one sentence in the practice fight and on the Lines panel: "Lines are free: draw, then still confirm your die" (S, Narrative/UX); (b) the ink left after each line on the button
   (S, UX); (c) lower Sharp Stroke rather than his health, so that the die counts again (S, Core).

## Inker (rogue): Edge

1. **Told:** "Edge sharpens two sure crits". In a fight, **nothing** explains Edge: the (i) lists the First strokes, which say "carves 1 Edge **too**", as if you knew the rest. Vica's practice fight says it well ("each striking face adds 1 the moment it lands, rerolls too"); after it, nowhere.
2. **Best play:** **keep the striking faces** and let the Edge fill as you strike; reroll only a face that does not strike. At five, confirm a skill rather than a plain strike: Backstab showed 18 and dealt 30.
   *Corrected on 23 December:* I first advised rerolling to gather Edge, which is how I played. Core's sweeps say it loses climbs: 15.6% of wins falls to 8.8%, and QA's own L3 had already shown the "fishing" Inker behind (8.2%).
3. **Feel:** the most exciting. The floor-10 boss fell to a full-Edge strike with 4 health left, the best moment of the whole session. The bar is too dark to read (#1731).
4. **Bugs:** #1745, the same as Fury.
5. **Improve:** (a) the core's rule first in the (i), the First strokes after (S, UX/Narrative); (b) "+2 crits" on the strike when the bar is full (M, UX); (c) a brighter Edge (S, UX).

## Kindler (cleric): Fire

1. **Told:** "Heals and shields; a Watchfire that burns back", and behind a small flame icon: "Healing past full feeds a fire that takes blows first; what is left at the round's turn burns the enemy for x2".
   Clear, but hidden, and it reads as a bonus. It is the engine. Vica explains the fire but not that healing at full health feeds it.
2. **Best play:** at full health, cast **Mending Light twice before confirming**: 4 mana for 10 Fire, which soaks 10 damage or burns for 20, and the die is still yours. A 30-health foe was gone in two rounds. Mana faces keep
   it going. **Wrong first:** I went to floor 19 striking with Holy Light and Radiant Judgment and never fed the fire on purpose. I found the combo only when I went looking for it, after that climb.
3. **Feel:** played as a striker: safe, strong, dull. Played with the fire: clever. A healer who wants to be at full health is a fine idea, and the game keeps it to itself.
4. **Bugs:** the recap said "No spell in your hand" to a hero with two spells. The placing step twice advised overwriting Holy Light, his best strike.
5. **Improve:** (a) when he is at full health, show Mending Light as "+5 Fire" (S, UX); (b) have Vica make him cast it at full health (S, Core/Narrative); (c) check the numbers: 4 mana for 20 damage a round
   looks like more than a line of the Drawer's; the simulator's bot may not play it (M, Core).

## Tracker (ranger): Aim

1. **Told:** "Careful aim for one piercing Called Shot". At five the bar says "CALLED SHOT x1.5 · pierces", the only calling that names its payoff on the bar. Vica warns that a reroll at full Aim can **lose** it ("confirm rather than reroll!"); I had skipped her lesson, and the fight itself did not stop me.
2. **Best play:** reroll to gather Aim, and at five confirm the first strike at once. **Wrong first:** at five I rerolled for a better face, got a Guard, and the Aim scattered.
3. **Feel:** the idea is good, the reward is small: x1.5 on a 5 is 8, after a round of preparing. Long fights: 8 to 11 rounds against one foe on floors 4 and 8, so most potions went there.
4. **Bugs:** #1745.
5. **Improve:** (a) "Reroll scatters your Aim" on the button when the bar is full (S, UX); (b) x2, or keep one Aim after the shot (S, Core, to simulate); (c) the pierce shown against armour (S, UX).

---

# Clans

Ten climbs on new saves, following one clan on purpose in each (played with the script described below, my choice of clan): **27 Level Ups.**

| Following | Climbs | Offers | The clan was missing | Highest standing | Ended on floor |
|---|---|---|---|---|---|
| Compact (Carver) | 2 | 4 | 0 | 3 | 5, and one still going past floor 7 |
| Mire (Tracker) | 2 | 4 | 0 | 3 | 5, 10 |
| Dominion (Drawer) | 2 | 7 | 3 | 2 | 9, 11 |
| Vigil (Kindler) | 2 | 7 | 3 | 2 | 12, 10 |
| Crows (Inker) | 2 | 5 | 2 | 2 | 9, 6 |

- **Which three?** Drawn from the clans the hero can meet. The dwarf Carver knows only three, so it was the same three every time (Dominion, Vigil, Compact). With four or five, **the clan I followed was missing 8 times out of 27**, and
  once twice in a row. Dominion was on offer 21 times out of 27, the Crows the least.
- **Did the choice feel real?** The first one no: three mottos and two abilities. From the second on it is obvious (the one you began) or impossible (it is not there). It never felt like weighing two good things.
- **Can you tell what a clan is good for before choosing?** No. "Patience, courtesy, secrets kept" does not say Tracker, and the two abilities are the only clue. What came out: the Vigil dealt Quick Heal three times out of four, the Crows Venom Hex three times
  out of three, the Mire animals twice; the Dominion a bit of everything. **The clans do have a taste; the screen keeps it secret.** Stoneskin upgrades came from everyone (all dwarves).
- **Do rivals matter?** Lifting a skill shows "Vigil +2 · Dominion -1 · Mire -1…": a price in a currency nobody has explained. One skill from a rival took a point back from two other clans. A rival then "races you up" once ("you took gifts from their enemies"), which is a nice touch.
- **The oath** never came in these ten climbs: it opens after the floor-10 boss, and only two went past. In the first round it came at floor 15 with standing 2 and 3 of 6. "Swear to Lantern Dominion?" does not say what you gain or give up. It gave a die.
  **Not worth following a clan for,** as a new player: six standing is out of reach, and the reward is not named.

**Improve:** (a) under the motto, what the pouch leans to: "Heals and armour" (S, Narrative); (b) the clan you hold most standing with is always among the three (S, Core, to simulate); (c) what standing gives, at 2, 4 and 6, on that same card (S, UX);
(d) the oath's gain and price before "Swear" (S, UX/Narrative); (e) at standing 0, skip the minus signs (S, UX).

---

# The rest of the Tower

## Dice, keeping, rerolling

- **Told:** "Drag a die onto a fighter, or tap it; tap again to keep it". Enough. But "Last roll: these faces resolve when you confirm" also flashes after the first roll, and on the real last roll there is no
  Confirm: the round plays itself (#1744). **Learned the hard way:** the last roll leaves no time to cast. Cast before it.
- **With one die, keeping means little:** it is confirm or reroll. It would start to matter with two dice in the same roll, which I only had for one fight.
- **A second die is one of the best rewards.** The floor then asks "Fight with Starter Die / Tearglass Die" with all the faces shown ([picture](tower-mechanics-2.10.411/two-dice.png)). With five dice it is a long stack of buttons.
- **Improve:** a real pause on the last roll, or honest words (S, UX); a carousel for three dice and more (M, UX).

## Skills and their faces

- **A skill card never says what it does** ([picture](tower-mechanics-2.10.411/place-a-skill.png)): "A heavy, telegraphed strike thrown with eve…". No number on the card, once lifted, on Confirm or when placing it. I chose by name. Taking one
  is Take, Confirm, Place it here: three steps.
- **The thumb's advice was bad three times:** Holy Light twice and Aimed Shot once would have gone, with a plain 1-point face free to take. **Best play:** ignore it, overwrite a plain Strike or Guard.
- **Upgrades** say "Rank 2 to 3" without the gain. The same face is called Strike, Slash or Attack depending on the screen.
- **Improve:** the effect in numbers on every skill card, as spells have (M, UX/Core); the thumb on the weakest face (S, Core); one name per face (S, Narrative).

## Fights: foes' dice, wind-ups, packs, potions

- **Foes' dice:** the purple tile shows strike, guard or wind-up when you can read it. Without Perception it is "?" for most of the climb, and then there is no reason to guard. **Wind-up** is printed on some floors
  ("Can wind up: −22"), not in the fight. The Inker died to a 38 with only a "?" to see ([picture](tower-mechanics-2.10.411/one-shot-38.png)).
- **Packs are the wall from floor 16.** Three foes took 41 of 51 health in one round ([picture](tower-mechanics-2.10.411/pack-of-three.png)). One hero with one or two dice has no answer to three attackers a round. Their names cannot be read either (#1727).
- **Potions:** drinking is free, +8 at the start. **Every fight gives one for free**, and nothing says so: the bag says 0, the fight says 1, the recap "Potions left: 0". My first Drawer died without it.
- **Statuses:** poison shows (green bar, falling health). Silence is a surprise: your skill face simply reads "Silenced". Frost counts to three on the foe and is clear.
- **Weather:** well explained on arrival, small in effect (Fire -10%). Fog came on nearly every floor of three climbs in a row and stopped meaning anything.
- **Improve:** a wind-up always visible the round before it lands, whatever your Perception (S, Core); two foes at most act each round in a pack of three (S, Core, to simulate); "1 free each fight" on the flask (S, UX).

## Between fights

| Mechanic | How it plays | Verdict |
|---|---|---|
| **Fire on the landing** | Tap the flag twice to fight. The only hint is "Double-tap your hero", which opens the gear page | Lovely, but the first screen does not say how to go on |
| **Doors** (every 4 or so floors) | The odds, the ability and the price of failing are all shown. Best: Rest under 60% health, Parley at 75% and more, Cache otherwise | The clearest choice in the Tower. "Heal 0 health" on a Shrine is a dead door. A Trial's or a Bargain's door opens on a second card saying the same |
| **Checks** | d20 with the chance in %. I failed a 65%, a 70%, and fell two floors, which "pay nothing the second time" | Tense and fair. The fall costs more in time than in danger |
| **Shortcut** | An Elite for two skipped floors, a loss ends the climb. Taken twice by the Kindler, both won | Good gamble, well written |
| **Parley** | 90% to skip a floor, but you lose its spoils | Clear. Rarely worth it when healthy, a lifeline when hurt |
| **Bargain** | "-3 max health for +1 intelligence", offered to a Kindler | Dull: often a stat the calling does not use |
| **Rival** | Win in 3 rounds, skip a floor | Good pressure. The Fight button is below the fold |
| **Ambush** | The foes strike first | Met once, on a floor I had fallen back to. Fine |
| **Pouches** | Three backs; the content only shows once lifted. Gear for a new hero, Supplies when low | Good. "Three pieces of gear" often deals two |
| **Gear** | Worn / New with green and red numbers | Clear and quick |
| **Trader** | Salve 2, potions 3, boon 15 | Best spending: potions, every time. He sells a Salve at full health. **The boon is broken** (#1741, [picture](tower-mechanics-2.10.411/boon-bought-no-cards.png)) |
| **The Stranger** | A sealed bundle, a charm, a rule | Great mood. The bundle put a shield **in my weapon's slot** without a word (#1743, [picture](tower-mechanics-2.10.411/bundle-shield-in-weapon-slot.png)). The charm does not say what it does |
| **Bosses, Wardens** | Bigger and animated | The best fights: one foe, long enough for the engine to turn |

## The 13 kinds of reward

Seen and taken: gear, supplies, purse (coins), skill, upgrade (rank-up), training (a stat), die, spell or line, rule, clan oath. Rules ("Grudge: every setback and every bargain sharpens your blows",
[picture](tower-mechanics-2.10.411/rule-card.png)) read well but give no figure either. **Not met in play: fusions, the rare cards and the clan's gifts beyond skill cards.**

## Oaths and standing (see also "Clans" above)

- **Told:** a motto and three nouns ("Coin, contracts, the long game") and two abilities. Not what a clan's pouch leans towards, nor what the oath **does** or costs: "Lamps lit, books closed: it will keep you". I swore blind, and got a die.
- Taking one clan's card lowers others by 1, told by a toast after the fact. The toast lies over "Go through" and took my tap (#1744).
- **Best play:** stay with one clan; the oath came at floor 15 with standing 2 or 3 of 6.
- **Improve:** the oath's three effects in three lines before "Swear" (S, UX/Narrative); each clan's leaning ("more healing cards") in the pantheon (S, Narrative).

## Between climbs: Marks, mastery, Heat, the Green Descent

- **Marks** ([picture](tower-mechanics-2.10.411/marks-shop.png)): 5 to 33 for a climb. The first unlock costs 6, a good hook. Then the Perks, the reason to go on, **stay sealed for good** (#1740). Two empty headings, some grey rows with no reason, and
  the clan page hides half the clans you earn favour with.
- **The end screen** is good: who killed you, the last blows, the marks. Its advice is often beside the point ("Carry another die" to a hero with 3 potions left; "No spell in your hand" to one with two).
- **Mastery:** 27 points for the climb to floor 19, rank 1 at 25: a "Lamp-bearer" title. Seen, not explored past rank 1.
- **Heat** (seeded save): a clear ladder, each step in one line with its marks. "A little harder" could be a figure. Played for one floor only.
- **The Green Descent** (seeded save, Tracker, to depth 5): choosing the way down on the map is the best structural idea in the game ([picture](tower-mechanics-2.10.411/descent-route.png)). Several steps offered "one way down", so no choice. Its fights still look like the Tower's (#1728).

## Not reached or not played

Floors 20 to 30 and the last boss; fusions, rare cards, gambles beyond the pouch, the smith, the three rare merchants (the L3 bought from them); clan ranks 4 and up, mastery past rank 2, Heat past one floor,
the Descent below depth 5; sound and touch. The app ran as a test on a computer: how it feels in the hand, and how long a round takes, need the phone.

---

# Bugs filed

[#1740](https://github.com/warning18/narrativeapp/issues/1740) Perks sealed for good (Core, High) ·
[#1741](https://github.com/warning18/narrativeapp/issues/1741) the Market's boon (UX, High) ·
[#1742](https://github.com/warning18/narrativeapp/issues/1742) closing the app in a fight ends the climb (the user's call) ·
[#1743](https://github.com/warning18/narrativeapp/issues/1743) the sealed bundle and the bag (UX/Core) ·
[#1744](https://github.com/warning18/narrativeapp/issues/1744) cards and screens that say too little (UX/Narrative) ·
[#1745](https://github.com/warning18/narrativeapp/issues/1745) the preview without the payoff (UX/Core) ·
[#1747](https://github.com/warning18/narrativeapp/issues/1747) Vica's Next skips the gestures (Core/UX).
Guards: `qa_tower_perks_open_test` and `qa_tower_market_boon_test`, both failing on this version and skipped until the fix.

# The ten first improvements, ranked

| | What | Size | Owner |
|---|---|---|---|
| 1 | Open the Perks to new players (#1740) | S | Core |
| 2 | Show the boon's three cards in the Market (#1741) | S | UX |
| 3 | The full meter's payoff in the damage preview (#1745) | M | UX, Core |
| 4 | What a skill does, in numbers, on its card and when placing it: the sheet shown when you hold the die already has them | M | UX, Core |
| 5 | Each calling's engine where it is used: no Next on Vica's gestures (#1747), the (i) opens on the core, Lines say they are free, Mending Light says "+5 Fire" at full health | S | Core, UX, Narrative |
| 6 | Do not lose a climb to a closed app: resume the same fight with the same dice (#1742) | M | the user, then Core |
| 7 | Packs of three: two foes act each round, and their names can be read (#1727) | S to simulate | Core, UX |
| 8 | A wind-up always seen the round before it lands | S | Core, UX |
| 9 | "One free potion each fight" on the flask, and a recap that notices unused potions | S | UX, Core |
| 10 | The first landing says how to start: "Tap the flag to fight" before "Double-tap your hero" | S | UX |

Then: the Carver's self-kept Guard, the Tracker's x1.5, and the Drawer's Sharp Stroke (#1732), which Core should weigh with its own numbers.

# How to play it yourself this way

`QA_HAND=<folder> flutter test --timeout none test/qa_tower_hand_test.dart` keeps the app open; write commands to `<folder>/cmd` (`tap <key>`, `text <words>`, `turn`, `shot <name>`...), read `<folder>/state` and `screen.png`. The save stays in `<folder>/prefs.json`.
