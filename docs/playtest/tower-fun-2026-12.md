# The Tower: is it fun? Second playtest (v2.10.152)

Player session, branch `claude/player`, played on `main` at v2.10.152
(commit `77f66a4`). The first playtest (v2.10.131) is kept in
[tower-fun-2026-12-v2.10.131.md](tower-fun-2026-12-v2.10.131.md).

> **Merged since I played:** v2.10.153 (Shrine and Cache door signs),
> v2.10.154 (petals only on rare cards, a doll badge fix) and v2.10.155. They
> may already fix the blank Cache icon (bug 3, fix 10), the petals note and
> the calling tag over the drag hint (part of fix 9). I have not re-checked
> them.

## Verdict

The Tower got clearly better in three weeks:
- Gear cards print their numbers.
- The hero doll is a joy to turn.
- The floor-arrival pop-in says what a floor will do before you fight.
- Coins now buy things.
- The Bargains have new faces, and the Cache door is new.
- With the trials on, a second die arrives early and Warden fights are shorter.

Three problems take away much of that gain:
- **The trials are silently ignored after an app restart** until the
  player opens Settings, so my first "seasoned" climb played without them.
- **The new foe dice only ever showed "?"** for the five heroes I played, and
  nothing tells the player how to see more.
- **A new player still gets none of the trials** (they are off by default).
  So the Mage still opens fights with no mana, no early die is offered, and
  Embers stays shut until a 30-floor win.

Deaths still come mostly from one or two big blows (−15, −16, −11 ×3) rather
than from slow decisions going wrong. No climb passed floor 9.

| # | Criterion | v2.10.131 | **v2.10.152** | Why it moved |
|---|---|---|---|---|
| 1 | Meaningful choices | 3 | **4** | Gear numbers on the card; real dilemmas (floor-9 Parley, which die to fight with) |
| 2 | Build variety | 2 | **3** | A second die arrives with the trial; still one die per fight, and none for a new player |
| 3 | Risk and reward | 3 | **4** | Coins buy salves and potions; the Cache door and the Shortcut tempt; every gamble I took came up "Gilded" |
| 4 | Pacing | 2 | **3** | Shorter Wardens (7 rounds, against 11); still some 10–15-round fights and three screens per reward |
| 5 | Clarity | 2 | **3** | Gear numbers, the wind-up on the foe card and the arrival pop-in help; foe dice "?", blind die cards and a silent Perks tab hurt |
| 6 | Tension and death | 3 | **3** | Fights are tense; deaths still come from one-round spikes |
| 7 | Progression and replay pull | 3 | **3** | Same pull; the new-player fixes are trials that are off; perks are silently locked |
| 8 | Feel | 3 | **4** | The doll turning, the foe dice throw and the pop-in feel good; petals still cover text |

## How I played

- **The real app.** Flutter 3.47.9 (CI's version), `flutter build web
  --release`, served locally, Playwright/Chromium at **360×800**. I read each
  screen from screenshots and the accessibility tree.
- **My choices.** By hand: the hero, Heat, doors, Bargains, Parleys, Shortcuts,
  level cards, the store and the die to fight with (in S2). Scripted with my
  own rules, not `tower_bot.dart`:
  - Dice: reroll a 0–2 face once; confirm; drink a potion below 35 %.
  - Loot: the card with the best printed numbers.
  - Gear swap: keep the new piece unless it shows a red minus.
  - Gamble: take it whenever offered.
  - With two dice: fight with the bigger one (my rule, used in S3; it was a
    poor rule, see below).
- **New player:** a fresh browser profile (empty save) and default settings.
- **Seasoned player:** I switched on the six off-by-default trials (Mage mana,
  second die sooner, one stat card a hand, shorter Wardens, Embers sooner,
  cheaper early stalls). I also edited the save to stand in for past climbs:
  +60 marks and Embers open (`heatWon: 0`). I then bought the Cleric and the
  Ranger in the Marks screen. Fresher doors and new Bargains are on by default
  since v2.10.151.
- **Not judged:** sound, vibration, real-phone smoothness. Times come from a
  script that waits between taps, so read them as rough.

## Climb logs

| # | Player | Hero | Heat | Reached | How it ended | Marks |
|---|---|---|---|---|---|---|
| N1 | new | Orc Warrior | Plain | floor 8 | Elite *Sentinel of the Choir*: Radiant Judgment −11 three times, from 37/37 | 11 |
| N2 | new | Elf Mage | Plain | floor 9 | *Grey Candle*: one "Void Gathering −16" from 16/22, in rain, foe die "?" | 12 |
| S1 | seasoned | Dwarf Cleric | Embers | floor 6 | Lost the floor-6 Shortcut's Elite (*Armoured Elite Pit Wretch*). The trials were **not** applied (bug 1). | 10 |
| S2 | seasoned | Voidkin Ranger | Embers | floor 7 | *Frenzied Inquisition Soldier*: −15, −15 | 12 |
| S3 | seasoned | Human Rogue | Embers | floor 5 | Warden *Smuggler Captain*, round 13, fighting with the Gambler Die d12 | 6 |

For comparison, the first playtest reached floors 10, 4, 9, 3, 2 and 7.

**N1, Orc Warrior (new player).**
- Gear cards now read "Iron Sword · ATK 2 +2 · ARM 0 −1 · vs your Cracked
  Buckler", so loot is a choice at last.
- On floor 8 I went into the Merchant with 9 coins and bought a potion bundle
  (5) and a salve (4). Each good opens its own small pop-in
  ([b10](img/b10-store-menu.png)). The first coins I ever spent in the Tower.
- Then an Elite Sentinel took me from 37/37 to 0 with three Radiant
  Judgments of −11. My script logged only the first round, and I could not
  tell from the screen why the other rounds passed without my input. Two
  potions were left.
- The end screen's hint was "Your gear lagged the floors"
  ([b19](img/b19-end-screen.png)).

**N2, Elf Mage (new player).** The Mage-mana trial is off by default, but
Arcane Bolt costs 1 mana and the die has Mana +1 / Channel +2 faces. The Mage
got going this time (floor 9, against floors 2 and 3 last time), with only 13
health at the start.
- Floor 4 offered the new **Cache** door ("+6 coins"); its icon is an empty
  square ([b08](img/b08-doors-cache-blank-icon.png)).
- Floor 8's Bargain was a new character, **The Ember Sister** (6 coins: heal
  30 %). She is drawn with the Tally-Clerk's old-man portrait, though the text
  says "she" ([b09](img/b09-ember-sister-wrong-portrait.png)).
- Floor 9 forced a **Parley**: 80 % to skip straight to floor 10, at the cost
  of the floor's spoils and the healing a win brings
  ([b12](img/b12-parley-floor9-dilemma.png)). At 6/22 health that was a real
  dilemma: the best choice moment of the test. I fought, and a Grey Candle
  killed me in one blow (Void Gathering −16) while rain hid its die behind a
  "?" ([b20](img/b20-rain-death-question-die.png)).

**S1, Dwarf Cleric, Embers (seasoned, trials NOT applied).**
- The Heat is now a step of its own ([b17](img/b17-heat-step.png)), and the
  arrival pop-in lists "Embers: every foe hits a little harder"
  ([b05](img/b05-arrival-embers.png)).
- I signed the Tally-Clerk on floor 4 (floors 1–5 keep him, as designed).
- The floor-5 Warden (Plague Hound, 77 HP) took **11 rounds**.
- No die appeared in the floor-3 hand, which made me check the saved climb: it
  carried none of the six trials. I had reloaded the app after switching them
  on and had not opened Settings since (bug 1).
- I took the floor-6 Shortcut at good health and lost the Elite, which ends
  the climb.

**S2, Voidkin Ranger, Embers (trials applied).** This time I opened Settings
first; the saved climb carried all six trials.
- The floor-3 hand offered a **Hound Die**. Its card says only "DIE · d6"
  ([b14](img/b14-die-card-no-faces.png)); the faces are in the Dice tab
  ([b16](img/b16-dice-tab-faces.png)).
- From then on, Fight reads **"Fight with Starter Die / Fight with Hound
  Die"** ([b15](img/b15-fight-with-die.png)): one die a fight, a real choice.
  I kept the Starter Die for its three skill faces.
- A floor-2 Setback sent me back to floor 2. After winning it again I got
  "Floor 2 cleared · Choose one reward" with nothing to choose, only "Continue
  the climb" ([b13](img/b13-empty-reward-screen.png)).
- On floor 4, the cheaper stall sold a salve for 2 and potions for 3. "The
  stall wants more coin than you have" is clear
  ([b11](img/b11-store-not-enough.png)).
- The floor-5 Warden (Plague Hound, 51 HP with the trial) took **7 rounds**.
- I refused the floor-6 Shortcut and died on floor 7 to two blows of −15 from
  a "Frenzied" soldier (39 max health).

**S3, Human Rogue, Embers (trials applied).**
- I took the floor-1 Shortcut and won in 2 rounds.
- The floor-3 hand offered a **Gambler Die d12**. My rule fought the floor-5
  Warden with it. Its faces rolled Heal +3, +1, +2, Guard 3 and Attack +3, and
  healing fatigue cut each heal (90 %, 85 %, 80 %, 75 %). The fight lasted 13
  rounds and I lost.
- With the faces hidden on the card and on the "Fight with" button, a bigger
  die looks like a better die. It was not.
- The death card called the Warden "Boss".

## What I was asked to look at

### The hero doll turning: very good
- A figure on a stage, round arrows, a swipe, dots for the position, and "Hold
  the figure and drag to turn". The figure turns through eight directions,
  with a ring of dots showing which way it faces
  ([b01](img/b01-doll-people.png), [b02](img/b02-doll-turning.png)).
- On the Calling step the chosen people wears each calling, locked ones too
  ([b21](img/b21-calling-locked-tag-overlap.png)). The Elf Mage holds its
  flame-tipped staff (v2.10.152).
- Small flaws:
  - the "Cleric ✦" tag sits on top of the "drag to turn" hint
    ([b21](img/b21-calling-locked-tag-overlap.png));
  - while browsing the callings, a panel still says **"You will play as Elf
    Warrior"** (the remembered last pick) under the Mage card. For a moment I
    thought Mage was not selectable
    ([b03](img/b03-calling-old-pick-panel.png)).
- The two steps (People, then Calling) take about 4–8 taps of arrows each.
  That's fine on a first climb; "Climb again, same hero" skips them.

### The floor-arrival pop-in: good
- On arrival, a panel over the dimmed floor lists what the floor does, one
  line each: "Ambushed! Foes strike first", "Rain: the rain dampens the flames
  (Fire −30 %) … and the enemy is a little harder to read", "Embers"
  ([b04](img/b04-arrival-popin.png), [b05](img/b05-arrival-embers.png)). It
  cleared by itself between my 1.5 s and 3 s screenshots.
- That's a little quick for the rain line (three lines of text). It also
  covered the floor-1 Rival card while it showed.
- The rain line ("harder to read") is the only place that explains why the
  foe die is "?". That's good, but it applies to only one weather (next item).

### The foe dice: lovely motion, no information yet
- Each round the foe's die drops into the tray in the foes' colour, then flies
  up under its health bar. The motion is good and does not slow the round.
- But in **every fight I watched, on every floor, with and without rain, the
  die showed "?"** ([b06](img/b06-foe-die-question.png)). Tapping it opens
  "Elite Slum Thug · ?": damage ?, element ?, target ?, move ?, faces ? ? ?
  ([b07](img/b07-foe-die-popin-all-unknown.png)).
- The changelog says the die shows what "the party's read of the foe" allows.
  None of my five heroes (Orc, Elf, Dwarf, Voidkin, Human, across five
  callings) read anything, and the pop-in does not say what would.
- Today the feature adds a "?" every round. The wind-up warning that did help
  is on the floor screen's foe card ("Can wind up: −6").

### The new Bargains and the Shrine and Cache doors
- **Floors 1–5:** the Tally-Clerk, as designed (S1 floor 4: Sign / Refuse).
- **Floor 6 and up:** I met **The Ember Sister** once (N2 floor 8): 6 coins
  to heal 30 %, a fair small deal. Her portrait is the Tally-Clerk's
  ([b09](img/b09-ember-sister-wrong-portrait.png)). Her price is written twice:
  in the body ("Price: 6 coins. In return: heals 30 % of your health.") and in
  the Gain/Cost lines under it.
- **Cache** (N2 floor 4, S3 floor 4): "A loose stone, and something behind it.
  +6 coins." It is a free six coins, so not a choice against the others when
  you are healthy. Its door icon is blank
  ([b08](img/b08-doors-cache-blank-icon.png)). The floor behind it held an
  Elite (N2): maybe that is the catch, but the door does not say so.
- **Shrine:** I never met one in five climbs (seven three-door landings).
- **Rest at full health:** I was not offered it this time.

### The one-choice screens
- **Good:**
  - the Heat step alone ([b17](img/b17-heat-step.png));
  - the store as a list, one pop-in per good with Buy or Back
    ([b10](img/b10-store-menu.png), [b11](img/b11-store-not-enough.png));
  - "Fight with <die>" as the landing's only choice
    ([b15](img/b15-fight-with-die.png));
  - the event cards with odds, Pass and Fail
    ([b12](img/b12-parley-floor9-dilemma.png)).
- **A screen with no choice:** "Choose one reward" after re-climbing a cleared
  floor ([b13](img/b13-empty-reward-screen.png)).
- **Still three screens for one reward:** the pouch, then the hand inside it,
  then the equip or replace dialog.
- **Not seen:** the Purse perk's pedlar pop-in. Perks can only be bought once
  every unlock is owned (`canBuyPerk` needs `treeFull`). The Perks tab says
  nothing about it, and a tap on a perk does nothing
  ([b18](img/b18-perks-silently-locked.png)).

## Scores, with the evidence

### 1. Meaningful choices: 4 (was 3)
- Loot is now a real comparison ("ARM 2 +1 · Fire Resist 0 −1 · vs your Boiled
  Leather Jerkin").
- The best dilemmas I met: the floor-9 Parley at low health
  ([b12](img/b12-parley-floor9-dilemma.png)); fighting with which die; the
  Shortcut; Sign or Refuse; Pay or Walk on.
- The level hands I read had at most one "+1 stat" card. N1's level 3 had
  three real cards, even without the trial.
- Still weak: the Cache is a free pick; the pouch choice is still "Gear unless
  low".

### 2. Build variety: 3 (was 2)
- With the trial, both S2 and S3 were offered a second die by floor 3, and the
  Fight button became a die choice.
- But the second die replaces the first for a fight rather than joining it,
  and its faces are hidden on the card and on the button
  ([b14](img/b14-die-card-no-faces.png)).
- A new player (trials off) saw no die card in N1 or N2.
- The callings still play differently (Cleric Prayer and Stoneskin, Ranger
  Trail, Rogue Flurry and Backstab, Mage Arcane Bolt and Channel).

### 3. Risk and reward: 4 (was 3)
- Coins finally matter: N1 bought two goods on floor 8; S2 bought potions at
  half price on floor 4. Still, N2 ended with 17 coins unspent (no Merchant
  after floor 4).
- The Shortcut is still the best push-your-luck moment: won in S3, lost in
  S1.
- Every face-down Gamble I took came up "Gilded" (2 of 2 this time, 1 of 1
  last time), so it feels safer than its red card suggests. The riskier-gamble
  trial was off.

### 4. Pacing: 3 (was 2)
- Wardens with the trial: 7 rounds (S2) against 11 without (S1), on the same
  Plague Hound.
- Still long: S1's floor-2 bandit took 10 rounds (Embers, cleric); S3's
  Warden took 13–15 rounds with the Gambler Die.
- The arrival pop-in adds about 2–3 s per floor, and earns them.
- Three screens per reward remain (pouch, hand, dialog).

### 5. Clarity: 3 (was 2)
- **Better:** numbers on gear; "Can wind up: −6" on the floor's foe card; the
  arrival pop-in; the store pop-ins; the "vs your …" line on loot.
- **Worse or new:**
  - the foe die is always "?" and its pop-in is all "?" with no hint
    ([b07](img/b07-foe-die-popin-all-unknown.png));
  - a die card shows no faces ([b14](img/b14-die-card-no-faces.png));
  - the Perks tab refuses taps without a word
    ([b18](img/b18-perks-silently-locked.png));
  - the trial switches show "on" while a climb ignores them (bug 1).

### 6. Tension and death: 3 (was 3)
- Fights feel dangerous.
- Four of my five deaths were one or two big blows:
  - −11 ×3 from full health (N1);
  - −16 in one round (N2);
  - −15, −15 (S2);
  - Shadow Step −8, −13 (S3).
- The death screen still names them and gives a hint ("Keep a couple of
  potions in the bag", "Carry a die other than your calling's", "Your gear
  lagged the floors") ([b19](img/b19-end-screen.png)).

### 7. Progression and replay pull: 3 (was 3)
- Marks per climb: 11, 12, 10, 12, 6.
- For a new player nothing changed on the ladder: Embers sooner is a trial,
  off by default.
- The Perks tab's hidden rule (every unlock first) makes the 40–70-mark
  perks feel broken rather than far.

### 8. Feel: 4 (was 3)
- **Good:** the doll turning ([b02](img/b02-doll-turning.png)); the foe-dice
  throw; the d20 Parley card (9 + 6 = 15, PASSED); the "Gilded" reveal; the
  store's framed pop-ins.
- **Not good:** falling petals still drift over cards and buttons on most
  screens.

## Bugs met while playing

1. **Trial switches are ignored after an app restart until Settings is
   opened.** Each switch is a `PersistedFlagNotifier` that loads its saved
   value asynchronously, and the climb reads it with `ref.read(...)` as it
   starts (`lib/screens/tower/tower_providers.dart:499`). If Settings has not
   been opened since the app started, the provider is created right there with
   its default (off) and the climb keeps that.
   - Seen: S1 started after a reload, and the saved climb had no
     `mageMana`, `earlyDie`, `oneStatCard`, `shortWardens`, `earlyEmbers` or
     `cheapMerchant`.
   - S2 started after opening Settings, and had all six.
   - On a phone this means a player who turned a trial on yesterday plays
     without it today.
   - Owner: Core (`lib/providers/combat_settings_provider.dart`, the climb's
     start).
2. **The Ember Sister uses the Tally-Clerk's portrait**
   ([b09](img/b09-ember-sister-wrong-portrait.png)). Owner: Art for the
   figure (through the Manager); Narrative to check the other new Bargain
   characters.
3. **The Cache door's icon is blank** ([b08](img/b08-doors-cache-blank-icon.png)).
   Owner: UX (or Art if a picture is missing).
4. **"Choose one reward" with no reward** after a Setback sends you back to a
   floor you had cleared ([b13](img/b13-empty-reward-screen.png)). Owner:
   Core (skip the step) or UX (say why).
5. **The death card says "Boss" for the floor-5 Warden** (S3: "Smuggler
   Captain · Floor 5 · round 13 · Boss"). Owner: UX/Core (the end tally's
   label).

## Top 10 fixes (fun gained against effort)

| Rank | Fix | Evidence | Owner | Picture first? |
|---|---|---|---|---|
| 1 | **Make the trial switches apply after a restart** (await the saved flags before a climb starts, or read them from prefs directly) | Bug 1: S1 against S2 | Core | No |
| 2 | **Turn the new-player trials on by default** (Mage mana, one stat card, shorter Wardens, second die sooner, Embers sooner, cheaper stalls), as was done for doors and Bargains | N1 and N2 saw no die and no Embers; Wardens took 11 rounds without the trial against 7 with it | Core (the user decides) | No |
| 3 | **Give the foe die something to show.** Either a base read on the lower floors (at least the move's category), or a line in its pop-in saying what reveals it | Always "?" in 5 climbs ([b06](img/b06-foe-die-question.png), [b07](img/b07-foe-die-popin-all-unknown.png)) | Core (the read rule), Narrative (the hint line), UX (the pop-in) | No |
| 4 | **Show a die's faces** on its offer card and on each "Fight with <die>" button (six small face chips) | [b14](img/b14-die-card-no-faces.png), [b15](img/b15-fight-with-die.png); S3 lost a Warden on a d12 of heals and guards | UX | Yes |
| 5 | **Cap one blow on floors 1–10** (for example, at 40 % of max health) or always telegraph blows of 10+ even when the die is "?" | −11 ×3, −16, −15 ×2, −13: four of five deaths | Core | No |
| 6 | **Say why a perk can't be bought** ("Buy every unlock first: 6 left") and dim it | [b18](img/b18-perks-silently-locked.png) | UX (look), Narrative (words) | Yes |
| 7 | **Give the Ember Sister her own portrait**, and check the other new Bargain characters' figures | [b09](img/b09-ember-sister-wrong-portrait.png) | Art (through the Manager), Narrative | Yes (Art's) |
| 8 | **Skip the empty reward screen** after a re-climbed floor, or show "No spoils on a floor climbed twice" | [b13](img/b13-empty-reward-screen.png) | Core | No |
| 9 | **Tidy the doll's Calling step**: hide "You will play as …" while browsing, or show the figure on screen; move the calling tag off the drag hint | [b03](img/b03-calling-old-pick-panel.png), [b21](img/b21-calling-locked-tag-overlap.png) | UX | Yes |
| 10 | **Give the Cache a catch or an icon**: draw its door icon, and if its floor is an Elite, say so on the door | [b08](img/b08-doors-cache-blank-icon.png) | UX (icon), Core (the door's line), Narrative (words) | Yes (icon) |

Smaller notes:
- hold the arrival pop-in a beat longer when it has three or more lines (UX);
- the Ember Sister's price appears twice (Narrative);
- the "Boss" label on a Warden's death card (UX/Core);
- the petals over text (UX).

## What works well and must not be lost

- **Numbers on loot**, with "vs your <piece>" and green or red changes.
- **The hero doll** and its turning; each people wearing each calling, locked
  ones included.
- **The floor-arrival pop-in**: a floor's rules in one place, dangers in red.
- **The store as a menu** with one pop-in per good and a clear "not enough
  coin".
- **"Fight with <die>"** as a one-tap choice (it needs the faces, see fix 4).
- **The event cards** (Parley, Shortcut, Bargain, Setback): odds, the d20
  rule, Pass and Fail in a line each. The floor-9 Parley was the best moment
  of this test.
- **The death screen**: last blows, potions left, and a hint that fits.
- **Tally-Clerk on floors 1–5**: the early climb keeps a simple,
  understandable trade.
