# Professions v3: same game, many ways to play it

Core's third pass, for the user's direction of 15 December 2026: *"It should seem
a bit chaotic but clearly understandable when playing a bit. Take examples of
card games like Slay the Spire, or games like Slice & Dice or the Witcher card
game (Gwent) ... Create first 5 categories, start with the Drawer, and then
decline from it 5 others which are the same core way of playing but with an
orientation ... Don't take into account the actual setup."*

Proposal only. Today's skills, trees and numbers are set aside. The crafts' names
(Drawer, Carver, Inker, Stitcher, Painter) are kept.

---

## 1. What players love in these games

### The games, briefly

| Game | Core loop | What makes it satisfying | Why people replay |
|---|---|---|---|
| **Slay the Spire** | Draw 5 cards, spend 3 energy, read the enemy's intent, play | Each character has 2–4 engines that scale through a fight. *Ironclad*: Strength, Exhaust (burn cards for power), Block into damage (Body Slam). *Silent*: Poison stacks, Shivs (many tiny hits), Discard synergies. *Defect*: Orbs that act every turn, Focus to scale them. *Watcher*: Stances (Wrath doubles damage taken and dealt, Calm banks energy, Divinity at 10 Mantra) | Deckbuilding: every run you find a different engine, and the "it's working!" moment when it clicks |
| **Slice & Dice** | A party of dice heroes; roll, reroll twice, lock, then all faces resolve | Each face *is* an action, and **keywords** change it: *cleave*, *poison*, *engage* (×2 against a full-health foe), *pristine* (×2 if you took no damage), *growth* (the face +1 each use), *copycat*. Classes by colour: tanks, healers, damage, spellcasters with mana | Small, readable choices with big consequences; finding keyword combos across dice |
| **Gwent** | Three rounds; play one card a turn into melee, ranged and siege rows; win 2 of 3 rounds | Factions have **identities that are restrictions** (Monsters: consume; Skellige: graveyard and self-damage; Scoia'tael: movement; Nilfgaard: spies and locks). **Engines** (cards that grow every turn) against **removal**. When to pass | Mind games, tempo, and "I know what this deck wants to do" |
| **Dicey Dungeons** | Roll dice, place them into equipment slots with **conditions** ("even", "max 3", "a 6 only") | Each class bends the dice: *Warrior* plain and big, *Thief* steals equipment, *Robot* "pushes its luck" on a CPU counter with jackpot or bust, *Inventor* breaks gear for new gear, *Witch* casts from a spellbook with a dice-slot cast cost, *Jester* draws equipment like cards | Puzzle-like turns; each class's rule rewrites the same dice |
| **Monster Train** | Defend three floors; units fight on floors; spells and champions | **Positional play** (which floor), clan pairings (two clans' rules mixed), scaling champions | Combinations of two identities, big numbers late |
| **Balatro** | Play poker hands; chips × multiplier | **Multiplicative scaling**, jokers that change the rules, a "build" that turns tiny numbers astronomical | The rule-breaking discovery, and huge payoffs |
| **Inscryption** | Sacrifice creatures to play stronger ones; the scale tips | **Sacrifice as a resource**, sigils that combine on cards | Weird combos and rule-bending |

### The recurring patterns

1. **Engine, then payoff.** Build something over turns (Strength, poison, orbs, growth) that pays off big later. The "it's working" moment.
2. **Stack and detonate.** Pile a status on the foe, then cash it in at once (poison, mantra into Divinity, burn into explosion).
3. **Stances and modes.** Switch between two or three modes with clear trade-offs (Wrath/Calm). Easy to read, deep to master.
4. **Pay with yourself.** Health, cards or dice as fuel: self-damage, Exhaust, sacrifice. Risk you choose.
5. **Restriction as identity.** "Only even dice", "one card a turn", "can't heal". A limit that tells you how to play.
6. **Many small against one big.** Shivs and multi-hits, against a charged single blow; both scale off different things.
7. **Positional slots.** Where you put a die or card matters (rows, floors, equipment slots).
8. **Rule-breakers.** Rare pieces that change a rule (Balatro's jokers, Gwent leaders). Chaotic, but each says what it breaks.

Two lessons for the Tower:
- **Chaotic but readable** means each piece says one simple thing, and the chaos comes from combining them, never from hidden rules.
- **The same core, different orientations** is exactly how these games build replay: one Silent, three very different decks.

---

## 2. The Drawer, in full

### The shared core (every Drawer)

- **Dice are ink.** The Drawer rolls its dice and, before confirming, *draws* each die into one of the **lines** on its page, or leaves it in the **well**.
- **Lines are spells with slots**, as in Dicey Dungeons. A line asks for a die by condition ("any", "4 or more", "even", "a Fire face") and casts when it is filled.
- **The page.** Each fight opens with 3 lines drawn from the Drawer's spellbook, and one more line each turn after.
- **The well banks ink.** A die left in the well adds its value as ink. Ink pays for lines without a die and powers the orientation's engine.
- **Elements live on the faces.** A die face may carry an element (Fire, Ice, Storm, Blood, Ink), and lines that match it fire stronger.
- **The orientation.** Each Drawer has one, picked at the start. It adds one **engine** (a number that builds), one **payoff** (what the engine cashes into), and one **restriction or risk** (what makes it a choice).

On screen: **the page** (lines with their slots), **the well** (a number) and **one engine meter**.

### The five orientations

| | Engine | Payoff | Restriction or risk | Feels like |
|---|---|---|---|---|
| **Ember** (fire) | **Heat**: +1 for each Fire face drawn into a line, −1 each turn with none | At Heat 5, **Wildfire**: every burn on every foe goes off at once, and Heat resets | **Overheat**: Heat 7 or more burns the Drawer too | "Feed the fire, then light it all at once." |
| **Blood** | **Spilt**: lines can be paid with health instead of dice; each health paid adds 1 Spilt | Under half health, every line casts twice; at 10 Spilt, **Red Tide**: heal for all the damage you deal this turn | **No mending**: Heal faces do nothing; you heal only by dealing damage | "The lower you go, the harder you hit." |
| **Rime** (ice) | **Frost** on foes: each Ice face drawn adds 1 to the target | At Frost 3, the foe's next intent die is **frozen** (skipped); a frozen foe hit by a 6 **Shatters** (triple damage) | **Slow ink**: the well banks only half; little damage until it shatters | "Lock them down, then break them." |
| **Storm** | **Sparks**: a die of 5 or more drawn into a line also leaves a spark orb (up to 3) | Each turn every spark zaps a random foe; drawing a Storm face **evokes** them all at once (×2) | **Wild aim**: sparks pick their target at random | "Charge the air and let it work for you." |
| **Echo** (the sigil chain) | **Chain**: each line cast this turn with a die *higher* than the last adds +1 multiplier | The last line of a chain hits × the chain (Balatro's mult) | **Break**: a lower die breaks the chain to ×1, and you lose the well's ink | "Ascend the dice: 2, 4, 5, 6... ×4!" |

### Signature faces and skills per orientation

| Orientation | Faces and skills (3–4) |
|---|---|
| **Ember** | **Spark face** (Fire 1: draws as any line, +1 Heat). **Kindle** (line, any die: burn equal to the die). **Bellows** (line, even die: Heat +2). **Wildfire** (Heat 5: detonate every burn). |
| **Blood** | **Vein face** (blank, but pays 3 health for a 6-value draw). **Bloodletting** (line: pay 4 health, deal 8). **Leech Line** (line, 4+: deal the die, heal half). **Red Tide** (at 10 Spilt). |
| **Rime** | **Hoarfrost face** (Ice 2: +1 Frost to every foe). **Glacier** (line, any: block equal to the die ×2). **Still Air** (line, max 3: freeze the target's next intent). **Shatter** (a 6 on a frozen foe: ×3). |
| **Storm** | **Static face** (Storm 4: leaves a spark). **Conduit** (line: sparks zap twice this turn). **Ball Lightning** (line, a 6: a spark that never fades). **Thunderhead** (evoke: every spark ×2). |
| **Echo** | **Step face** (counts as one higher for the chain). **Ladder** (line, any: chain +1 even if lower). **Refrain** (line: cast the last line again). **Crescendo** (the chain's end: ×chain on every foe). |

Each orientation is chaotic in the moment (which dice come, where they go), but
each has **one meter and one payoff**. A player reads it after a fight or two:
"Heat to 5, then Wildfire".

---

## 3. The other four, in outline

Same method: one shared core about the dice, then five orientations.

**Carver** (warrior). *Core*: dice are **strokes** carved onto a few lasting
**marks** (slots that keep their value across turns), so the board grows through
a fight, like Gwent's rows.
- *Bastion*: marks carved into Defend turn block into damage (Body Slam).
- *Berserk*: every hit taken adds Strength to all marks; can't block.
- *Runesmith*: carve a rune onto one of your own die faces, permanent for the fight (Slice & Dice's growth).
- *Breaker*: one huge mark that grows each turn and breaks armour; nothing else is carved.
- *Warlord*: marks that boost the party's dice; weak alone.

**Inker** (rogue). *Core*: **tricks on the dice**: nudge a face, copy a face,
split a die in two smaller ones. Many small actions.
- *Shiv*: split dice into many 1s and 2s, each hitting (Silent's shivs).
- *Venom*: poison stacks that tick every turn, then *Catalyst* doubles them.
- *Shade*: unseen turns build a crit chance; being seen spends it.
- *Gambler*: free rerolls with a "bust" if you push past a count (Dicey's Robot).
- *Mimic*: copy a foe's intent die and play it as your own.

**Stitcher** (cleric). *Core*: **threads between dice**: link two dice and they
resolve as one, summed and with both faces' effects. Vows are threads that last.
- *Mender*: overhealing becomes a shield, and the shield becomes damage.
- *Vow*: take an oath for the turn ("no attack"), and win a big reward if it holds.
- *Puppet*: thread a foe's intent die to one of yours, so it hits where you choose.
- *Choir*: every thread also lifts an ally's die by 1.
- *Martyr*: take the party's hits, and each hit taken stitches a retaliation.

**Painter** (ranger). *Core*: **a canvas of three lanes** (near, mid, far). Dice
are painted into a lane and stay there, growing each turn until loosed, as Monster
Train's floors.
- *Sigil*: paint a mark on a foe: every hit on that lane does +X.
- *Beast*: paint a companion into a lane; it acts every turn.
- *Landscape*: each lane gets a terrain (river, thicket, cliff) with its own rule.
- *Hunter*: one long shot from the far lane, doubled each turn it waits.
- *Weather*: paint the sky over all lanes (rain, wind) and change every element.

---

## 4. Races

Each people bends **one orientation per calling**: a small change to that orientation's
engine or restriction. The **at-home** idea stays: a people in its own craft gets the
strongest bend:
- **Human Stitcher:** threads link three dice.
- **Elf Painter:** a fourth lane.
- **Dwarf Carver:** marks never fade.
- **Orc Inker:** Shiv's small hits poison.

No people is at home as a Drawer. Their bends:
- **Human:** a line can take a die from an ally.
- **Elf:** Echo's Step faces count as two higher.
- **Dwarf:** Rime's frozen foes take +1 per Frost.
- **Orc:** Blood's Spilt fills twice as fast.

A full table follows once the orientations are chosen.

## 5. The voidkin: chaotic, but readable after a few fights

The voidkin have no craft. Their rule is one sentence, the same in every calling:
**"Each turn, one of your dice is a rift die: its face is drawn from another
orientation of your calling."** A voidkin Ember Drawer might roll a Frost face, a
Spark or a Step this turn.
- **Chaotic:** you never know which.
- **Readable:** the rift face always says where it comes from. After a few fights the player knows the five orientations' faces and starts planning for them.
- **Trade-off:** the voidkin's own orientation is a little weaker (its engine one step slower). In exchange, it can mix two engines, which no other people can.

## 6. Questions for the user

1. Are the five Drawer orientations the right ones (Ember, Blood, Rime, Storm, Echo), or swap one, for a Void or Ink Drawer, say?
2. Is the Drawer's core right? A page of lines with dice slots, as in Dicey Dungeons, plus a well that banks ink.
3. Is the orientation picked once at character creation, or found and changed during play (a spellbook built over a run)?
