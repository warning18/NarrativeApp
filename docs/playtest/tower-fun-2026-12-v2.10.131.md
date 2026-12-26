# The Tower: is it fun? A player's playtest (December 2026)

Player session, branch `claude/player`, played on `main` at v2.10.131 (commit `cec8d11`).

## Verdict

The Tower has the bones of a good roguelike. Its best moments are its event
cards: a Parley, a Shortcut or a Bargain shows the odds, what you win and what
you lose in plain words, and then a big d20 lands. The death screen tells you
which blows killed you and gives you a hint. Those moments are what a roguelike
is made of. Between them, the climb is thinner than it looks. Loot is picked
blind (gear cards show no numbers). The level-up hand is usually one real card
and two "+1 to a stat" cards. I never had more than one die, so most rounds
were "Attack 6, confirm". Fights get long and grindy from the first Warden on.
Coins never bought me anything. Of my six climbs, none got past floor 10: two
of the three good runs ended at floors 9 and 10. The Mage died on floor 2 and
floor 3, because it starts every fight with 0 mana. Heat stays locked until
you win all 30 floors. I wanted another climb after the first one; by the
fourth, I wanted the floors 1 to 10 to stop being the same.

| # | Criterion | Score (1–5) | In one line |
|---|---|---|---|
| 1 | Meaningful choices | 3 | Events are real trade-offs; loot, level cards and pouches mostly are not |
| 2 | Build variety | 2 | Callings feel different, but one die per climb makes every climb play alike |
| 3 | Risk and reward | 3 | Shortcut, Parley and Gamble are tempting and fair; coins and Heat give nothing to push for |
| 4 | Pacing | 2 | Floors 1–4 are brisk; Wardens drag (8–17 rounds); the 30-floor arc is never seen |
| 5 | Clarity | 2 | Good tips and a good death screen, but blind gear, a tiny wind-up warning and a door that hides its penalty |
| 6 | Tension and death | 3 | Fights feel dangerous; some deaths are one big blow you did not see coming |
| 7 | Progression and replay pull | 3 | A strong first pull (marks, perks, unlocks), slowed by low marks and a far-off Heat |
| 8 | Feel | 3 | The d20 card, the gamble reveal and the tarot hand feel good; the falling petals cover text |

## How I played

- **The real app in a browser.** I installed Flutter 3.47.9 (CI's version),
  ran `flutter build web --release`, served `build/web` locally and drove it
  with the pre-installed Playwright/Chromium at **360×800**. I read each screen
  from screenshots and from the accessibility (semantics) tree, like a player
  reading the phone. No `lib/` code was used to decide anything.
- **My choices.** I chose every door, event, Shortcut, level card and Bargain
  by hand from the screen. To finish six climbs, I scripted only the routine
  steps, with rules of my own (not `tower_bot.dart`):
  - Dice: roll; if a die shows a 0–2 Attack, Guard or Heal and a reroll is
    left, reroll once (never when the die already shows KO); then confirm.
    Drink a potion below 35 % health. In the Mage climbs, also cast the first
    damage spell when possible.
  - Pouch: Gear, unless I was low (then Supplies); Gamble whenever offered.
  - Gear: the first card of the hand. In the compare dialog, keep the new piece
    unless it shows a red minus.

  When the script met a screen it did not know, it stopped and I chose.
- **Save edit (said openly).** Heat opens only after a full 30-floor win, and
  the Ranger costs 25 marks after the Cleric. After climb 3, I added 30 marks
  and set the save to "won at the plain Heat" (`heatWon: 0`) in the browser's
  storage. I then bought the Ranger in the Marks screen like a player would.
- **Trial switches.** Climbs 1–2 used the default settings. In climb 3 I turned
  on *Roll for me* and the fight's *FAST* toggle. From climb 4 on, *riskier
  gamble*, *Presence* and *more to buy* were on as well. I could not see any
  effect of Presence or riskier gamble: I took no gamble after turning them
  on, and no foe visibly broke early. I never entered a shop, so *more to buy*
  went unseen too.
- **Not judged:** sound and vibration (headless browser), and real-phone
  smoothness. The times below come from my script, which waits on purpose
  between taps, so read them as rough.

## Climb logs

| # | Hero | Heat | Settings | Reached | How it ended | Marks |
|---|---|---|---|---|---|---|
| 1 | Orc Warrior | Plain | default | floor 10 | Boss *The Legate's Champion* (168 HP), round 10; it had 59 HP left | 13 |
| 2 | Elf Rogue | Plain | default | floor 4 | *Armoured White Soldier*: "Heavy Windup −18" on a 24-HP hero | 3 |
| 3 | Dwarf Cleric | Plain | Roll for me, FAST | floor 9 | Elite *Armoured Grey Candle* (110 HP), round 8, potions gone | 12 |
| 4 | Human Mage | Plain | all trials | floor 3 | *Armoured Sentinel of the Choir* (Radiant Judgment −5 ×3) | 2 |
| 5 | Human Mage | Plain | all trials | floor 2 | *Armoured White Soldier* (Heavy Windup −12) | 1 |
| 6 | Elf Ranger | Embers (Heat 1) | all trials | floor 7 | *Inquisition Warden*, round 6, potions gone | 12 |

**Climb 1: Orc Warrior.** The three decisions that mattered most:
- the Supplies pouch on floor 2 (3 potions); they saved me on floor 3 at
  5/31 and against the floor-5 Warden at 3/34;
- refusing the Tally-Clerk (+1 STR for −4 max health);
- a Parley on floor 8 that failed (5 + 4 against 11), so I fought two foes
  anyway.

Good: the strength test's d20 card (17 + 8 = 25, PASSED,
[08](img/08-d20-roll.png)); the face-down gamble turning "Gilded"
([11](img/11-gamble-reveal.png)). Flat: one Lucky Die d6 all climb, so nearly
every round read "Attack 6" or "Attack 7"; a blind gear pick that would have been
a downgrade (Splintered Spear ATK 2 for my ATK 3; I backed out with Change). The boss fight
([12](img/12-boss-death.png)) went 10 rounds and I lost it from 23/40. The end
screen's hint, "Carry a die other than your calling's", was exactly right, but
nothing in the climb had offered me one ([13](img/13-end-screen-hint.png)).

**Climb 2: Elf Rogue.** I rerolled the level hand (the reroll costs coins: 3,
then 5) and took *Rotting Mark*, a die-crafting gift, which is a great idea.
I signed the Tally-Clerk (+1 DEX for −3 max health) and took a gamble at low
health (my rule's mistake). On floor 4, an *Armoured White Soldier* went from
"a blow −7" to "Heavy Windup −18" and killed me from 11/24 in one round. The
wind-up is shown, but only as a small effect icon beside the foe's name
([14](img/14-windup-small-icon.png)); at phone size I did not see it. The death
screen named the blow ([15](img/15-windup-death-tally.png)), so I learned what
had happened, but too late for the fight.

**Climb 3: Dwarf Cleric, Roll for me + FAST.** The cleric's die is the most
varied I played (Holy Light, Prayer, Stoneskin, Mana, Attack), and its fights
felt like decisions about when to heal. *Roll for me* cut a round to about 1.5
taps. On floor 6, round 1 hung on "Rolling…" with the die unrolled until I
tapped the button myself ([16](img/16-rolling-stuck.png)). The STR Trial door
promised "Pass: a finer chest above"; after the fight it turned into a forced
"Setback" whose fail was "fall to floor 3" ([07](img/07-trial-door-becomes-fall.png)).
I chose Rest over a Rival on floor 8. I died on floor 9 to a 110-HP armoured
elite after starting the fight at 17/47.

**Climbs 4 and 5: Human Mage, all trials on.** The pre-fight screen reads
"Mana 0/7 · Spells: Arcane Bolt, Mana Ward" ([17](img/17-mage-mana-zero.png)).
With 0 mana and 20 health, the Mage could not cast in the opening rounds, and
it hit with 1–5 damage. Floor 1 took **10 rounds** against a 13-HP foe and
left me at 3/20, so I entered floor 2 at 6/20 and died there. The first Mage
climb died on floor 3. Of the five callings, this is the only one that felt
broken rather than hard.

**Climb 6: Elf Ranger, Embers (Heat 1).** Floor 1 offered a Shortcut: beat an
Elite to skip floors 2–3, or lose and end the climb ([18](img/18-shortcut.png)).
I took it and won in 2 rounds: the best "push your luck" moment of the whole
test. The Ranger's *Trail* (the die shows the face it deals next) is a
smart, readable twist. Then the floor-5 Warden (*Smuggler Captain*, 66 HP) took
**17 rounds and 24 taps**. I refused a second Shortcut on floor 6 at 20/40
health, and the attrition of floors 6–7 (no healing between floors, no potions
left) ended the climb on floor 7.

**Marks earned:** 13, 3, 12, 2, 1, 12 (Embers ×1.25 in the last). The cheapest
perk costs 40 and the dearest 70 ([20](img/20-perks.png)): three or more good
climbs per perk.

## Scores, with the evidence

### 1. Meaningful choices: 3/5
- **Strong:** the event cards. Parley ([10](img/10-parley.png)): "70 %, Pass:
  no fight; Fail: the fight goes ahead; you give up this floor's spoils, its
  card and the healing a win brings". The Shortcut and the Bargain
  ([09](img/09-bargain-tally-clerk.png)) work the same way. Each is a real
  trade-off with the stakes on the card.
- **Weak, loot:** the gear cards show a name and "GEAR" over a blank body
  ([02](img/02-gear-cards-no-stats.png)). The numbers (ATK 2 +2, ARM 1,
  resists) appear only after **Take**, in the equip dialog
  ([03](img/03-stats-only-after-taking.png)). Picking gear is a guess.
- **Weak, level-ups:** in 4 of the 7 level hands I could read, two of the
  three cards were "+1 to a stat of your choice" trainings, and only one hand
  had none ([21](img/21-level-clan-cards.png) is that one). Most levels offer
  one real build choice.
- **Weak, doors:** floor 4's doors were Bargain or Merchant / STR Trial / Rest
  in three of the four climbs that reached floor 4 ([06](img/06-doors-floor4.png)). Rest
  was offered at full health ("Health is full: nothing to heal"). The Bargain
  was the Tally-Clerk every time (3 of 3 Bargains I opened).
- **Weak, pouches:** Gear / Supplies / Purse is "Gear unless I am low". The
  Purse never mattered, because coins never mattered (score 3).

### 2. Build variety: 2/5
- The callings do feel different: Warrior Shield Bash and Berserk Rage; Rogue
  Flurry (two strikes at 55 %) and Backstab; Cleric heals and Stoneskin;
  Ranger Trail and Aimed Shot.
- But I was **never shown a die card** in six climbs, so a climb's
  rounds look the same from floor 1 to its last. Climb 1's dice log is "Attack
  6/7, Heavy Attack 8, Berserk Rage 9–14" on repeat.
- Clan gifts such as *Rotting Mark* (lay a strike on a die face) and
  *Sundering Roar* are the interesting pieces. They come one per level, among
  two trainings.

### 3. Risk and reward: 3/5
- **Tempting and fair:** the Shortcut (win: skip two floors; lose: the climb
  ends), the Parley (skip a fight, lose its spoils), the Bargain (+1 stat for
  max health) and the face-down Gamble ([11](img/11-gamble-reveal.png)).
- **No pull:** coins. I ended climbs with 11, 0, 10, 2 and 1 coins, all
  "(lost)". On floor 4 I had 3 coins in front of a Merchant, so I never went in.
  The coin pull is close to nothing.
- **Hidden risk:** the STR Trial door says only "Pass: a finer chest above".
  The forced card after the fight adds "Fail: fall to floor 3" and "1 setback
  left on this climb" ([07](img/07-trial-door-becomes-fall.png)). The risk
  should be on the door.
- **Heat** is a good ladder (Embers: "every foe hits a little harder, marks
  ×1.25", [19](img/19-heat-picker.png)), but it opens only after a full win.
  A player who dies around floor 10 never sees it.

### 4. Pacing: 2/5
- **Taps per round:** 2–3 by default (Roll, maybe Reroll, Confirm); about 1.5
  with *Roll for me*. Examples: climb 1's floor-5 Warden took 8 rounds and 21
  taps; climb 3's took 9 rounds and 15 taps (Roll for me); climb 6's took 17
  rounds and 24 taps.
- **Early floors** are brisk: 2–4 rounds. **Wardens and later floors** drag:
  8–17 rounds, mostly the same face.
- **Dead time:** two screens per floor that are not choices (the pouch, then
  the hand inside it), an equip dialog after every piece of gear, and the floor
  screen before each fight.
- **The arc:** I never reached floor 11. The Middle Halls and the Crown exist
  on the door screen, but a first-week player may not see them.

### 5. Clarity: 2/5
- **Clear:** the clan rule tip before a fight ("The Writ: every third round
  silences your skill faces", [22](img/22-fight-screen.png)); a "KO" tag on the
  die when the roll kills; odds on every check; the death screen's "Last blows"
  ([13](img/13-end-screen-hint.png)).
- **Unclear:**
  - gear numbers are missing on the card (score 1);
  - the foe's big wind-up is only a small icon ([14](img/14-windup-small-icon.png));
  - every foe's name carries a "×3" badge, and I could not tell what it meant;
  - the Trial door hides its fail (score 3);
  - the Mage's "Mana 0/7" is shown, but nothing says how to get mana before
    round 1.
- **Tutorial text that misleads:** floor 1's tip "The Short Con" talks about a
  "Salt Crow" while the foe on screen is a "Slum Thug" (of the Salt Crows): I
  read it as a different foe.

### 6. Tension and death: 3/5
- Fights feel dangerous at the right times: the floor-3 "Sentinel of the
  Choir" took my Warrior to 5/31, and the floor-5 Warden to 3/34. Drinking a
  potion at 3 HP felt great.
- Some deaths are a spike, not a story: the 18-damage wind-up on floor 4 (24-HP
  Elf); the Mage on floors 2–3.
- Attrition decides climbs: health carries from floor to floor (only level-ups
  and Rest heal), so the climb is often lost one fight before the one you die in.
- Every death screen shows the last blows, the potions left and a hint ("Keep a
  couple of potions in the bag", "Carry a die other than your calling's"). This
  makes a death teach something.

### 7. Progression and replay pull: 3/5
- After climb 1 (floor 10, 13 marks), I wanted another climb right away. The
  Marks screen has a clear tree: Cleric 15, Ranger 25, clans, starting dice
  and items, and perks of 40–70 ([20](img/20-perks.png)).
- A bad climb earns almost nothing (3, 2 and 1 marks), and perks are far off.
  Heat, the main ladder, is locked behind a full win.
- "Climb again, same hero / other hero" is one tap from the death screen. Good.

### 8. Feel: 3/5
- **Good:** the d20 check card ([08](img/08-d20-roll.png)); the face-down card
  and its reveal ([11](img/11-gamble-reveal.png)); the tarot-card hands; the
  floor ladder on the left; the night tower art.
- **Not good:** falling petals and leaves drift over buttons and card text on
  most screens ([04](img/04-third-card-hidden.png), the "Take" button). The
  fanned hand at 360 px hides most of the third card (next section).

## Bugs met while playing

1. **The third card of a fanned hand can hardly be tapped at 360 px.** Its tap
   area is about 20 px left of where it is drawn. The accessibility tree puts it
   at x 160–299, while the card shows at about x 185–320, mostly behind the
   middle card. Taps on its visible right edge do nothing. Only a strip at about
   x 272–299 works ([04](img/04-third-card-hidden.png),
   [05](img/05-third-card-tap-strip.png)). It hid the Purse's coins and the
   Gamble's face-down card. Swiping up did not help. Owner: UX
   (`clan_offer_gifts.dart` `ClanHandFan` / `tower_offer_view.dart`).
2. **"Roll for me" hung on "Rolling…"** in round 1 of climb 3's floor-6 fight
   (after a level-up and stat pick). The die stayed "?" until I tapped the
   button ([16](img/16-rolling-stuck.png)). It happened once. Owner: Core (the
   fight's behaviour).
3. **The floor screen's Fight button** reported its tap area at x≈14 (off the
   left edge) on one floor. The drawn button at x≈86 still worked. This may
   only affect screen readers.

## Top 10 improvements (fun gained against effort)

| Rank | Change | Evidence | Owner | Picture first? |
|---|---|---|---|---|
| 1 | **Print each gear card's numbers on the card** (ATK +1, ARM +1, resists, and what it would replace). The equip dialog already computes them. | [02](img/02-gear-cards-no-stats.png), [03](img/03-stats-only-after-taking.png); a near-downgrade in climb 1 | UX (Core if a field is missing) | Yes |
| 2 | **Fix the third card's tap area** in the fanned hand | Bug 1, [05](img/05-third-card-tap-strip.png) | UX | No |
| 3 | **Give the Mage mana to open with** (start fights with some mana, or a free first cast) | [17](img/17-mage-mana-zero.png); deaths on floors 2 and 3; 10 rounds for a 13-HP foe | Core | No |
| 4 | **Put the Trial's penalty on the door** ("Fail: fall to floor 3") | [06](img/06-doors-floor4.png) against [07](img/07-trial-door-becomes-fall.png) | Narrative (words), Core (if the door does not know the fail) | No |
| 5 | **Make a big wind-up impossible to miss**: a large banner over the foe with the blow's name and damage, at the start of the round | [14](img/14-windup-small-icon.png), [15](img/15-windup-death-tally.png): −18 on 24 HP, floor 4 | UX (look), Core (expose the number) | Yes |
| 6 | **Offer a second die early** (a die card in a hand by floors 3–5), so builds split and rounds stop repeating | no die card seen in 6 climbs; the death hint asks for one ([13](img/13-end-screen-hint.png)) | Core | No |
| 7 | **Swap a "+1 stat" training for a real card** in level hands (at most one training per hand) | 4 of 7 hands I read had two trainings | Core | No |
| 8 | **Shorten long fights** (Warden health, or damage growth for the player) | Wardens took 8, 9 and 17 rounds; boss 10+ rounds | Core | No |
| 9 | **Fresher doors and events**: more Bargain characters than the Tally-Clerk; no Rest at full health; vary floor 4's door set | Tally-Clerk in 3 of 3 Bargains; the same floor-4 set in 3 of 4 climbs; "Health is full: nothing to heal" | Narrative (new Bargains), Core (door pools, Rest rule) | No |
| 10 | **Give coins and Heat a reason now**: let Embers open on beating the floor-10 boss (not a full win), and make the first Merchant affordable on floor 4 (or bank leftover coins as marks) | Coins lost: 11, 0, 10, 2, 1; Heat needs a 30-floor win | Core | No |

Smaller notes:
- the petals over text are UX's (fewer, or not over buttons);
- the "×3" badge on every foe's name needs a tooltip or a label (UX);
- the "Short Con" tip should name the foe on screen (Narrative).

## What works well and must not be lost

- **The event cards' layout**: odds as a percentage, a bar, the d20 rule
  ("d20 + 4 against 11"), "Pass" and "Fail" in one line each, and a safe option
  ([10](img/10-parley.png), [18](img/18-shortcut.png),
  [09](img/09-bargain-tally-clerk.png)). This is the clearest risk/reward UI in
  the game.
- **The d20 reveal card** after a check ([08](img/08-d20-roll.png)).
- **The Shortcut**: the best push-your-luck choice in the Tower.
- **The death screen**: last blows, potions left, and a hint that fits the
  death ([13](img/13-end-screen-hint.png)).
- **The clan rule tips** before a fight (*The Writ*, *The Short Con*, *Ambush*)
  and the **KO tag** on a killing die.
- **Callings with their own die verbs**: the Cleric's prayers and Stoneskin;
  the Ranger's Trail (next face shown); the Rogue's Flurry.
- **Roll for me + FAST**: they cut taps per round by about a third without
  taking the choice (keep or reroll) away.
- **The Marks screen and perks** ([20](img/20-perks.png)): clear prices, clear
  effects, a reason to come back.
- **One tap to climb again** from the end screen.
