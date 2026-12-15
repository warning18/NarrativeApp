# Professions v3: same game, many ways to play it

Core's third pass, for the user's direction of 15 December 2026: *"It should seem
a bit chaotic but clearly understandable when playing a bit. Take examples of
card games like Slay the Spire, or games like Slice & Dice or the Witcher card
game (Gwent) ... Create first 5 categories, start with the Drawer, and then
decline from it 5 others which are the same core way of playing but with an
orientation ... Don't take into account the actual setup."*

Proposal only. Today's skills, trees and numbers are set aside. §2 follows the user's answer on the Drawer: *"keep the 'you add mana each time a mana face lands' as the core basic. Then ... fall under or go over the limit, or combine elements or spells."* The crafts' names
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

> **Superseded in its details** by `drawer-skills.md` revision 1 (QA's review 1): Frost is the live Chill, sparks zap with the live Charge, burn is the live Burn, no Blood element, the chain spans the fight, every counter resets with the fight, and the peoples' table is reworked for a solo climb. Where the two disagree, `drawer-skills.md` holds.

### The shared core (the user's: "you add mana each time a mana face lands")

- **Mana lands, mana counts.** Every die that lands on a Mana face, on the roll or any reroll, pours its mana into the pool **at once**, not at confirm.
- **Cast mid-round.** Spells can be cast at any moment before confirming, so a reroll is also a way to fish for mana.
- **The pool's level matters.** Each orientation lives at a different place on the gauge (empty, exactly full, over the top), or plays with what goes in it (elements combined, spells chained).
- **Elements on faces and spells.** A Mana face may carry an element (Fire, Ice, Storm, Blood). Each spell has one.

On screen: **the pool** (`7 / 8`, with its sweet spot marked) and **one orientation meter**.

### The five orientations: five ways to play the pool

| | Lives at | Engine | Payoff | Risk | Feels like |
|---|---|---|---|---|---|
| **Tempest** (Storm) | **Over the top** | Each point of mana past full becomes a **spark** orb (up to 3). Every spark zaps a random foe each turn | A Storm spell cast with 3 sparks **evokes** them all at once, ×2 | A 4th spark discharges on the Drawer; the sparks' aim is random | "Let it overflow, and let the storm work for you." |
| **Blood** | **Empty** | At 0 mana, spells are paid with health (2 a mana); each health paid adds 1 **Spilt** | Under half health, every spell casts twice; at 10 Spilt, **Red Tide**: heal all the damage dealt this turn | **No mending**: Heal faces do nothing; the Drawer heals only by dealing damage | "The emptier you are, the harder you hit." |
| **Rime** (Ice) | **Exactly full** | Each time the pool lands **exactly** full, every foe gains 1 **Frost** | At Frost 3 a foe's next move is **frozen** (skipped); a frozen foe hit by a 6 **Shatters** (×3) | Going over the top **melts** it all: every Frost back to 0 | "Fill it to the brim, not a drop more." |
| **Confluence** (Fire and the elements) | **Mixing** | Two different elements cast in one round **fuse** into a third effect (below). Each Fire spell adds 1 **Heat** | At Heat 5, **Wildfire**: every burn on every foe goes off at once. Each new fusion found in a fight gives +1 to all fusions after it | Casting the same element twice in a round **fizzles** the second (its mana is lost) | "Mix your colours and see what they make." |
| **Echo** (the chain) | **Spending** | Spells cast in a round in **rising mana cost** build a chain: +1 multiplier each | The last spell of a chain hits × the chain | A cheaper spell **breaks** the chain to ×1, and the rest of the pool drains | "1, 2, 3, 5 mana... ×4!" |

### Confluence's fusions (one line each)

| Fusion | Effect |
|---|---|
| Fire + Ice → **Steam** | Blinds: the foe's next move misses |
| Fire + Storm → **Plasma** | Burn that jumps to the next foe |
| Ice + Storm → **Hail** | Hits every foe for half |
| Fire + Blood → **Cinder** | Each burn tick heals the Drawer 1 |
| Ice + Blood → **Stasis** | The Drawer skips nothing next round: one free reroll |
| Storm + Blood → **Pulse** | Doubles the next Mana face's value |

### Signature faces and skills (3–4 each)

| Orientation | Faces and skills |
|---|---|
| **Tempest** | **Static face** (Mana 2, Storm: +1 overflow capacity this round). **Lightning Rod** (spell: a spark never zaps you). **Downpour** (spell, 3 mana: all mana over full becomes sparks at once). **Thunderhead** (the evoke: every spark ×2). |
| **Blood** | **Vein face** (blank, but can be cashed for 3 health → 3 mana). **Bloodletting** (spell: 4 health, deal 8). **Leech Line** (spell: deal 6, heal half). **Red Tide** (at 10 Spilt). |
| **Rime** | **Hoarfrost face** (Mana 1, Ice: lands you exactly full if you're one short). **Glacier** (spell: block equal to the pool). **Still Air** (spell: freeze a foe's next move now). **Shatter** (a 6 on a frozen foe: ×3). |
| **Confluence** | **Prism face** (Mana 1, counts as any element for a fusion). **Kindle** (spell, Fire: burn equal to the pool). **Catalyst** (spell: the next fusion this round is doubled). **Wildfire** (Heat 5: every burn goes off). |
| **Echo** | **Step face** (Mana 1: the next spell counts one higher for the chain). **Ladder** (spell: chain +1 even if cheaper). **Refrain** (spell: cast the last spell again at no cost). **Crescendo** (the chain's end hits every foe). |

### How each people bends it

| | Tempest | Blood | Rime | Confluence | Echo |
|---|---|---|---|---|---|
| **Human** | Sparks can zap for an ally | Spilt can heal an ally instead | Exactly full also shields an ally | A fusion's effect reaches an ally too | An ally's spell extends your chain |
| **Elf** | Sparks pick the weakest foe, not a random one | Spilt +1 for each 3 health paid | The brim is two wide (full or one below) | Fusions need only one die of each element, not a spell | Step faces count two higher |
| **Dwarf** | The 4th spark becomes armour, not a shock | Pays armour before health | Frozen foes take +1 per Frost | Heat never falls between rounds | A broken chain keeps half the pool |
| **Orc** | A discharge also hits every foe | Spilt fills twice as fast | Shatter ×4 | Wildfire at Heat 4 | A broken chain hits the foe for the lost mana |
| **Voidkin** | No spark cap; each 4th spark is a rift spark (a random orientation's effect) | — (see §5) | — | — | — |

No people is at home as a Drawer (drawing is the Open Hand's craft), so no cell is
a "strongest" one. The voidkin's rule (§5) applies to the whole row: one rift
die a turn, its face from another orientation. The Tempest cell above is its one
extra, since the Tempest already lives over the limit.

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

No people is at home as a Drawer. Each people's bend of every Drawer
orientation is in §2's last table. The other callings get their table once
their orientations are chosen.

## 5. The voidkin: chaotic, but readable after a few fights

The voidkin have no craft. Their rule is one sentence, the same in every calling:
**"Each turn, one of your dice is a rift die: its face is drawn from another
orientation of your calling."** A voidkin Confluence Drawer might roll a Hoarfrost face, a
Spark or a Step this turn.
- **Chaotic:** you never know which.
- **Readable:** the rift face always says where it comes from. After a few fights the player knows the five orientations' faces and starts planning for them.
- **Trade-off:** the voidkin's own orientation is a little weaker (its engine one step slower). In exchange, it can mix two engines, which no other people can.

## 6. Questions for the user

1. Are the Drawer's five orientations right: Tempest (over the top), Blood (empty), Rime (exactly full), Confluence (mixing elements), Echo (chaining spells)?
2. Is the orientation picked once at character creation, or found and changed during a run? (Still open.)
3. Once the Drawer is set, should the other four callings get the same treatment, one at a time?
