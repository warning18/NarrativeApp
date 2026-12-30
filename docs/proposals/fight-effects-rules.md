# Fight effects: the rules (Core, for the glossary)

Everything a fighter can carry in a Tower or Descent fight, read from the
code on rules 38 (2.10.561, the oaths; claude/core-561): what it does with
its numbers, how long it lasts, how it stacks and how it ends. This is the
rules sheet for UX-3's effects glossary and for Narrative's words
(docs/proposals/effects-glossary.md); names are as the game shows them where
it shows them. Where a rule is the Tower's or the Descent's own, it says so.
Numbers change with balance: this sheet is right as of 2.10.561.

## 1. Statuses (hero and foes)

Shared rules:
- **Stacking by default:** a new status of the same kind replaces the old one, newest wins, even when weaker. The exceptions are listed under each status.
- **Duration:** each turn the carrier takes counts down 1. A hero's statuses tick after its own turn, or at round start when it is stunned. A foe's turn runs in this order: poison, then Chill/Charge decay, then burn, then the stun check (a stunned foe skips its turn); otherwise it acts and then ticks.
- **Wisdom:** shortens a status a foe puts on a hero by 1 turn per 5 Wisdom, never below 1 turn.
- **Ending early:**
  - an Antidote clears all of the hero's statuses;
  - the Cleanse spell clears all;
  - a skill with cleanse clears all, or one named kind;
  - the duo heal clears the whole party;
  - some boss phases cleanse the boss;
  - a mending sign, and the Ashen Hand (1, or 2 with Ember Sisters), remove the first statuses in order.

| Effect (id) | Carried by | What it does | Lasts | Stacks | Ends |
|---|---|---|---|---|---|
| **Poison** (`poison`) | both | Its magnitude in damage at the start of the carrier's turn. Sources: skills (1 for 2–3 turns), a Venomous foe (1 × 2), the duo poison critical (max(3, hit÷5) × 3), the Fen Guide (a quarter of half the strike × 3), the Mire's oath. | its turns | **One poison at a time: a new poison replaces the old one** (newest wins, even when weaker). Only two things add to the poison already there: the Mire's oath (+1/+2/+3 a hit, up to 4) and the Fever Blade's Rot (story only: a share of a critical, lasting the fight). | turns, a cleanse |
| **Burn** (`burn`) | both | Damage at the start of the carrier's turn: 5% of the striker's base for a plain Fire face or spell; a Fire skill 2–10% by its strength (36% or 60% for the burn skills); +25% per skill tier; at least 1. In the Tower and the Descent only rain changes it (Fire ×0.7). | 2 turns (3 for one skill) | Keeps the longer duration and the higher damage: a small burn never cools a big one. | turns; a landed Water or Ice hit; the carrier using a Water or Ice skill |
| **Stun** (`stun`) | both | The carrier loses its turn. A stunned foe also loses its wind-up and its stagger. | 1 turn (2 for Trapwright rank 2) | Replaces. | its turn passes |
| **Weaken** (`weaken`) | both | Cuts every hit the carrier deals by its %. All weakens and the Chill cut add up, 0–100%. Sources: skills 10–30% × 2 (one 20% × 3), sign 25% × 2, duo 25% × 2, Sandblast 30% × 2, Pitch Hand 15% × 1, Low Blow 10% × 1. | its turns | Replaces (a weaker new one overwrites). Low Blow, Hobble and the Pitch Hand keep the stronger % and the longer duration. | turns, a cleanse |
| **Frozen** (`frozen`) | both | The carrier loses its next turn. A plain (no element) hit on it shatters the ice: a sure critical, +50% of that hit (at least 1). Fire melts it. The Drawer's Brittle: a frozen foe takes +50% from the Drawer. | 1 turn | — | its turn, a shatter, Fire |

**Tower and Descent only (stun rule):** a hero who sat out the last round and is still stunned or frozen shrugs it off ("shrugged"). A long stun costs the hero only one round. This applies to the hero only, not companions or foes.

## 2. Element stacks and reactions

| Effect | Carried by | Builds | Effect | Triggers | Decays / ends |
|---|---|---|---|---|---|
| **Chill** (`chill`) | both | +1 per landed Ice hit (+2 for the Ice skills) | −10% to the carrier's hits per stack (with Weaken) | at 3 stacks (2 under snow) the carrier is **Frozen** and the stacks clear; a boss or a foe with phases resists and stays at the cap. | −1 stack at the start of the carrier's turn; a Fire hit melts it. The Drawer's Rime: a foe's Chill does not decay (except a boss or a foe with phases). |
| **Charge** (`shock`) | both | +1 per landed Electricity hit (+2 for the skills) | — | at 3 stacks (2 under rain) the stacks clear and the carrier is **stunned** 1 turn ("shocked"); a boss or a foe with phases resists and takes 20% of the striker's base instead (at least 1). | −1 stack at the start of the carrier's turn |

**Reactions** (foes only): an elemental hit marks the foe with its element. A partner element landing in the same round or the next springs a reaction and uses the mark up. The bonus is a share of the springing hit, at least 1.
- **Conduct** (Water + Electricity): +50%, and 25% chains to every other foe.
- **Shatter** (Fire + Ice): +60%, and the foe's guard breaks.
- **Firestorm** (Fire + Wind): +25%, and 50% splashes to every other foe.
- **Freeze** (Water + Ice): Stun 1 turn (a boss or a foe with phases resists).
- **Sandblast** (Earth + Wind): Weaken 30% for 2 turns.
- **Eclipse** (Light + Void): +100%.

## 3. The callings' gauges (hero)

"Tower" = a Tower climb or a Descent. The reworked cores (Carver, Inker, Tracker, Kindler) play on rules 22 and later, and on a Descent begun with its gate (asleep on the gated depths). Every gauge lasts the whole fight and is gone when it ends.

| Gauge | Calling | Fills | Max | When full | Notes |
|---|---|---|---|---|---|
| **Fury** (story) | warrior | +1 per damaging face confirmed; +1 per foe blow that gets through (or that the armour meter stops whole) | 5 | The next damaging face is a **heavy blow** ×2.5 (Lantern Vanguard ×2.85, piercing); Fury → 0 | — |
| **Fury** (the Carver, Tower) | warrior | +1 as an Attack face (or a damaging Skill face) lands, on the roll and on each reroll; the notch stays if the face is rerolled away. A foe blow that gets through: +1, once per foes' turn; one stopped whole: none. | 5 (a notch past 5 is "overflow", counted per round) | Heavy blow ×2.5 | Blood Price: at 4, once a round, pay 8% of max health for the last notch. True Edge: a heavy blow in a round with no overflow pierces. Set Your Feet: once a round, a Defend face rolled away still adds its block to the meter. |
| **Bastion's arts** (the Carver's kit, Tower) | warrior | Each once a round, paid in Fury | — | Brace (2): +3 to the meter. Shoulder In (2): the strike +meter÷4, at most +6. Ram (4): the whole meter as damage, then the meter halves. | Tower Face: the first Defend face +1 (at least 2). Overbuilt: block past the cap carves 1 Fury per 3, once a round. Bedrock: the meter's cap is 75% of max health. Unbroken: once a fight, a blow that would empty the meter leaves 1 and is halved. |
| **Flurry** | rogue | — | — | Every damaging face strikes twice, each hit at 0.55 of the face; each rolls its own critical | everywhere |
| **Edge** (the Inker, Tower) | rogue | +1 as a striking face lands; Quick Hands: once a round, a non-striking face rolled away carves 1 | 5 | The next damaging strike is an **Edge strike**: both Flurry hits sure criticals (×1.5); Edge → 0 | Low Blow: Weaken 10% for 1 turn. Twist the Knife: +2 on a foe below half health. |
| **Trail** | ranger | — | — | The die is a deck: 5 faces drawn one by one, one sits out, none twice; the next face shows | everywhere |
| **Aim** (the Tracker, Tower) | ranger | +1 as a striking face lands; Steady Breath: once a round, a non-striking face carves 1 | 5 | The next damaging strike is a **Called Shot**: ×1.5 and pierces; Aim → 0. A strike landing at 5 *scatters* Aim to 0 (Patience: once a fight, to 2). | Hobble: the Called Shot Weakens the target. |
| **Ash Well** (mana pool) | mage | Mana faces ×2; in the Tower the pool opens at the run's mage mana | — | Spells cost 1 less (never under 1); each mana left after a win heals 2% of max health | — |
| **The Drawer** | mage | A Mana face pours as it lands (roll or reroll; kept if rerolled away); past the top is overflow, lost | the pool | — | Mana ×1, no discount. Brimming Hand (once a round): a pour 1–2 short fills the pool. Open Vein: a spell 1 mana short paid with 6 health. Two Hands: a spell of another element than the last costs 1 less. |
| **Rime** (the Drawer) | mage | A pour that lands exactly on a known Ice spell's cost chills, once a round, the foe that hits hardest | — | In a Rime fight a foe's Chill does not decay; 3 Chill freeze. **Brittle**: a frozen foe takes +50% from the Drawer. | A pour past the top melts all Chill. |
| **Watchfire** | cleric | Healing past full feeds the fire, up to 50% of max health (Beacon: 100%) | ½ max health | A heal from the die also burns the foe ×2; the fire soaks foe blows (after the meter); at round's end what is left burns the foe ×2, then → 0 | everywhere |
| **The Kindler** (Tower) | cleric | +1 as a Mana, Heal or healing/mana Skill face lands; +1 per spell cast; Ember Ward: once a round, a Defend face rolled away kindles 1 | as above | The heal-burn is ×1 | Sanctuary: the round's burn heals 1. Bank the Coals: ¼ of the fire stays after the burn. |

## 4. Momentum, guard and the meter (party)

| Effect | What it does | Lasts | Ends |
|---|---|---|---|
| **Momentum** | +1 per party hit landed (spells too), up to 3 (Battle Rhythm lowers the threshold, never under 1). Full: the chosen striker's next strike (else the first Attack face, else the first Skill face) is a sure critical ×1.5. A skill that charges Momentum fills it outright. | the fight | spent by the critical (→ 0); −1 per blow that hurts a party member |
| **Block** (Defend face) | Subtracted from the next blow; ×2 when the hero is the target the foe announced. The biggest Defend face draws blows aimed at others (taunt) while it holds. | one blow | after that blow |
| **Parry** | A Defend face set on a foe's blow counts ×1.5 against that blow only; if it stops the blow whole, the foe takes back half the parry (at least 1). Wasted on a foe that doesn't attack. | that blow | — |
| **Armour meter** (Tower) | Opens at armour ×2 (at most 50% of max health); the round's block adds ×1, heals 75%, Mana faces ×1.5. Each blow drains the meter first; 78% of armour still cuts each blow. Briar Guard regains 2 a turn; Standfast: a blow drains at most half; Long Vigil: +1 a round above half health. | the fight, round to round | the fight's end |
| **Block chance** (Perception) | Warrior: 3% per Perception, at most 30%; gear adds, at most 50% in all. A blocked blow loses half. | each blow | — |
| **Warding Knot** (charm) | Cancels the first blow that would still hurt the hero. | 1 charge a fight | spent |
| **Iron Skin** (charm) | +1 armour. | the fight | — |

A blow on the hero resolves in this order: dodge → parry → block → resists and the flat cut → the meter → block chance → the Tower's blow cap → the Watchfire → the Warding Knot → a second wind.

## 5. The oaths (Tower and Descent, rules 38)

Each oath begins at step I and grows one step after the guardian of floors 15 and 25 (Descent: depths 12 and 18). Everything below lasts the whole fight unless said.

| Oath | Gain (I / II / III) | Cost | Notes |
|---|---|---|---|
| **Dominion** | Attack faces +1/+2/+3, Skill strikes +1/+1/+2 (log: "Your oath adds {n} to the blow.") | 1 roll fewer each round (never under 1) | — |
| **Vigil** | Heals 1/2/3 as each round opens (from round 2) | The hero's hits deal 2/3/4 less (never under 1) | — |
| **Compact** (Riposte) | 25/40/55% of what each blow on the hero was stopped by (parry, block, armour, the meter; not a dodge) is stored and added to the hero's next hit that lands (log: "Riposte stored: +{n}…", "Riposte! +{n} damage.") | Hits deal 2 less (never under 1) | The store empties when it rides a hit, and as each fight opens; a hit that lands nothing keeps it. The plate's number already counts it. |
| **Mire** | Each hit that lands adds 1/2/3 poison to the foe's, up to 4, for 3 turns | Each fight opens with 3 poison on the hero, for 3 turns (log: "The Mire marks you…") | — |
| **Crows** | Momentum builds twice as fast and survives the first 1/2/3 hits the hero takes each fight | After those, a hit on the hero empties Momentum (instead of −1) | — |

Penitents is set aside: not offered.

## 6. The sky (Tower and Descent)

Since rules 29 a sky brings one good and one bad thing, and nothing else. The old element factors and the storm extras don't play in the Tower or the Descent. A sky holds its stretch (Tower: 5 floors; Descent: 6 depths), and half the stretches are clear. The first stretch is always clear (Tower rules 37; a Descent begun since). Effects apply every round. Each factor is rounded, and the result is at least 1.

| Sky | Good | Bad | Where |
|---|---|---|---|
| **Rain** | the hero's healing ×1.15 | Fire ×0.7 (Burn included); Charge stuns at 2 stacks instead of 3 | Tower floors 1–10; Descent |
| **Fog** | the foes' blows ×0.95 | the foes' intents hidden, Perception −5 (seen through when the party's best Perception minus the foe's guile is 5 or more) | Tower 1–20; Descent |
| **Dust** | the hero's strikes ×1.10 | the foes' blows ×1.05 | Tower 11–20 |
| **Ash** | the hero's strikes ×1.10 | the hero's healing ×0.8 | Tower 11–30 |
| **Snow** | the foes' blows ×0.95 | the hero's strikes ×0.9; Chill freezes at 2 stacks instead of 3 | Tower 21–30 |
| Clear | — | — | half the stretches |

"Strikes" are the hero's Attack and Skill faces, not spells.

**Storms (an anomaly, certain on their floors)**
- **Where:**
  - Tower: floor 10 brings a thunderstorm and floors 15 and 20 a sandstorm, when their stretch is rain or dust.
  - Descent: a thunderstorm on depths 6, 12, 18 or 24 when that stretch is rain.
  - Other floors roll no anomaly. Ambush floors and the calm first fight never get one.
- **Timing:** the omen shows in round 1, and the storm plays rounds 2 to 4.
- **Its damage:** the storm's ticks never take anyone below 1 health. A party Perception of 5 or more reads which side the omen falls on.

| Storm | What it does |
|---|---|
| **Thunderstorm** | Electricity ×1.4 and Fire ×0.8 for both sides. It falls on one side; each storm round, one fighter there loses 12% of max health. |
| **Sandstorm** | Both sides: Wind ×1.25, Fire ×1.1, Water ×0.85, Perception −4; every fighter loses 3% of max health each storm round. |

## 7. The ground (conditions, told before the fight)

- **How it's drawn:** a fight has a condition 25% of the time, drawn from the seed. The condition lasts the whole fight.
- **None on:**
  - Tower floors 1–3 for Ambush;
  - the calm first fight;
  - a Descent stop.
- **Descent:** conditions are rolled per node, with the same odds.

| Condition | What it does | Spoils |
|---|---|---|
| **Ambush** | The foes strike before your first roll; their intents are unreadable in the opening round (a keen eye doesn't help). The Open Eyes sign cancels it against Void foes. | +10 |
| **Dark** | Every telegraph reads one tier worse (full → category → target → none). Seen through when the party's best Perception minus the foe's guile is 8 or more. | +10 |
| **Cramped** (3 foes or more) | Only 2 foes act each round; the rest wait, in turn. | +5 |
| **High Ground** | Every Defend face blocks ×1.5. | — |
| **Shrine** | Every Heal face and potion heals ×1.5. | — |

## 8. The foes

**Ranks**
- **Elite:**
  - A lone foe with health and damage ×1.35. In a Descent, an Elite pack is a pack with ×1.35.
  - **Where it appears:**
    - Tower: 12% of eligible floors from floor 4. On rules 26+, a lone Elite on floors 11–14 or 21–24 is a retired warden of floor 15's or floor 25's pool.
    - Descent: Elite nodes, plus 12% of lone foes. Told on the map.
  - A random Elite rolls no affix.
- **Guardians:**
  - Wardens on floors 5, 15 and 25; bosses on 10, 20 and 30. On rules 26+ giants take floors 15 and 25.
  - Guardians roll no random affix.
  - Bosses are never executed.
- **Boss phases:**
  - Each is a one-time change when health falls to its mark. The damage factor stays for the rest of the fight, and some phases cleanse the foe and heal it.
  - The phases:
    - Legate: Sanction at 40%, ×1.15.
    - Morrow: Sword and Lantern at 60%, ×1.1 with a cleanse; The Third That Fell at 30%, ×1.15 and heals 10%.
    - Void Sovereign: The Crown Wakes at 65%, ×1.1 with a cleanse; Unmaking at 35%, ×1.05 and heals 8%.
    - Lantern Giant: The Cage Opens at 50%, ×1.1, heals 10%, cleanse.
    - Banner Shroud: White Out at 50%, the same.

**Moves** (shown on the foes' dice)

| Move | What it does | Lasts / ends |
|---|---|---|
| **Wind-up** (charge) | The next turn's blow lands ×2 (or the skill's own factor). | Broken within the round if the foe takes 25% of its max health, is stunned, or is hit by an element it is weak to; then the blow is lost and the foe loses its next turn (**staggered**). |
| **Guard** | Block equal to the foe's damage (× its guard factor, 1 by default); it soaks your hits and wears down. Pierce ignores it; a Compact edge breaks it; a Shatter reaction breaks it. | until the foe's next turn |
| **Rally** | The foe and its living packmates hit +20%, at most 2 stacks each. | the fight |
| **Heal** | The foe heals itself, by its health. | — |
| **Tamper** | Hex: your best die rerolls next round. Silence: Skill faces land blank next round. Curse: one face becomes a Pain face for the rest of the fight. Mirror: an attack that returns your best blow. | as said |

**Affixes**
- **Where:** a Tower floor gives its first foe:
  - none on floors 1–5;
  - 0–1 on floors 6–9;
  - 1 on floors 11–19;
  - 1–2 on floors 21–24, and 1 on floor 25;
  - 2 on floors 26–29;
  - none on bosses (except Heat's Smoke).
- **Random rolls:** other foes roll 20% when alone, 15% per pack member.
- **Doctrines:** some clans favour an affix.
- **Duration:** affixes last the fight.

| Affix | What it does |
|---|---|
| **Venomous** | Its plain attacks Poison 1 for 2 turns. |
| **Armored** | Your Attack faces deal 1 less to it (never under 1); Skill faces go through whole. |
| **Skittish** | Flees under 25% health after your action, leaving half its spoils. |
| **Frenzied** | Its blows ×1.4 below half health. |
| **Pack Leader** | Packs only: its health ×1.2; every other living packmate hits ×1.25 while it stands. |

**Squads and responses** (Tower floor 4 and up)
- **Squads:** half of the packs have roles (at most pack size − 1, never bosses):
  - **Healer:** heals the most-hurt packmate 12% of max health each foe turn; hits ×0.7.
  - **Guard:** while it stands, your hits on its packmates lose 25% (Pierce ignores it).
  - **Striker:** hits ×1.25, health ×0.8.
- **Responses** (some foes; counter and press don't stack):
  - **Counter:** after taking 20% of its health in a round, its next blow is ×1.5, at whoever hit it hardest.
  - **Press:** when everyone who acted played Defend, its next blow is ×1.3.
  - **Hunt the healer:** its next blow goes at whoever healed most.

**Weakness and resistance:** a hit of an element the foe is weak to ×3; a resisted one ×0.5. **Guile** is taken off your Perception when you read its intent.

**Foe kinds** (from round 6, never bosses)
- **Beast:** tires; its blows lose 5% a round, down to half.
- **Undead:** crumbles; it loses 3% of max health a round (never below 1).

**Every fight**
- **The Tide:** from round 8, your blows gain +20% per round and the foes' +10% (+18% in a boss fight, "enraged"). Some foes cap theirs.
- **Execute:** a non-boss struck below 10% health falls.
- **Fleeing:** below 25% a foe may flee, 50% each round. When the pack's leader falls, each other foe flees at 70%.
- **No foe parry:** foes have none; parry is the party's own.

## 9. What a player meets in a Tower or Descent fight today (2.10.561)

The hero fights alone in the Tower and the Descent: no companion, no duo
technique, no specialisation from the story's skill trees. So the panel
shows these, and only these.

**In:**
- **Statuses:** Poison, Burn, Stun, Weaken, Frozen; the Tower's stun rule.
- **Element stacks:** Chill and Charge (shown as "shocked" when it stuns).
- **Reactions:** Conduct, Shatter, Firestorm, Freeze, Sandblast, Eclipse.
- **The callings' gauges:**
  - warrior: Fury as the Carver, with Bastion's arts as the kit comes by floor;
  - rogue: Flurry, with Edge;
  - ranger: the Trail, with Aim;
  - mage: the Drawer's pool, its starters, Rime and Brittle Page;
  - cleric: the Watchfire, as the Kindler.
- **The party:** Momentum, Block, Parry, the armour meter, block chance (Perception), the Warding Knot and Iron Skin (when worn).
- **The oaths:** Dominion, Vigil, Compact (Riposte), Mire, Crows.
- **The sky:** rain, fog, dust, ash, snow (pairs only); Thunderstorm, Sandstorm.
- **The ground:** Ambush, Dark, Cramped, High Ground, Shrine.
- **The foes:**
  - Elite, wardens, giants, bosses and their phases;
  - Wind-up / staggered, Guard, Rally, Heal;
  - the tampers Hex, Silence (a warden), Curse, Mirror (the Void Sovereign, a warden);
  - Venomous, Armored, Skittish, Frenzied, Pack Leader;
  - Healer, Guard, Striker;
  - Counter, Press, Hunt the healer (the Tower only; no Descent foe has a response);
  - Beast (tires), Undead (crumbles);
  - weakness and resistance, guile, the Tide, execute, fleeing.

**Out (story only, or not reachable):**
- **Story versions the Tower replaces:**
  - the story warrior's Fury (the Tower's warrior is the Carver);
  - the Ash Well's ×2 mana and discount (the Tower's mage is the Drawer).
- **No companion or specialisation in the Tower:**
  - the duo techniques: the duo poison critical, weaken all, stun blow, party heal;
  - every specialisation: the Fever Blade's Rot, the Fen Guide, the Ashen Hand, Lantern Vanguard, Beacon, Briar Guard, Standfast, Long Vigil, Trapwright, Pitch Hand, Ledger Knife, Relicbreaker, Ember Sisters.
- **No longer in the Tower or the Descent since rules 29:** the old weather element factors and the storm extras (a rain storm dousing Burn, the storm's crit, the snowstorm's freeze).
- **Places outside the Tower:** mist, heat, water, holy ground, town guards and reinforcements.
- **Set aside:** the Penitents' oath.
