# Tower and Descent review, December 2026

Read on 2.10.441. A bug hunt in the code (each finding checked twice), six kinds of players, and a review of the floors.
Several findings describe the same cause: join them by file before fixing. Nothing here is approved until the user picks a lot.

Already out since: the FAST findings (button removed, 2.10.449), the raw key on Descent boss pages (2.10.448), the clan stat gift that ignored the choice (2.10.450, on new climbs).

## Bugs

### High

- **The Rival door does nothing when no grudge holds: it promises a skip that never comes** (tower, `lib/data/tower/tower_events.dart:1559`)  
  What happens: A player with no antagonised clan (this climb or the last) and no foe slain 10 times, so typically a new player, reaches a fork landing (floor 8, 13, 18, 23 or 28) that offers the Rival door. The door says 'Win to land on floor 15' (tower_door_figure_rival). They take it and win the fight in 1 round. No rival event shows, there is no result line and no floor is skipped: the door was an empty choice taken in place of a Rest, Market or Elite.  
  Fix proposed: Let a rival chosen through a door always hold: skip the towerRivalHolds test when the event comes from _doorDrawn (towerDoorEventOn(run) == rival). Or do not offer 'rival' in towerDoorOfferOf when no reason holds. Existing saves with the door already taken are repaired by the first option.
- **The Elite door's 'finer chest' does not exist on floors 18 and 23, and the Trial door's exists after only one of six forks** (tower, `lib/data/tower/tower_doors.dart:461`)  
  What happens: At the fork after floor 17 or 22 the player takes the Elite door ('A finer chest and 2 more coins', 'A harder fight, a richer chest'). They win the harder fight on floor 18 or 23 and no loot table opens at all. In the same way a Trial door ('Pass: a finer chest above') passed on floor 4, 8, 13, 23 or 28 leads to floor 5, 9, 14, 24 or 29, which has no chest.  
  Fix proposed: Carry the tier bonus to the next loot table: in towerDoorTiersOf, apply it when the door's floor (or the test's next floor) lies after the previous loot floor and at or before run.floor. Alternatively pay a loot table on the Elite door's floor. Re-check balance, or change the door texts if the bonus is meant to be gone.
- **Heat à la carte never starts: the picked rules are dropped and the climb begins at the highest open ladder Heat** (both, `lib/screens/tower/tower_start_screen.dart:191`)  
  What happens: A player who has won at Heat 2 or more taps Enter, opens the à la carte tab on the Heat step, ticks for example Embers + Smoke and taps Climb. The run starts at the highest open ladder Heat instead (with heatWon 3, at Heat 4), which is harder and not what was chosen. That run is saved, so the à la carte records can never fill. "Climb again, same" on the end screen passes the Heat the same way.  
  Fix proposed: In TowerController._start, accept any open Heat: `_ => progress.isHeatOpen(heat) ? heat : progress.heatOpen` (isHeatOpen already checks that à la carte is valid and open). This fixes tower_end_screen.dart:104 too. Add a test from the Heat step to run.heat.
- **A clan stat gift opens an eight-stat picker, then ignores the stat the player chose** (both, `lib/screens/tower/tower_floor_screen.dart:1066`)  
  What happens: Open a clan's pouch and take its stat card, for example '+1 DEX'. The card text says 'Put +1 in a stat of your choice.' The 'choose a stat' page opens with all eight stats, shows a radar preview, and its button reads 'Confirm <STAT>'. Choose Constitution and confirm. The hero gets +1 Dexterity (the card's own stat) and the chosen Constitution is lost.  
  Fix proposed: Open TowerStatChoice only when the held card's clan is empty; a clan stat card goes through the normal confirm. Give it its own text (for example 'Your Dexterity rises by 1') in towerStyledCardFor and towerCardText. Alternatively, honour `stat` for clan cards if a free choice is what was meant.
- **After the fuse card, a consumed skill that had been placed on a face stays on the die and still plays** (both, `lib/data/tower/tower_skill_face.dart:405`)  
  What happens: Rogue: take the Poison Blade card and place it on a face. Later take the fuse card that turns it and its partner into Venomous Ambush ('{a} and {b} become one skill'). Poison Blade is gone from the known skills, but its face still holds it, so the die carries both the merged skill and a spent ingredient. For the human mage, Fireball and Shadow Step both stay beside Blazing Shadow.  
  Fix proposed: In towerApplySkillPlacements, skip any placement whose skill is not in hero.unlockedSkillIds (the fuse has already been applied), and put the merged skill on the first freed face. Add a guard test: after a fuse, every skill in diceSkillAssignments is unlocked.
- **Rank-up cards for the basic faces (Strike, Guard, Mend, Focus) do nothing in a played fight** (both, `lib/data/tower/tower_session.dart:69`)  
  What happens: A level-up table or the skill seller offers a rank-up of Strike ('Every Attack face on every die you hold: +1 damage'). The player takes it, twice. The Tower's Dice screens show the Attack faces at 3. In the fight the same faces roll 1: the card had no effect, and the screens show numbers the fight never uses.  
  Fix proposed: Carry the basic ranks into the session: in towerDieUpgradesOf, or in towerSessionOf only, add a FaceUpgrade.shift equal to the skill's rank for every numbered face of every owned die when run.basicSkills is on. If it goes in towerDieUpgradesOf, drop towerApplyBasicSkills so the hero does not count it twice. Add a test that the faces built from towerSessionOf equal towerHeroOf(run).diceFaces.
- **After a merge, a merged-away skill stays on the die and is still cast** (both, `lib/data/tower/tower_skill_face.dart:420`)  
  What happens: A Rogue who starts with Backstab takes a Poison Blade card and sets it on a face (any face, 'Let the die decide' included). Later the player takes the merge card 'Backstab and Poison Blade become one skill. Their ranks are lost.' The die then holds the merged Venomous Ambush and still holds Poison Blade on its face, and that face keeps casting it. The same happens with Smite, Second Wind and Iron Stance in the other recipes.  
  Fix proposed: In towerApplySkillPlacements, skip a placement whose skill is no longer in hero.unlockedSkillIds (after the lost skills are removed), or add towerFusedSkillsOf(hero) to the skipped set. Ideally give the merged skill the face of one of its placed inputs. Test every recipe with its inputs placed on numbered faces and on Skill faces.
- **Carver's Tower Face sets the first Guard to 2 instead of adding 1: it lowers 3-point Guards and cancels a paid recut** (tower, `lib/combat/carver_bastion.dart:130`)  
  What happens: Any Carver from Tower floor 2 on. (a) He takes the Bulwark Die (Tower Shield, Defend 3), or a clan die such as the Vigil, Ossuary or Tally Die (first Guard 3). In the fight that face becomes 'Carved Guard' worth 2, so the kit skill makes the die worse. (b) He pays the merchant's smith to recut the starter die's Guard, shown as '1 → 2'. In the fight the face is worth 2 with or without the recut, so the coins buy nothing. (c) On the Iron, Storm or Tide Die (Guard 2) the skill does nothing. The text says 'A Guard worth 1 more.'  
  Fix proposed: Add 1 to the face's own value: 'value': ((out[i]['value'] as num?)?.toInt() ?? 0) + 1. Rename the constant to a bonus. The starter die stays at 2, so the tuned base does not move. Add a test with a Guard of 3 and a honed Guard.
- **The simulator ignores most skill extras (splash, pierce, status on all foes, second status, reflect, cleanse, bonus roll), so the balance numbers undervalue those cards** (both, `lib/data/sim_combat/sim_fight_party_turn.dart:817`)  
  What happens: A ranger puts Rain of Arrows on a die face and plays it against a pack: in the real fight every other foe takes 80% of the hit. A mage's Linked Stroke chains 50% to one more foe, and a cleric's Dawn Lance goes through guard and armour. In every simulated climb these effects do not exist. The sweeps that set foe strength, calling win rates and card worth therefore treat these cards as plain hits, and packs as harder than they are for a player who holds them.  
  Fix proposed: In the sim's hero turn, read result.extras after rollFace: OR extras.pierces into 'piercing', splash the other living foes with extras.splashShare and splashTargets as Cleave already does there, apply the status to all foes on statusAll plus secondStatus, and handle reflect, cleanse and bonusRolls. Then re-run the calling and pack sweeps. Until then, add the gap to the 'Not played' list.
- **A la carte Heat never starts: the climb begins at the highest open ladder Heat instead of the rules picked** (both, `lib/screens/tower/tower_start_screen.dart:191`)  
  What happens: A player who has won at Smoke (Heat 2) opens the Heat step, takes the a la carte tab, ticks Embers + Smoke (footer: Marks x1.4), taps Climb and picks a hero. The climb starts at Flame (Heat 3), the highest ladder Heat open, not at Embers + Smoke. A player who has won at Pyre or Ash gets Ash whatever was picked. The step's marks multiplier, best floor and 'won' records per set can never be earned.  
  Fix proposed: In TowerController._start, use `heat` when progress.isHeatOpen(heat) is true, including an a la carte value (drop the `!towerIsCarte` exclusion), or have the start and end screens pass `carte: towerCartePicksOf(heat).toSet()`. Once this works, also fix tower_heat_view.dart:414: `won && heat >= towerHeatMax` is true for every a la carte heat (101 and up), so any a la carte win would read 'Ash conquered'. Test `heat == towerHeatMax` there.
- **Clan rank 4's oath at the start: the sheet offers the wrong clans, so some oaths are silently dropped and three clans are never offered** (both, `lib/screens/tower/tower_start_screen.dart:172`)  
  What happens: A player with 100 favour with Dominion starts an elf rogue. The sheet 'Swear at the start?' offers Lantern Dominion; they pick it and begin. The climb starts with no oath and no clan die, and nothing says so. In reverse, a player who earned rank 4 with the Vigil, the Compact or the Salt Crows (reward text: 'you may begin a climb sworn to it') is never offered that oath, unless they bought the clan before v2.10.201. The shop no longer sells clans, so a newer save can never use that reward for these three clans.  
  Fix proposed: In _begin, await towerDataProvider first and pass `pool: towerStartPoolFor(progress, race, profession, data)`, the same pool the controller checks.
- **Skill-test door promises "a finer chest above", but five of the six test doors never give one** (tower, `lib/l10n/app_strings.dart:3619`)  
  What happens: On a new climb (rules 23), at the fork above floor 3 (landing 4), take the skill-test door. It reads "STR check, 60%. Pass: a finer chest above." / "Réussi : un meilleur coffre au-dessus." Pass the test, then win floor 5: no loot table opens at all. The same happens on landings 8, 13, 23 and 28. Only the test on landing 18 (chest on floor 19) keeps the promise. The player risks a fall and a setback for a reward that does not exist.  
  Fix proposed: In code: let the passed test raise the next loot floor's chest (towerNextLootFloor) instead of floor landing+1, and have the door name it ("Pass: a finer chest on floor {n}" / "un meilleur coffre à l'étage {n}"). Text only: promise what a pass really gives on that fork (the potion).
- **Recutting a 3 on your clan's resonating die is paid for and changes nothing in the fight** (both, `lib/screens/fight/fight_setup.dart:398`)  
  What happens: Swear to a clan and roll its die (Resonance lit: faces 1 to 3 count one more). From floor 21, pay the Smith 20 coins or more to recut a face worth 3. The shop says "3 → 4". In the fight the face was already worth 4 through Resonance, and it is still worth 4 after the recut. All six clan dice have faces of 3, and on the Crows' die every face is a 3, so any first recut there is wasted. Two other offers lose value the same way. The Deaf Smith's Bargain promises +2 on the best Attack face, but a 3 gains only 1 in play, and a weakest face of 1 taken to 0 falls from 2 to 0. The rare stall's true cut (+2) on a 3 gives +1.  
  Fix proposed: Decide Resonance on the die's own face number before the smith's work: resonate the raw faces, then apply smithedFaces, in both the fight and the bot. Alternatively, have the shop show the value played and disable faces that gain nothing. The order needs care for the Bastion kit and for the basic-face ranks once those reach the fight.
- **Placing a new skill on a Skill face can also push a second skill off the die, and leaves a Skill face empty** (both, `lib/data/tower/tower_skill_face.dart:444`)  
  What happens: A Drawer (Voidkin) on the starting apprentice die: Channel on face 2, Umbral Veil on face 5, Arcane Missile on face 6. The first skill card (Zealous Conviction) is placed on Channel's face; the screen says only 'Channel is lost'. Result: Umbral Veil is gone from the die as well, Arcane Missile has moved to face 5, and face 6 is empty (plain Heavy Blow). Umbral Veil is still 'known', but there is no way to put it back. The same happens to a Kindler (Dwarf): placing on Prayer's face also drops Stoneskin. It also happens on any die whose Skill faces are full, when the card goes on one of the first of them.  
  Fix proposed: Leave the chosen faces out of the fill: pass simSkillAssignments the faces with every index in `chosen` turned into a closed face (for example {...face, 'fixed': true}), or add an `except` set of face indexes to simSkillAssignments. The remaining skills then go only to the Skill faces really free.
- **The fuse card can give a merged skill that is on no face, sometimes with an empty Skill face next to it, and the player is never asked to place it** (both, `lib/data/tower/tower_skill_face.dart:246`)  
  What happens: (a) A Drawer on the apprentice die with Channel, Second Wind on the Guard face, Frigid Grip on face 5 and Arcane Missile on face 6 takes the fuse Arcane Convergence at floor 11. Arcane Missile leaves the die, face 6 stays empty, and Arcane Convergence is on no face. (b) A hero whose Skill faces are all full takes the fuse: both ingredients are consumed and the legendary skill has no face. In both cases no 'place your skill' step opens, so the player gave up two skills for one that never rolls.  
  Fix proposed: Count a fuse's result as a skill waiting for its face (add the recipe's result in towerSkillCardsOf for a fuse card, and drop the consumed inputs), so the placement step opens. Also apply the fill fix of the previous finding.

### Medium

- **A Green Descent win at a Heat removes the Tower's own first-win bonus at that Heat (20 marks lost)** (both, `lib/data/tower/tower_progress.dart:427`)  
  What happens: A player has won the plain Tower, so Embers is open. They win a Green Descent at Embers and get its +20. Later they win the Tower at Embers for the first time and get no first-win bonus. In the other order, both bonuses are paid.  
  Fix proposed: Keep a separate towerHeatWon in TowerProgress, raised only by non-descent ladder wins and defaulting to heatWon for old saves. Use it in firstWinBonusOf for Tower runs. Leave heatWon as the shared field that opens Heats.
- **Hexborn's promised 'finer chest' never reaches the Gear, Supplies or Purse pouches** (both, `lib/data/tower/tower_pouch.dart:763`)  
  What happens: Take the rare rule card Hexborn, whose text says 'a hexed floor pays more: coin, a finer chest'. Win a hexed floor that deals a loot table. The Gear pouch's pieces, the supplies and the purse are of exactly the same tier as without Hexborn. Only the coins rise. This is easiest to meet in the Descent, where every depth deals loot. In the Tower, loot comes only every third floor, so a Hex from a loot gamble lands on a floor with no chest at all.  
  Fix proposed: Add towerHexbornTiersOf(run) to the tierBonus in both _lootTierOf and _gearCards. In the Tower, carry the bonus to the next loot floor when the hexed floor deals none.
- **The clan line on a gift announces twice the standing the gift gives** (both, `lib/screens/tower/tower_offer_view.dart:1101`)  
  What happens: On any clan gift in a pouch climb, the card's details read for example 'Crows +2 · Dominion +1'. After taking it, standing moves by half of that, so a player counting gifts towards an oath comes up short.  
  Fix proposed: Pass the run to _towerRippleLine and multiply by towerPouchOathPaceOn when run.pouches is true, or show the difference between towerStandingOf before and after the card.
- **The Grudge card ignores four of the six Bargains, although it promises every bargain** (tower, `lib/data/tower/tower_rare_cards.dart:290`)  
  What happens: Hold Grudge ("Every setback and every bargain sharpens your blows, before and after"), from a Level Up table or bought from the Hooded Stranger for 12 coins. Then take the bargain of the Ember Sister, the Last Croupier, the Deaf Smith or the Courtier of the Reeds (floors 6 and up). The damage stat does not move. Only the Tally-Clerk and the Cup-Factor count.  
  Fix proposed: Count the floors where the bargain was taken: `{...run.bargainTaken, for (final e in run.bargains.entries) if (e.value > 0) e.key}.length`. Make the same change in the bot's towerBotRareChoice (line 454).
- **The trader charges for a salve at full health and heals nothing** (both, `lib/data/tower/tower_events.dart:892`)  
  What happens: Reach any trader (landing, Market, Descent shop node or hunters' camp) with full health, for example after a Rest or a won warden. Tap Salve, then Buy. The coins go, health does not change and the line turns to "Bought". The pop-in only says "Heals 40% of your health", with no warning.  
  Fix proposed: Refuse the salve in _canTake / towerBuy and in _storeView's `affordable` when run.health >= hero.maxHealth. Show "already at full health" instead of the poor-purse line (same reason field as #1729). Keep the Ember Sister out of the draw at full health, or show the real heal.
- **A potion bundle bought with one free place sells two potions and gives one** (both, `lib/data/tower/tower_events.dart:949`)  
  What happens: With 4 potions in a bag of 5, buy the trader's Potion bundle. The pop-in says "2 potions into the bag" at full price. The bag goes to 5 and the second potion vanishes: it is not drunk, heals nothing and pays nothing, even with the Brimming card ("A potion drunk for want of room heals far more, and pays in coin").  
  Fix proposed: In towerBuy's potions case, drink what passes the cap as towerTakeLoot does (health += towerOverflowHealOf, coins += towerOverflowCoinsOf). Otherwise show the real amount (room left) in the good's text.
- **The Stranger's rare card shows a raw key, "tower_rare_null_name", to a hero who already holds a rare card** (tower, `lib/screens/tower/tower_store_menu.dart:101`)  
  What happens: Take a rare rule card from a Level Up table (from floor 6), then meet the Hooded Stranger on a landing where "A rule, held back" is one of his three wares (3 of 5 are laid out). Tap it. The pop-in reads "tower_rare_null_name · A rare card, the kind the Tower keeps for itself. The stall wants more coin than you have", whatever the purse holds.  
  Fix proposed: When cardId is null, show only tower_ware_rare_desc with a reason ("You already carry a rule card"), or do not lay the ware out while a rare card is held.
- **In the perk picker, "Back to the menu" takes off the perk you wear** (both, `lib/screens/tower/tower_marks_shop.dart:303`)  
  What happens: Own a perk and wear it. On the marks screen, tap the "Perks for this climb" box to look, then tap the last line, "Back to the menu" ("Retour au menu"). The dialog closes and the worn perk is removed and saved. The next climb starts without it unless the player notices the empty slot.  
  Fix proposed: Make the Back option pop null. If taking the perk off here is wanted, add a separate option that says "Wear none".
- **The Rival door does nothing when the climb has no reason for a rival: the promised skip never happens** (tower, `lib/data/tower/tower_events.dart:1559`)  
  What happens: Any newer player: no single foe slain 10 times over all climbs, and no clan antagonised this climb or the last. At the fork before floor 8, 13, 18, 23 or 28 the doors include 'Rival', whose card reads 'Win to land on floor 10'. The player gives up the Rest or the Market and takes it. The floor is then an ordinary fight: no rival card, no round limit. Even when it is won in 1 round, no floor is skipped and nothing is said. The door was wasted.  
  Fix proposed: Either let a rival chosen through a door always hold (skip the towerRivalHolds test when the event comes from _doorDrawn), or have towerDealDoors leave 'rival' out of the draw when towerRivalReasonOf(run) is null, as it already does for 'test' with testOpen. Add a guard test that every Event door taken gives towerEventKindOf == the door's event.
- **Floor 19: talking past the guardian, or failing the check, silently loses the merchant that always stands before the floor-20 boss** (tower, `lib/data/tower/tower_events.dart:1770`)  
  What happens: Case 1: floor 19 holds a parley. The card says a pass gives up 'this floor's spoils, its card and the healing a win brings'. The player talks and passes, and lands on floor 20 facing the boss with no merchant, so the coins saved for a salve, potions or a boon cannot be spent. Case 2: floor 19 holds a setback and the check fails. The player falls, climbs back and wins floor 19 again, and the merchant never opens. No text says the shop is lost.  
  Fix proposed: Open a fixed shop (towerShopFloorsOf) whenever the climb first arrives on the landing above it, including after a parley pass and after re-winning the floor following a fall (for example if bought[floor] is empty and it was never opened). Otherwise hold no parley or setback on floor 19, or add the merchant to towerParleyForgoes and to the texts.
- **The strangler-fig fruit always heals: its 3 in 10 Hex can never happen** (descent, `lib/data/tower/descent_stops.dart:232`)  
  What happens: At any event node drawn as the Strangler-fig fruit, choose "Eat it". The rules say 7 in 10 feed the hero (30% of max health) and 3 in 10 hex. Every fig on every seed feeds. So the risky choice is a free 30% heal, and the Hex work about to ship will change nothing here.  
  Fix proposed: Skip the event's draw first, as the checks do: `final random = _stopRandom(run, node)..nextInt(DescentEvent.values.length); final fed = random.nextInt(10) < 7;`. Do the same in _switchBranch (line 356) and _drop, whose picks also reuse the event's first draw. Add a test that both outcomes occur across seeds. Core should note that this makes the Descent slightly harder, so it belongs in the same simulator run as the Hex fix.
- **Guardian rewards follow the Tower's floors 5/10/15/20, not the Descent's guardians at 6/12/18/24** (descent, `lib/data/tower/tower_run.dart:1583`)  
  What happens: Beat the Moss Warden (depth 6), the Bone Keeper (12), the Waking Finger (18) or the Gardener (24): no warden or boss marks, mastery or favour. Clear an ordinary node at depth 5, 10, 15 or 20 instead and you get them. The end screen counts a Warden or Boss at those depths too: a run that dies at depth 11 lists a boss beaten though it never met one. Winning the whole Descent pays no top bonus in marks, mastery or favour. Perks are off as well: Second wind ("more after a warden or a boss") gives its larger heal after depths 5/10/15/20 and the small one after real guardians. Early word ("Wardens and bosses give extra flask potions") adds 2 potions on ordinary nodes 5/10/15/20 and none against any guardian.  
  Fix proposed: Add one helper, e.g. towerKindAt(run, floor): for a descent, 6 and 18 are warden, 12 and 24 boss (24 the top), the rest fight; otherwise towerBudgetOf(floor).kind. Use it in the six places above. towerMarksOf takes only numbers, so pass it the run or the mode. The size of the Descent's top bonus is Core's to set.
- **Winning a Heat first in the Descent permanently removes the Tower's first-win marks for that Heat** (both, `lib/data/tower/tower_progress.dart:427`)  
  What happens: The player has won the Tower on the plain climb, so Heat 1 (Embers) is open. They win the Green Descent at Embers (+20 marks), then win the Tower at Embers for the first time: +0 instead of +20. In the other order both wins pay +20. The same happens at every Heat from 1 up.  
  Fix proposed: Keep a separate towerHeatWon record, raised only by non-descent, non-carte wins. For old saves, default it to heatWon. Read it for the Tower's bonus, and leave heatWon as the record that opens Heats.
- **Ranking up a skill can push that same skill off the die** (both, `lib/data/tower/tower_skill_face.dart:444`)  
  What happens: A human Warrior sets a new skill on face 3 (the Heavy Blow slot), replacing Human Resolve. The die now holds the new skill and Shield Bash. A level-up offers a rank-up of Shield Bash and the player takes it. Shield Bash leaves the die, and Human Resolve, which the screen had said was 'lost for the rest of the climb', comes back in its place. The rank paid for is on no face.  
  Fix proposed: Leave the chosen faces out of the open ones passed to simSkillAssignments (for example, a set of taken indexes), so no remaining skill is dealt to a face it cannot have. Also record a replaced calling or people skill so it stays off the die, since the screen says it is lost: today `replaced` is '' for those.
- **The rank-up card says a skill is 'not on a face yet' when it sits on a numbered face** (both, `lib/screens/tower/tower_rank_die.dart:36`)  
  What happens: The player lets the die decide where a new skill goes; on the starter die the pick is often a numbered face, such as Guard. Later a rank-up card for that skill appears. Under it the die reads 'Your die · this skill is not on a face yet' and no face is lit, although the skill's icon is drawn on that face in the same picture. The player is told the upgrade has no face and may refuse a good card.  
  Fix proposed: Light a face when faceSkillId(f, kept['$i']) == skillId, with kept from limitedFaceAssignments as the tiles already do, whatever the face's type. For a basic skill, light only the numbered faces that carry no skill.
- **After Confirm, spells and Bastion's arts stay usable while the hand plays out: Fury is spent for nothing and once-a-round rules can be used twice** (both, `lib/screens/fight/fight_rounds.dart:320`)  
  What happens: The window is the time between tapping Confirm and the foes' turn (about 1.9 s at normal pace, plus the effect words). (1) Carver, floor 2 or deeper, 2 or more Fury left after the blow: tap Confirm, then tap the lit Shoulder In chip (Ram from floor 16, 4 Fury). The Fury is paid, but the strike is already resolved and the round's start clears the bonus, so the art does nothing. The code says these arts are used 'between rolls'. (2) Carver, floor 5+: Brace before Confirm, then Brace again just after it, with 4 Fury in all: a once-a-round art used twice in one round. (3) Drawer: Two Hands (floor 5+) or Open Vein (floor 10+) used before Confirm is ready again for a spell cast just after it, so it works twice in the round. (4) Two foes or more: tap a single-target spell in that window and the target sheet stays open through the foes' turn. A pick made while the foes act is dropped without a word. A pick made in the next round can name a foe that fell to poison, burn or thorns meanwhile, and its mana is spent.  
  Fix proposed: Add _settlingRound to _foesBusy, and have _bastionCanUseArt and _carverCanPayPrice return false while _foesBusy (or _settlingRound) is true. In _castSpell, after the target sheet closes, also stop if the picked foe is no longer alive or _canPaySpell(spell) is false.
- **Block left over from a round when the foe did not strike is counted twice in the next round's incoming blow and armour preview** (both, `lib/screens/fight/fight_queries.dart:402`)  
  What happens: Armour meter on (every new run). Round N: the hero confirms a Defend face while the foe spends its turn on a wind-up, guard, rally, heal or tamper, or is stunned or staggered. The block goes into the armour meter. Round N+1: the foe's strike is read (this is often the doubled wound-up blow). Before the roll, and with any face other than a bigger Defend on the table, the health bar's '-N' and the armour chip still add last round's block on top of the meter that already holds it. The screen says the armour takes more, and the hero loses less, than really happens. At Confirm actor.block is overwritten, so the blow lands harder than shown. Fast rounds use the same number for their 'stop, you will be hurt' check, so they can stop too late.  
  Fix proposed: With the meter on, set member.block = 0 once it has been folded into the meter, but keep a separate value or flag for what later reads target.block > 0 in the same turn (ward bite, guard signs). Or clear block for every member in _startPartyRound after the foes' turn.
- **A Carver art tapped just after Confirm takes the Fury and does nothing** (tower, `lib/screens/fight/fight_rounds.dart:252`)  
  What happens: Carver, floor 2 or higher. Confirm a round that leaves 2 or more Fury. While the hero's blow plays, before the foes start to act, the Shoulder In chip (or Ram from floor 16) is lit. Tap it: 2 (or 4) Fury is taken. The bonus is wiped when the next round opens, so no strike ever gets it. The same window lets Brace be used twice for one round.  
  Fix proposed: Return false from _bastionCanUseArt while _settlingRound (and _foePhase) is on. Do the same in _carverCanPayPrice, where the price can be paid twice for one round.
- **When Aim reaches 5 on a face that does not strike, the bar promises a Called Shot but the next striking face scatters it** (tower, `lib/combat/tracker_core.dart:53`)  
  What happens: Tracker at 4 Aim. A Guard or Mana face lands and Steady Breath, which is automatic, carves the 5th notch. The bar shows 'CALLED SHOT ×1.5 · pierces'. The player confirms, or rerolls. The next Attack face or pure damage skill that lands drops the Aim to 0 (or 2 with Patience, once a fight), so no Called Shot fires. At the start of a new round the player must roll, so nothing avoids it. The same happens when a strike brings the Aim to 5 and is then rerolled into a Guard. Only a skill that both heals and deals damage can still cash that Aim.  
  Fix proposed: Core's choice. Either do not scatter on a round's first roll (only on a reroll, which is what the warning 'a reroll scatters your Aim' says), or stop Steady Breath at 4. Show the CALLED SHOT label only when the face now showing would fire it. The first option changes balance and needs a sweep.
- **FAST rounds keep a cursed or silenced face: the pill confirms a blank as if it were a full Attack or Skill** (both, `lib/screens/fight/fight_fast_rounds.dart:137`)  
  What happens: The hero turns FAST on in an ordinary floor's fight against a foe that tampers with dice: a hollow_court_inquisitor (edict_of_silence) or a tear_spawn (rotting_mark, a curse), both in the Tower's ordinary foe lists. The die lands on a Skill face under Silence, or on a cursed Attack face, with rolls left. That face now does nothing (a cursed one also costs health when played). FAST rates the face as printed on the die, finds it above the die's mean and confirms it. The round is wasted with two free rerolls unspent. A player, and the bot FAST says it copies, would reroll at once.  
  Fix proposed: In _fastRerolls, while rolls are left (_rollCount < _rollCap), return true when the landed face.type is 'Empty', before calling towerFastRerolls. Better, pass a 'blank' flag into towerFastRerolls so that both players share one rule, and add a test with a silenced Skill face.
- **The Kindler's fire and the early blow cap are applied in opposite orders in the simulator and the real fight** (tower, `lib/data/sim_combat/sim_fight_enemy_turn.dart:491`)  
  What happens: Floors 1 to 10, cleric with a lit Watchfire, struck by a blow above the cap (30% of max health). Example: max health 40, so the cap is 12, a blow of 22 after armour and 10 fire. In the simulator the blow is cut to 12, the fire takes 10 and the hero loses 2. In the real fight the fire takes 10 of the 22, the remaining 12 is under the cap and the hero loses 12. The player's fire is spent for no benefit, since 12 is what the cap alone would have cost. So the cleric's early floors are measured as safer than they are.  
  Fix proposed: Pick one order for both. Capping first and then letting the fire soak is kinder and makes the fire always worth something: move the real cap above the Watchfire block. If the real order is intended, move the sim's fire block above the cap and the Second Wind check, and re-measure the cleric on floors 1 to 10.
- **Simulated new-player climbs are offered clan oaths before floor 10, which the game holds back from new players** (tower, `lib/data/tower/tower_bot.dart:332`)  
  What happens: A new player (never past floor 10, no win) climbs. The app starts the climb with oathsLate, so no oath card is dealt until the floor-10 boss is beaten. The simulator's 'no unlocks' player (const TowerProgress()) starts without that flag and can be offered and take an oath on earlier floors. The numbers used as the new player's win and reach rates are therefore for a climb a new player cannot play.  
  Fix proposed: Pass oathsLate: towerOathsLateFor(progress) to towerStart in playTowerRun, then update the pinned 'no unlocks' numbers (qa_tower_live_pin_test and the sim guards) in the same change.
- **Parleys earn no clan favour, though the Clans tab says they do** (tower, `lib/data/tower/tower_mastery.dart:213`)  
  What happens: The Clans tab reads 'Oaths, gifts, Bargains and parleys earn a clan's favour.' A player talks their way past a clan's guardian. The end screen's favour card and the clan's rank gain nothing for it, on any climb.  
  Fix proposed: Save the clan of each parley passed on the run (e.g. a clan to count map, written in towerChooseParley on a pass) and add 1 favour each in towerFavourOf. Otherwise remove 'parleys' from the text in both languages.
- **The Green Descent's marks, mastery and end tally count wardens and bosses at the Tower's floors, not at the Descent's own gates** (descent, `lib/data/tower/tower_run.dart:1581`)  
  What happens: A player goes down to depth 6 and dies to the first guardian there. The end screen says 'Wardens 1' though they beat none, and pays a warden's marks and mastery. A player who beats that guardian and dies on depth 7 gets nothing for the guardian. A player who wins the whole Descent is told they beat 2 wardens and 2 bosses, and the last boss (the Gardener, depth 24) pays only an ordinary floor: no top marks (15), no top mastery (10), and no 5 favour with the sworn clan.  
  Fix proposed: Give the four counts one helper that returns a cleared floor's kind for the run's mode. In a descent, read it through descentStandInFloor(depth) for the four gates, and treat descentDepths (towerTopOf(run)) as the top.
- **A boon bought from a merchant by the fire: the foe's flag stays live over the three cards, and using it takes the first card for the player and starts the fight** (tower, `lib/screens/tower/tower_floor_screen.dart:1212`)  
  What happens: On an ordinary floor with a chance merchant by the bonfire, tap the merchant and buy a good that deals three cards (his boon). The three cards open with 'choose one', and Not now, Reroll and skip are hidden because the boon is paid for (#1741). The next foe's flag is still drawn at the bottom right and still takes taps. Tap it (it names the foe), tap again: the fight opens. The first of the three cards has been given to the hero without a choice or a message, and the merchant is closed.  
  Fix proposed: Do not draw the flag (nor the merchant's figure and hint) while run.stallOffer is not empty: use (bonfire || merchant) && run.stallOffer.isEmpty for these overlays. As a second guard, onEnter should return early when a boon is waiting.
- **After Banish, the remaining cards show the banished card's stat bonus, on the card, in the words and on the radar** (both, `lib/screens/tower/tower_offer_view.dart:1037`)  
  What happens: On a Level Up table with enough coins, hold a card, open the change-hand menu, choose Banish and confirm. The card leaves and the others move up one place, but each keeps the '+1 STAT' of the card that used to be in its place. The player then picks a skill for a stat it does not give. A card can also lose its stat line, or show one it does not have.  
  Fix proposed: Rebuild the stat list when the offer changes: clear it in didUpdateWidget when widget.run.offer differs, or key it by card rather than by index. Adding the banished count to the view's ValueKey also works.
- **Elite doors and Elite floors promise a better chest on floors that have no chest** (tower, `lib/l10n/app_strings.dart:3645`)  
  What happens: On landing 18 or 23, take the Elite door: "A finer chest and 2 more coins." / "Un meilleur coffre et 2 pièces de plus." Beat the harder foes: no chest opens, only the coins and the usual oath or Level Up steps. Also, any ordinary Elite on a non-loot floor (two floors out of three) shows the arrival line "A tougher foe leads this fight: more health, a bigger chest." (tower_arrival_elite_line, l.3815), and no chest follows.  
  Fix proposed: Show the chest half of the line only when towerLootFloorOf(run.rules, floor) is true, and otherwise say what the Elite pays (coins, XP). Or carry the tier over to the next loot floor.
- **Fourth card perk (70 marks): three callings never see a fourth loot card, and its real main effect is not stated** (tower, `lib/l10n/app_strings.dart:4644`)  
  What happens: A Drawer, Kindler or Tracker spends 70 marks on "Fourth card: Loot tables show a fourth card on the lower and middle floors." / "Les tables de butin montrent une quatrième carte dans les étages bas et moyens." and wears it (one perk slot). Opening Gear, Supplies, Purse or Gamble always shows 3 cards at most, never 4. A Carver or Inker sees a fourth card only in the Gear pouch. The extra card on the first two Level Ups, which every calling gets, is mentioned nowhere.  
  Fix proposed: Reword to what it does, for example "One more piece in the Gear pouch (floors 1 to 20), and one more card on your first two Level Ups." / "Une pièce de plus dans la bourse d'Équipement (étages 1 à 20), et une carte de plus à vos deux premières montées de niveau." Or add the fourth card to the other loot pouches.
- **Heat level Smoke says "one affix more" but adds two to almost every warden and boss** (both, `lib/l10n/app_strings.dart:4460`)  
  What happens: Pick Heat 2 (Smoke) on the Heat step: "Wardens and bosses carry one affix more." / "Les gardiens et les boss portent un affixe de plus." On floors 5, 15, 20, 25 and 30 the foe carries two more than at Heat 1. The floor-25 warden goes from 1 affix to 3, and the floor-30 boss from none to 2. Only the floor-10 boss gets one more.  
  Fix proposed: "Wardens and bosses carry two affixes more (the floor-10 boss, one)." / "Les gardiens et les boss portent deux affixes de plus (le boss de l'étage 10, un)."
- **Rare card Grudge: "every bargain sharpens your blows", but the bargains of four of the six characters count for nothing** (tower, `lib/l10n/app_strings.dart:3527`)  
  What happens: Hold Grudge ("Every setback and every bargain sharpens your blows, before and after." / "Chaque revers et chaque marché aiguise vos coups, avant comme après."), then accept the bargain of the Ember, Croupier, Smith or Courtier character on a store floor. You pay the price, and Grudge gives no damage point. Only the Tally-Clerk's and the Cup-Factor's bargains count.  
  Fix proposed: In towerGrudgePointsOf, count the bargains taken: floors where the cut is above 0, united with run.bargainTaken. The text is then true.
- **A Twin gamble's second piece of gear replaces what you wear, or what you just chose, without asking** (both, `lib/data/tower/tower_hero.dart:520`)  
  What happens: Turn over a loot gamble card that is a Twin whose two cards are both gear. The game asks about the first piece only (Replace, or Keep mine). Once you answer, the second piece is put on by the automatic score rule (attack plus armour, ties go to the new piece). If it is for the same slot, it takes off the piece you just chose or just kept. A sword can be swapped for a shield this way. No screen names the second piece as worn, and the Tower has no way to put the old one back on. In the Gamble pouch with three face-down cards, the Twin's two pieces were never shown at all.  
  Fix proposed: After the first answer, queue the second gear card as its own pendingGear so the Worn / New sheet opens for it too, and save that answer separately, since gearKept has one entry per floor.
- **Unique effects and set bonuses work in the fight but no gear card, replace sheet or inventory line in the Tower mentions them** (both, `lib/screens/tower/tower_offer_view.dart:487`)  
  What happens: A loot card offers the Bloodthorn Blade (heals 20% of its damage), the Thornmail Hauberk (30% of a blow sent back), the Tearwalker Boots (+4% dodge), or a piece of the Harbourwatch or Hollow Court set. The card, the Worn / New sheet and the inventory show only attack, armour and element numbers. Next to a plain sword with 5 attack, the Bloodthorn Blade (3 attack) reads as a red loss, and "The piece you wear is lost" is said without naming the effect you give up. A player holding two Hollow Court pieces is never told that a third adds +2 attack and 10% lifesteal. The same applies to the Phoenix Sigil when it comes as loot; only the rare stall describes it.  
  Fix proposed: Show itemTraits' unique line and the item's set line (pieces worn out of the total, and the next bonus) on the gear card's words, on both tiles of the replace sheet and in the inventory bar. When a worn unique or a set bonus would be lost, say so. The strings already exist in English and French.
- **A Luck nudge onto a striking or kindling face gives the calling's meter nothing, though the same face landing by a roll does** (tower, `lib/screens/fight/fight_dice_rules.dart:768`)  
  What happens: A Tower rogue starts with Luck 4 (professions.json bonusLuck 4), so one nudge a fight; an elf (+3) also gets one, an elf rogue two. The die lands on Guard. The player long-presses it and taps 'Nudge to Attack (1 left)'. The die now shows and plays Attack, but the Edge bar does not move, so the last notch before an Edge strike is missing. The same Slash reached with Reroll gives +1 Edge. The same gap applies to an elf Carver (no Fury), Tracker (no Aim) and Kindler (a nudge to Heal or Focus kindles nothing). For the Carver the Fury is lost for good: the confirm deliberately adds none, assuming the face carved as it landed.  
  Fix proposed: Move the per-calling calls of _rollDice into one helper, _faceLanded(actor, face, skills), and call it from _rollDice, _nudge and _springHex. For the Tracker, decide whether a nudge at 5 Aim should scatter as a reroll does.
- **A foe's Hex feeds the meters unevenly: the Carver and the Drawer are paid for both faces, while Inker, Tracker and Kindler get nothing for the face they end up with** (tower, `lib/screens/fight/fight_dice_rules.dart:755`)  
  What happens: From floor 8, a cultist acolyte, void wisp or demon tormentor lays Hex of Ill Luck. On the next first roll the die is rolled again at once. A Carver whose two faces both strike gains 2 Fury from the Hex, so the curse helps him. An Inker with the same two faces gains 1 Edge. An Inker whose Guard is hexed into a Slash gains 0 Edge with a Slash on the table. A Kindler hexed onto Heal or Focus gets no fire. A Tracker hexed onto a strike gets no Aim, or at 5 Aim does not scatter.  
  Fix proposed: Use the same _faceLanded helper as for the nudge, and choose one rule for all five callings. The simulator's rule (only the face that stays counts) matches a Hex being bad for the player; it needs the Hex resolved before the first face is carved or poured.
- **When a warden or boss crosses a phase, its die under the health bar keeps the old move while it plays another** (tower, `lib/screens/fight/fight_foe_dice.dart:262`)  
  What happens: On a warden or boss floor (for example the Rat Matriarch on floor 5 at 40% health, the Legate on floor 10 at 40%), the foe's die reads 'Strike -3'. The player's hit takes it across the threshold and its move is rolled again at once. The icon under its bar still says 'Strike -3', lights up gold as it acts, and the foe heals, winds up or casts something else. With a spell cast between rolls it affects a decision: the phase is crossed before Confirm, the icon and its detail sheet name a move that is gone, and the hero's bar already shows the new blow.  
  Fix proposed: When _advanceBossPhases (or any change to pendingMove during a round) rolls a new move, rebuild that foe's entry in _foeDieFaces and _foeDieLanded from the new move, ideally with a short re-throw so the player sees the change.
- **In a rain storm every Burn goes out after one tick, but the storm's tags never say so and the Burn pop-in still promises several turns** (both, `lib/screens/fight/fight_rounds.dart:1375`)  
  What happens: Reach a storm floor (floor or depth 5 or 10 under rain) and set a foe on fire with a Fire skill or spell. Tap the Burn icon: it reads 'Next turn: -4 -> -3 HP (Rain) · 3 turns left' (EN and FR). The foe takes one tick in its turn, then as the next round opens the log says 'The fire on X goes out'. The other two turns never come. This repeats every round for the whole fight, not only while the thunderstorm anomaly is active. The weather tag, the arrival panel and the in-fight Rain chip only announce 'Fire -30%', the same sentence as plain rain, and the Burn tip says only Water or Ice puts it out. A player who builds on Burn picks the wrong skill for a boss or warden floor.  
  Fix proposed: Give the storm its own effect sentence (EN and FR) saying it puts burns out each round, used by the tag, arrival panel and chip. In nextTickFor, return turnsLeft 1 when the sky is a rain storm and the burn does not ignore weather.
- **A foe's die shows its blow without the weather and the anomaly, so its number disagrees with the incoming-blow preview and the real hit** (both, `lib/combat/foe_die.dart:185`)  
  What happens: On a floor with weather, face a foe that lands an elemental move: in the Descent, Moss Warden, Stone Sentinel, Thorn Liana or Strangler Fig with Molten Backlash (Fire) under rain; in the Tower, an Inquisition or angel foe with Fireball or Smite, or a Frigid Grip (Ice) foe in the snow. With the die fully read, its label says for example 'Molten Backlash -20' and its pop-in says 'Damage 20 (before Weaken)'. The blow is worked out from 14 in the rain, and from 25 instead of 20 for an Ice blow in the snow. The hero's bar and the hit use the corrected number, so two numbers on the same screen disagree, and the pop-in names Weaken as the only thing left out. The same gap appears on every foe blow while Sinking Ground (-20%), Flash Flood (-15%) or Sunburst/Tailwind (+10%) falls on the enemy side. Tapping the foe also gives the unadjusted number in its sheet.  
  Fix proposed: Show the grounded number: map each face's damage through _groundDamage(damage, element, byParty: false) when building the views (_foeDiceViews and fullFaces), and use _expectedHit's raw in the enemy sheet. Keep the raw number for the die[at] != rolled match.
- **An anomaly's 'damage' or 'Light' percentage also cuts or raises the hero's healing spells and block spells** (both, `lib/screens/fight/fight_actions.dart:96`)  
  What happens: Kindler with the starting spell Mending Light. Sinking Ground (rain or fog floors) or Flash Flood falls on 'Your side: damage -20%' (or -15%): Mending Light heals 4 instead of 5. Under an Eclipse ('Light -30%') heals from Mending Light and Sanctified Ground drop as well, and under Marsh Lights they rise. The Drawer's Ink Ward block goes through the same cut, visible once its block is above 2. The text speaks of damage only, and the same hero's Heal and Defend faces, healing skills and potions are not changed.  
  Fix proposed: Apply _groundDamage only when spell.effect == SpellEffectKind.damage, and return the plain amount for heals and blocks.
- **Second wind heals its big share at depths 5, 10, 15 and 20, and only the small share after the Descent's real guardians** (descent, `lib/data/tower/tower_coins.dart:488`)  
  What happens: Buy and wear Second wind (50 marks), start a Green Descent. The perk says 'You recover a little after every floor, and more after a warden or a boss.' Beat the gate at depth 6, the Bone Keeper at 12 or the gate at 18: 8% of max health comes back, the ordinary share. Win any node at depth 5, 10, 15 or 20 (a plain fight, even a cache): 15% comes back.  
  Fix proposed: Add one helper for the kind of the run's own floor (for a descent: descentSingleDepths / the node's kind, or towerFloorOf(run, data).kind) and read it here instead of towerBudgetOf(run.floor).
- **Early word gives its two extra flask potions at depths 5, 10, 15 and 20, never at a Descent guardian** (descent, `lib/data/tower/tower_rules4.dart:499`)  
  What happens: Wear Early word (45 marks: 'Wardens and bosses give extra flask potions'). In a Green Descent, stand before the gate at depth 6, the Bone Keeper at 12, the gate at 18 or the Gardener at 24: the flask holds the ordinary 1. At an ordinary fight on depth 5, 10, 15 or 20 it holds 3. The potions are missing in the four fights the perk is bought for.  
  Fix proposed: Use the same descent-aware floor kind helper as for Second wind.
- **The better-rarity skill cards come at depths 5, 10, 15 and 20, not at the Descent's guardians** (descent, `lib/data/tower/tower_rewards.dart:210`)  
  What happens: In a Green Descent, gain a Level Up by beating the Bone Keeper at depth 12: its skill cards roll at ordinary rarity. Gain one at depth 5 or 10 on a plain fight: they roll one rarity step higher, as after a Tower warden or boss.  
  Fix proposed: Pass the fought floor's kind to towerRarityStep (or a `peak` flag from the run) instead of reading the Tower's table by depth.
- **Clan favour for bosses is paid at depths 10 and 20, never for the Bone Keeper, and a won Descent never pays the top's favour** (descent, `lib/data/tower/tower_mastery.dart:242`)  
  What happens: Swear to a clan and win a Green Descent. The clan gets 2 favour for depth 10 and 2 for depth 20 (ordinary nodes), nothing for the Bone Keeper as such, and none of the 5 for a win: 4 instead of 7 (2 for depth 12, 5 for depth 24). Dying at depth 11, before any boss, still pays the 2 boss favour. Favour drives the clan ranks, so every won Descent is short by 3.  
  Fix proposed: For a descent, count bosses from descentSingleDepths (midBoss at 12: towerFavourSwornPerBoss) and pay towerFavourSwornTop at towerTopOf(run).
- **A trader or a Bargain won at depth 2 is skipped at depth 3: the Tower's forced early ambush starts the fight over the open store** (descent, `lib/data/tower/tower_one_choice.dart:62`)  
  What happens: At depth 2, meet the hunters' camp and trade with them, or speak to the pool. The store or the Bargain should open on the landing below. Pick a plain fight at depth 3: the ambush banner comes up and goes straight into the fight, and winning it closes the store. FAST rounds hides the banner and leaves the store on screen, and so does pressing Back on the pre-battle screen. A player who does neither never gets what the event gave.  
  Fix proposed: In towerLandingStepOf, let an open store or Bargain come before the straight ambush, or lift the forced ambush for descents (#1772).
- **At Pyre and Ash, a cache at depth 13 or 23 is empty, and every node there loses its loot** (descent, `lib/data/tower/tower_levelup_loot.dart:590`)  
  What happens: Start a Green Descent at Heat 4 or 5 (or à la carte with Pyre). Choose a branch to a cache at depth 13 or 23 and tap 'Open it': no pouch and no loot card. The way was chosen on the map for its table, and nothing marks it as empty.  
  Fix proposed: Never apply Pyre's cut to a treasure node. Better, give the Descent its own cut depths, or show the emptied nodes on the map.
- **The Descent uses the Tower's sky by floor: a certain sandstorm on every node of depths 15 and 20, no guaranteed storm at its guardians, and snow in the jungle from depth 21** (descent, `lib/data/tower/tower_weather.dart:112`)  
  What happens: In any Green Descent, fight a node at depth 15 or 20: it is always a sandstorm, whatever the seed (both sides lose 3% health a tick, Perception 4 lower). In the Tower that is the warden's and boss's floor; here it is an ordinary jungle fight, and the gate at 18 never storms. From depth 21, in the Glow Cistern and the Gardener's chamber, about 60% of fights are under snow (Fire -25%, Ice +25%).  
  Fix proposed: Give descents their own sky: jungle kinds by stretch (rain, fog), with storms, if any, keyed on the guardians' depths. At least use the spell sky, with no forced storm on ordinary depths.
- **Dice not in play hide the skills they would roll, and the Dice tab prints the current die's skill on another die's face** (both, `lib/screens/tower/tower_bookmarks.dart:585`)  
  What happens: The hero owns two dice and has placed Power Strike on face 1 and Mending Touch on face 2 of the starting die, then plays another die. Under 'Fight with <starting die>' the faces are drawn as plain Attack and unnamed Skill faces, and the Dice tab lists that die with no skill. Once in play it does roll Power Strike, Mending Touch, Human Resolve and Shield Bash. The player chooses a die on faces that are not what the fight will roll. In the Dice tab, tapping a face of the other die also adds the name of the skill sitting on the same-numbered face of the die in play.  
  Fix proposed: Use towerDieAssignmentsOf(run, data, dieId) for every die in both places, and read `assigned` at line 585 from that die's own map.
- **The Spare die ignores the skills the player placed on it** (both, `lib/data/tower/tower_rare_cards.dart:353`)  
  What happens: The player places cards on the starting die (for example Power Strike on its first Attack face), later moves to a better die, and takes the rare card Spare die. Each fight's free opening roll uses the old die without those placements: a face the player gave a skill rolls as a plain Attack or Guard, and a skill the player had pushed off that die is back on its Skill face. The choice of 'your best die' is made on the wrong faces too.  
  Fix proposed: In towerSpareDieOf and towerOpeningDieOf, take the placement from towerDieAssignmentsOf(run, data, dieId) instead of filling the die afresh, and have the bot use the same map.
- **While the Tower's door opens, the start page's hidden buttons still work: a tap on the invisible Descent button turns the climb into a Green Descent** (both, `lib/screens/tower/tower_start_screen.dart:337`)  
  What happens: A player who has won once (the Green Descent card is on the start page) taps Enter. The door opens and the camera zooms for 2.85 s, and the words and buttons fade out in the first 0.3 s. The player taps the lower right of the screen to hurry the animation, where the invisible 'Go down' button still is. The door starts again from closed, then the Heat step and the hero choice open as usual. The hero choice still asks 'Who climbs the Tower?'. The run that begins is a Green Descent, not the climb they entered. In the same way, a tap where Enter was restarts the full 2.85 s each time, so impatient taps make the wait longer.  
  Fix proposed: Add an `_entering` flag set at the start of _create and cleared when it returns, and wrap the overlay in IgnorePointer while _entry.value > 0. Optionally, let a tap during the entry skip to its end instead of restarting it.
- **Lose the fight that covered the Leave question, and the end screen replaces the question instead of the floor: Back shows an endless 'Still gathering the pages…', and 'Climb again' stacks a second floor screen** (both, `lib/screens/tower/tower_floor_screen.dart:190`)  
  What happens: Floor with a setback check that is followed by a fight. 1) Tap Face it. 2) While the d20 rolls, tap Leave in the title bar: the question 'Leave the climb?' opens. 3) Leave it unanswered; the check passes and the fight opens over the question by itself. 4) Lose the fight: the end screen shows. 5a) Press the phone's Back: instead of leaving the Tower, the player gets the old floor screen on a loader that never ends, and must press Back again. 5b) Or tap the same-hero 'Climb again': the new climb opens with the dead climb's floor screen still under it, so Back from the floor shows a second floor screen before it leaves. By reading the code, the first depths of a Green Descent have the same path: their ambush banner starts the fight by itself after 1.6 s.  
  Fix proposed: Disable Leave while _checkRolling != null or _ambushUp is set. Also keep the open question's route and remove it before _fight pushes. As a safety net, make _finish replace the floor's own route (pop until ModalRoute.of(context) is current, then pushReplacement).
- **A banished card comes back: a clan's die in its pouch, and any skill at the skill seller** (both, `lib/data/tower/tower_pouch.dart:862`)  
  What happens: A clan stands at 5 or more and its die lies in the opened Level Up pouch. The player pays 4 coins to banish it. The confirm says 'Banish this card for good? It will not return this climb.' The next reroll of the same table, or a later pouch of that clan, offers the same die again. In the Tower, a skill banished on a Level Up table can also be sold by the skill seller (floors 6 to 18) as a 'fresh skill'. By reading, a skill just fused away can return there too, because that list only skips skills the hero knows now.  
  Fix proposed: Make _dieOf return null when the die is in run.banishedIds. In towerRareFreshCards and towerRareClanDiceCards, leave out view.takenIds (this also covers towerFusedSkillsOf).
- **Keen eye with Hexborn: the gamble card reads 'Wound' or 'Spill', but it will be a Hex** (both, `lib/data/tower/tower_rules4.dart:172`)  
  What happens: The hero holds Hexborn and wears Keen eye (55 marks), or has Perception 5. A Gamble pouch is opened. The card's back is named 'Wound', which means losing 20% of max health. Taken, it costs no health and gives a Hex, which with Hexborn pays an extra coin. The perk whose whole effect is to read the card names the wrong result, so the player refuses a card that is good for this build.  
  Fix proposed: Return towerHexbornOutcome(run, outcome) from towerGambleOutcomeShown, and use the converted outcome in towerGambleHintOf and in the card band.
- **Twin gamble: the second piece replaces the one the player just chose to equip** (both, `lib/data/tower/tower_hero.dart:521`)  
  What happens: The player takes a gamble card that is a Twin and both other cards are gear for the same slot. The game asks Equip or Discard for the first piece only. The player taps Equip, and the hero ends up wearing the second piece, with no question asked. The same rule removes a Phoenix Sigil (25 coins, saves the hero once a fight): any head piece with 1 armour, such as warden_signet, takes its place through a Twin.  
  Fix proposed: Queue the Twin's second gear as its own pendingGear question. At least, never let it replace a piece in the slot the player has just equipped, nor a piece bought as worn (amount 1).
- **Brimming (Overflow) ignores the potion won by a passed skill check** (tower, `lib/data/tower/tower_events.dart:2198`)  
  What happens: The hero holds Brimming: 'A potion drunk for want of room heals far more, and pays in coin.' With a full bag he passes a floor's check. The potion he wins is drunk because there is no room, but it heals the normal amount and pays no coin.  
  Fix proposed: In that branch heal towerOverflowHealOf(next, 1) and add towerOverflowCoinsOf(next, 1) to coins and coinsEarned.
- **A floor skipped, then reached by a fall: 'You have been here', and its loot and coins are lost** (tower, `lib/data/tower/tower_run.dart:1856`)  
  What happens: The player beats the rival on floor 6 in time and skips floor 7, which is a loot floor, landing on 8. He takes the skill-test door, fails it and falls to 6 or 7. He now fights floor 7 for the first time. The screen says 'You have been here: this floor pays nothing', and the win gives no loot table and no coins. A shortcut followed by a failed check has the same result.  
  Fix proposed: For a floor still in skippedFloors, pay its coins and loot on the win (its XP was already paid on landing). If the loss is wanted, use another line, such as 'You skipped this floor: its reward is gone'.
- **The Phoenix Sigil saves the hero at 1 HP, then the ice shatter of that same blow kills them** (tower, `lib/screens/fight/fight_enemy_turn.dart:860`)  
  What happens: On floors 21 to 29 the hero buys the Phoenix Sigil (25 coins: "A blow that would fell you leaves you standing, once"). On a snow floor, in a pack with a Drowned Pilgrim, the pilgrim's Frigid Grip freezes the hero at once (2 Chill, and snow needs only 2). The next foe lands a lethal physical blow. The Sigil fires and leaves 1 HP, then the shatter adds 50% of the blow and the hero dies. The climb is lost with the Sigil already used up.  
  Fix proposed: Work out the shatter or storm bonus before the second-wind check and add it to damageTaken. Or clamp stacked.bonus to currentHealth - 1 when secondWind fired on this blow. Do the same in the simulator.
- **Kindler: a foe burnt down by the round's leftover fire counts one round too many, so a Rival beaten in 3 rounds is "Too slow"** (tower, `lib/screens/fight/fight_rounds.dart:1215`)  
  What happens: A cleric takes the Rival door ("Win within 3 rounds"). They play 3 rounds, and what is left of the Watchfire kills the rival as round 3 closes, before any die of round 4 is thrown. The fight is recorded as 4 rounds, so the game says the rival got away and the floor skip is lost.  
  Fix proposed: Run _burnWatchfire, and its win check, at the end of _takeEnemyTurn before the round number goes up. Or report the previous round number when the fight ends on fireWon.

### Low

- **A kill made in the fight itself can turn a plain floor into an unannounced rival floor, and a fast win skips the next floor** (tower, `lib/data/tower/tower_run.dart:1827`)  
  What happens: The player has no grudge yet and has slain a foe 9 times over all climbs. They meet it on a floor where the seed draws a rival that is hidden for lack of a reason. No rival is shown before the fight. They win within 3 rounds: the kill count reaches 10, the game now says they outran a rival and jumps them two floors up. The skipped floor's coins and any loot are lost, with no warning and no choice.  
  Fix proposed: Work out towerRivalResultOf on the run as it stood before towerNoteSlain, and have towerAfterEvent skip a rival that has no saved rival result for that floor (it already returns next in that case). Moving the towerNoteSlain call below the rival line is enough.
- **A Hex already paid for applies again when a failed check drops the hero back to the hexed floor** (tower, `lib/data/tower/tower_rules4.dart:440`)  
  What happens: The player takes the Courtier's Bargain after floor F ('a Hex on the next floor: its foes grow stronger'), or a Hexborn gamble hex, and beats the hexed floor F+1. On floor F+2 or F+3 they fail a skill check and fall back to F+1. That floor is fought a second time with its foes 15% stronger again, though the price was one floor and a floor met again pays nothing.  
  Fix proposed: In towerHexedOf, require run.floor > run.crest (a floor met for the first time) for a Tower climb.
- **App closed on the victory screen: the end screen hides the first-win bonus and always says a Heat has just opened** (both, `lib/screens/tower/tower_start_screen.dart:215`)  
  What happens: The player beats the last floor and closes the app before leaving the fight's victory screen. On reopening the Tower, the end screen appears. For a first win it shows 76 marks banked with no first-win line, although 106 were banked. For a player who had already won at Heat 3, a plain win says "Embers is open" as if it were new.  
  Fix proposed: In _load, read the progress before endRun and keep heatWon and firstWinBonusOf(ended) in TowerState. Pass them to TowerEndScreen at tower_start_screen.dart:215.
- **Leaving the climb at the floor-10 table after beating the boss does not open Embers** (tower, `lib/data/tower/tower_progress.dart:458`)  
  What happens: A player beats the floor-10 boss for the first time. With its cards or pouches still on the table, they use Leave, or go back and start a new climb with Yes. Floor 10 counts as cleared and its marks are paid, but Embers stays closed. The next climb also still holds the oaths back until floor 10.  
  Fix proposed: Test the boss beaten rather than the floor above reached: `run.heightCleared >= towerEarlyEmbersFloor` for embersOpen. Give the late oaths and the first Legate the same recorded fact instead of bestFloor > 10.
- **Purse's pedlar is never offered on a landing where a merchant sits by the fire** (tower, `lib/screens/tower/tower_floor_screen.dart:371`)  
  What happens: Wear Purse ("buy a potion on any landing") and arrive on a landing with a chance merchant, for example the Stranger, who sells no potions. Trade or not, then use the flag to fight. The pedlar's question never comes on that landing, though there are coins and room in the bag.  
  Fix proposed: In _foeBanner's onEnter for a merchant, compute left = towerLeaveStore(run). If towerLandingStepOf(left, data) is not fight, setRun(left) and let the landing play that step; otherwise fight.
- **A Hex for 'the next floor' strikes the same floor again after a fall** (tower, `lib/data/tower/tower_rules4.dart:456`)  
  What happens: The player turns a gamble card on floor 8 and gets a Hex ('the next floor's foes will be tougher'). They fight floor 9 with foes 15% stronger and win. Floor 9's check fails and they fall to floor 7. When they climb back to floor 9, which now pays nothing, its foes are hexed a second time. The Courtier of the Reeds' promise ('a Hex on the next floor') behaves the same way.  
  Fix proposed: In towerHexedOf, require run.floor > run.crest, so a floor already won is no longer hexed. towerFloorOf, the tag and the arrival panel all read this function.
- **Green Descent: a seed planted at depth 22 or 23 never pays, though the text promises something later** (descent, `lib/data/tower/descent_stops.dart:361`)  
  What happens: At an event on depth 22 or 23 the player gets the seed. 'Plant it here' answers 'You press it into a crack. Later, something is there.' The gift of 15 coins comes 3 depths below, at depth 25 or 26, but the Descent ends at depth 24. Keeping it would have given an antidote; planting gives nothing.  
  Fix proposed: Draw another event when node.depth + descentSeedDepths > descentDepths, or pay the coins at the last depth reached (min(depth + 3, descentDepths)). At depth 21 the gift arrives on the final guardian's depth with nothing left to buy, so ideally stop dealing the seed from about depth 20.
- **The Descent's death line names wardens, bosses and the Crown at ordinary depths, and never at its guardians** (descent, `lib/data/tower/tower_death_line.dart:62`)  
  What happens: Die to a jaguar on an ordinary node at depth 10 or 20: the death moment says "The Crown asked you to leave. Firmly." or "What stood between you and the top had the last word." At depth 5 or 15: "The warden did what wardens do." Die to the Bone Keeper (12) or the Waking Finger (18): a generic line or "The Middle Halls keep their guests." Die to the Gardener (24): possibly "So close to the Crown you could smell the draught."  
  Fix proposed: Pass the mode into towerDeathGroupsOf. For a descent, take the guardian's kind from the depth (the helper above) and leave out the 'early', 'mid', 'top' and 'boss' groups, whose words are the Tower's, until Narrative writes the Descent's own.
- **"Another branch" often has no branch: the hero skips the node for free while the text says the path changed** (descent, `lib/data/tower/descent_stops.dart:355`, disputed)  
  What happens: At a Lost path ("Go on") or Rope bridge ("Take another branch") node whose node above has only this one way down, the choice should put the hero on another node of the same depth. Instead they move down a depth with no fight and no cost, while the screen says "You come out on a branch you did not mean to take" or "You turn back to a different way down". The other choice costs 5% health (Lost path) or risks 15% (bridge), so this one is strictly better there.  
  Fix proposed: When the parent has one way down, either offer the other nodes of the depth (the saved path must then still pass descentPathValid), or do not draw these two events there. At the least, record a separate code with its own result line.
- **A seed planted at depth 22 or 23 never pays** (descent, `lib/data/tower/descent_stops.dart:257`)  
  What happens: The event "A seed falls" at depth 22 or 23: choose "Plant it here". The result promises "Later, something is there." The 15 coins are paid three depths below, at depth 25 or 26, but the run ends at 24. The hero gets nothing and gave up the antidote of "Keep it".  
  Fix proposed: Pay at min(depth + descentSeedDepths, descentDepths), or do not draw the seed event below depth 21. Coins gained on reaching depth 24 buy little, because no stop follows the heart, so not drawing the event is the better fix.
- **Smith a face: Strike or Guard ranks raise the number of hones a face can take** (both, `lib/data/tower/tower_coin_sink.dart:109`)  
  What happens: A hero with two ranks of Strike reaches a store that smiths faces (floor 21 and up) with an Attack face whose own number is 1. The rule allows one hone on it; the store offers up to three. In the other direction, the 'from 3 to 4' it shows is not what the fight rolls, because the ranks do not reach the fight (first finding).  
  Fix proposed: Take the face's own number from data.facesOf(dieId)[i]['value'] for maxHonesFor (pass TowerData in), and keep the displayed value for the words only.
- **When FAST stops because the hero is hurt, a climb with automatic first roll waits on 'Rolling...' with the die never rolled** (both, `lib/screens/fight/fight_fast_rounds.dart:105`)  
  What happens: The 'automatic first roll' setting was on as the climb began, and the FAST pill is on in an ordinary fight. A foe's blow takes the hero to half health or under. The red banner says the fast rounds stopped, and the new round opens with 'Your dice roll themselves; keep or reroll.' and a button reading 'Rolling...'. Nothing rolls. The fight waits until the player guesses that the 'Rolling...' button can be tapped. The same happens when FAST is turned off after the round has opened and before its roll.  
  Fix proposed: At the end of _runFast, once _fastRunning is false, call _armAutoFirstRoll(). It already guards on the round, the foes' turn, a roll under way and _rollCount != 0.
- **FAST quietly stops playing after 600 loop steps, which waiting uses up: about 36 s with the log open, or a long fight** (both, `lib/screens/fight/fight_fast_rounds.dart:67`)  
  What happens: With FAST on, open the battle log (its button stays live during fast rounds) and read it for more than about 36 seconds, then close it. The pill still says FAST ON, but the round no longer plays and shows no banner. The player has to roll and confirm by hand until the next round starts FAST again. A long fight against several foes can use the steps up the same way.  
  Fix proposed: Count only the steps that act (a roll or a confirm), or reset safety each time _roundsStarted changes and while the screen is covered.
- **A foe's Chill cuts its hit by one stack less than shown, so 1 Chill never weakens anything** (both, `lib/screens/fight/fight_enemy_turn.dart:484`)  
  What happens: A Drawer puts 1 Chill on a boss or a foe with phases (Rime's held Chill does not apply to them), or a hero of another calling chills any foe. The Chill mark's text says '1/N chill: its hits do -10%', and the hero's '-N' and armour chip already show the reduced blow. On the foe's turn the Chill first falls by 1, then the blow is computed, so it lands at full strength. With 2 Chill the screen says -20% and the blow is cut 10%. The hero has the same problem the other way round: 1 Chill from a foe is gone before the hero can strike.  
  Fix proposed: Either let the Chill fall after the fighter has acted (this changes balance, so re-run the simulator), or keep the rule and make the preview and the Chill text use the stacks left after the coming decay.
- **Ranking up a ward that deals no damage makes it a 1-damage strike, which spends the Carver's full Fury** (both, `lib/combat/combat_engine.dart:853`)  
  What happens: A Carver has Thornwall on the die (offered in the Tower; block 2, no damage) and takes a rank-up card for it. With Fury full, they confirm the Thornwall face to defend. The ward now 'strikes' for 1 or 2 damage, so the whole Fury bar goes on it as the Heavy Blow, for a few damage in total. The same face does not carve Fury when it lands, because the game treats it as a non-strike there. The rank also raises neither the block nor the poison, so it gives almost nothing. Other callings' no-damage skills (Frost Margin, Lantern Ward, Tidal Wash, Channel, Prayer) gain the same small hit.  
  Fix proposed: In applySkillTier, leave damageMultiplier at 0 when it starts at 0, and let the rank raise blockAmount (or manaGain or the ward's bite) so it is worth taking. In _applyHeroCore, spend full Fury only on a face that carverFaceStrikes accepts.
- **The Inker's Low Blow replaces a stronger Weaken with its own 10%** (tower, `lib/screens/fight/fight_dice_rules.dart:950`)  
  What happens: Inker, floor 10 or higher. In round 1 he confirms Backstab, which Weakens the foe 20% for 2 turns. In round 2, with the Edge full, he confirms a plain Slash on the same foe. Low Blow overwrites the turn still running with 10%, so the foe hits harder than if the starter did not exist. Deadeye Thrust, Marked Deck and Dust Devil (25%) lose more.  
  Fix proposed: Lay Low Blow only when the foe has no Weaken of equal or greater strength, or keep the larger magnitude and the longer duration. The Tracker's Hobble (pitchSlow, 15%) uses the same call and should follow the same rule.
- **The Spare die's block is lost when the fight opens on an ambush** (tower, `lib/screens/fight/fight_rounds.dart:1355`)  
  What happens: A climb holding the Spare die card enters an ambush fight. After the foes' first strike the spare die rolls and lands a Guard. The log announces the block, but the hero gets none of it in the round that follows. In a fight without an ambush the same roll does count.  
  Fix proposed: Clear _spellBlock before _spareDieOpens is called in _startPartyRound, or call _spareDieOpens after the reset. This one is just outside the callings theme.
- **A first win taken at Embers pays 20 marks instead of 30, and the 30 can never be earned afterwards** (tower, `lib/data/tower/tower_coins.dart:541`)  
  What happens: A player beats the floor-10 boss, which opens Embers before any win. On the next climb the Heat step appears with Embers already selected (it preselects the highest open Heat). They keep it and win the Tower for the first time. They get 20 bonus marks, less than for a first win on the plain climb. A later plain win pays no bonus.  
  Fix proposed: Pay towerFirstWinMarks when heatWon < 0 (the first win ever), plus towerFirstHeatWinMarks when that win is at Heat 1 or more.
- **A win whose app closed before its end screen loses the first-win bonus line and always announces a new Heat** (both, `lib/screens/tower/tower_start_screen.dart:215`)  
  What happens: The player wins floor 30 and the app is closed or killed on the fight's victory screen. On reopening the Tower, the end screen shows the win, but its 'banked' line leaves out the 20 or 30 first-win marks that were in fact banked. It also says '{next Heat} is open' even if that Heat was opened long ago.  
  Fix proposed: In TowerController._load, read the progress before endRun, keep its heatWon and firstWinBonusOf(ended) in TowerState, and pass them to TowerEndScreen.
- **Smoke says 'one affix more' on wardens and bosses, but adds two everywhere except floor 10** (both, `lib/l10n/app_strings.dart:4460`)  
  What happens: A player choosing Smoke (Heat 2) reads 'Wardens and bosses carry one affix more.' In the climb the wardens and the bosses of floors 20 and 30 carry two more. Only the floor-10 boss carries one more. The player accepts a harder rule than the one shown. If the corrected rule texts waiting to ship already cover this line, drop this finding.  
  Fix proposed: Reword tower_heat_smoke_line in both languages: 'Wardens and bosses carry two affixes more (the floor-10 boss, one).'
- **The Leave question opened during a check's roll is covered by the fight, and confirming it afterwards ends the climb as it was before the win** (tower, `lib/screens/tower/tower_floor_screen.dart:606`)  
  What happens: On a setback's check tap 'Face it', then tap the Leave icon in the top bar while the d20 is still rolling or its result is held (about one to three seconds). The 'Leave the climb?' question opens. If the check passes and a fight comes next, the fight opens on top of the question by itself. Win the fight: the floor returns with the old question still up. Tapping Leave now ends the climb from the state before the fight, so the floor just won is not counted as cleared.  
  Fix proposed: Disable Leave while _checkRolling or _ambushUp is set, and in _leave read the current run from towerProvider after the dialog answers instead of using the captured one.
- **Rival door says "Win to land on floor N" and hides that the win must come within 3 rounds** (tower, `lib/l10n/app_strings.dart:3629`)  
  What happens: At a fork, a Rival door reads "Win to land on floor 6." / "Gagnez et montez à l'étage 6." The player takes it, which cannot be undone, wins in 5 rounds and does not skip the floor. The 3-round limit is told only on the event card shown after the door is taken.  
  Fix proposed: "Win within {n} rounds to land on floor {to}." / "Gagnez en {n} tours au plus et montez à l'étage {to}.", with {n} = towerRivalRounds.
- **Wavering tip says "under a quarter of its health", but Charisma raises the line up to 40%** (tower, `lib/l10n/app_strings.dart:14477`)  
  What happens: A Tower hero with 5 Charisma fights an ordinary foe. At 38% health the foe already shows Wavering and may flee, and the tip says "Under a quarter of its health: it may flee each round." / "Sous le quart de sa santé". Nothing in the tip tells the player that this comes from Charisma.  
  Fix proposed: Fill the real share: "Under {n}% of its health: it may flee each round." / "Sous {n} % de sa santé", with {n} = waverShareOf(towerPresence).
- **Drawer: the Chill and Frozen tips say the chill fades and a physical blow breaks the ice; in the Drawer's fights neither happens** (both, `lib/l10n/app_strings.dart:11274`)  
  What happens: As a Drawer (every one plays Rime), put 2 Chill on an ordinary foe and tap the icon: "the chill fades a little each turn" / "le froid s'atténue à chaque tour". It never fades. What clears it is a blot (ink poured past the top), which the tip does not say. Freeze it: "A physical blow shatters the ice" (frozen_tip, l.11286), but the Drawer's own blow leaves it Frozen. The tips push the player to rush the freeze and to avoid hitting a frozen foe.  
  Fix proposed: Give the Drawer its own copy of the two tips: the chill holds on ordinary foes (a boss's fades), a blot or Fire melts it, and a physical blow on a Frozen foe is a critical and the ice holds.
- **The Tracker's next-face tile and scatter warning ignore a Curse and a Silence, so a cursed Guard scatters 5 Aim without a warning** (tower, `lib/screens/fight/fight_rounds.dart:122`)  
  What happens: From floor 11, a catacomb ghoul or bone sexton curses the ranger's Guard face for the rest of the fight. At 5 Aim, the Trail's next face is that Guard. The next-face tile shows a plain Guard and the Aim bar gives no scatter warning. The player rerolls; the face lands as an Attack with Pain and the Aim drops from 5 to 0 (or to 2 with Patience). The reverse happens under a Silence: a next face that is a skill face of its own warns of a scatter, but it lands blank and is safe.  
  Fix proposed: Build the coming face with _landedFace(hero, faceFromJson(faces[index], index)) and use it for both the tile and the scatter test, as _nudgePreview already does.
- **An Echo face feeds the meter for the type printed on it, not for what it plays** (tower, `lib/screens/fight/fight_rounds.dart:434`)  
  What happens: The Tower's die cards can offer the gambler die (Echo Attack) and the chorus die (Echo Attack, Guard, Heal and Skill) to any calling, and the arcane die (Echo Attack) to the mage. Last round the rogue played a Guard; this round the gambler's Echo Attack lands. The bar takes 1 Edge for a strike, then the die plays last round's Guard and nothing is struck. With the chorus die it is reversed: Echo Guard copies last round's Attack, the hero strikes, and no Edge, Fury or Aim is carved. A ranger at 5 Aim loses all of it on an Echo Attack that will only block.  
  Fix proposed: Feed the meters from the face as it will be played: for the player, resolve the Echo (as _playedFaces does) before calling the calling hooks.
- **The hero gets only part of a sky or anomaly percentage: it reaches the base damage, not the die's number or the skill's own damage, while foes get all of it** (both, `lib/screens/fight/fight_queries.dart:223`)  
  What happens: Early climb, base damage 4, an Attack face of 6. Sinking Ground says 'Your side: damage -20%': the strike goes from 10 to 9 (-10%). Tailwind or Sunburst says 'Your side: damage +10%': the strike stays at 10, so the boon does nothing at all. When the same anomaly falls on the enemy, its whole blow is scaled by the announced percentage, and so are the hero's own spells. The promise is therefore only kept on one side.  
  Fix proposed: Apply the ground factor to the resolved strike instead of the base, in the fight and in the simulator together (sim_fight_party_turn.dart:599). A re-sweep of the balance would be needed.
- **The omen says 'You cannot tell whom it will favour', but tapping the anomaly's chip names the side** (both, `lib/screens/fight/fight_ground.dart:711`)  
  What happens: Any one-sided anomaly (thunderstorm on a storm floor, earth break, sinking ground) in the round before it breaks, with a hero of low Perception; all five callings start at 1 or 2 and need 5 plus the sky's penalty. The toast and the log say 'You cannot tell whom it will favour', and the chip keeps a neutral colour to hide it. Tapping that chip opens its text: 'Your side: -12% health each round (one at a time)'. The hidden information, and the value of Perception here, are given away.  
  Fix proposed: While the phase is omen and _readsTheOmen is false, leave out the side lines, or replace the side's name with the 'anomaly_for_unknown' sentence.
- **In the Green Descent the storms fall on ordinary depths 5, 10, 15 and 20 and never on a guardian** (descent, `lib/data/tower/tower_weather.dart:154`)  
  What happens: In a Descent with rain or dust, depths 5, 10, 15 and 20 (ordinary nodes) are the ones that carry the certain thunderstorm or sandstorm and the red storm tag. The guardians at 6, 12, 18 and 24 only get plain weather, and the snowstorm (floors 25 and 30) can never happen. The rule was written so that a Warden's or Boss's floor storms.  
  Fix proposed: Pass the climb's guardian depths to the sky functions for a Descent run and storm on those (for example 6 and 12 for rain, 18 for dust, 24 for the snowstorm), kept behind a new rules number so running climbs do not change.
- **Placing a new skill in a Descent switches the background to a Tower room, a warden's or boss's one at depths 5, 10, 15 and 20** (descent, `lib/screens/tower/tower_floor_screen.dart:761`)  
  What happens: Take a new skill card in a Green Descent, then pick the way down. The 'place this skill on a face' step shows a Tower stair or hall, and at depths 5, 10, 15 and 20 the Tower's warden or boss room. The next screen goes back to the jungle. Reopening the app on a saved descent also shows, while the data loads, the Tower's 30-floor rail with the Tower's best floor.  
  Fix proposed: Pass `descent: run.isDescent` in both places, and show DescentMiniMap (or nothing) in place of TowerLadder in the skeleton of a descent.
- **The smiths work on a numbered face as if no skill sat on it: the Deaf Smith's price can cost nothing, and a paid recut can land under a skill without a word** (both, `lib/data/tower/tower_bargains.dart:59`)  
  What happens: A new skill placed on an Attack or Guard face replaces that action. When the Deaf Smith's bargain comes, 'your weakest face loses' often falls on that covered face, so the price costs next to nothing. More rarely the 'best Attack face' that gains is the covered one, and the hero loses a real face for a hidden gain. At the paid smith, the Stranger's blood price and the true cut, the face list says 'Attack 1' for a face that actually plays Power Strike, so the player can spend coins or max health on it for little or nothing.  
  Fix proposed: Skip faces holding a skill in towerSmithDealFacesOf. In towerSmithFacesOf add the skill the face holds, so the menu can name it or disable the face.
- **With Purse worn, the pedlar's question opens over the check's d20 and hides the roll and its verdict** (tower, `lib/screens/tower/tower_floor_screen.dart:312`)  
  What happens: The hero wears the Purse perk, has 4 coins or more and room in the bag. On a setback's landing, tap Face it. A tenth of a second later 'Buy a potion for 4 coins?' covers the middle of the screen, where the die is rolling. The roll, PASSED/FAILED and the pop-in's end all play behind the question, and the pop-in closes by itself after about 3 s. A player who takes that long to answer never sees the roll they were waiting for.  
  Fix proposed: In _maybePedlar, return before setting _pedlarFloor when _checkRolling != null (and when _arrivalUp or _ambushUp is set). The rebuild when the pop-in closes then asks the question in its turn.
- **After a fall, the map scrap announces merchants and Bargains that will not open** (tower, `lib/data/tower/tower_events.dart:1109`)  
  What happens: The player buys the Stranger's map scrap, then fails a check and falls. The scrap now lists the floors he climbs again and still marks a merchant or a Bargain on them. He wins the floor and nothing opens, so he may keep coins for a stall that never comes.  
  Fix proposed: In towerMapEventKindAt return null for the store when floor <= run.crest.
- **Purse's pedlar does not come back on landings climbed again after a fall** (tower, `lib/data/tower/tower_one_choice.dart:85`)  
  What happens: The hero wears Purse ('buy a potion on any landing'). He says no to the pedlar on floors 7, 8 and 9, fails a check on 9 and falls to 7. Hurt and with coins in hand, he fights those floors again, and the pedlar is never offered on any of them.  
  Fix proposed: When a setback fall lands (towerAfterEvent, test failed), remove from pedlarAsked every floor from the landing up.
- **A Level Up earned by talking past floor 29 is never given** (tower, `lib/data/tower/tower_events.dart:2063`)  
  What happens: The hero talks past the guardian of floor 29, and that floor's XP completes a level. He lands on floor 30 with the Level Up waiting. Its card table is only dealt after the next floor won, which is the last one, so he fights the final boss without the card and the climb ends with it unclaimed. Nothing tells him. By reading, a rival or shortcut that skips to floor 30 by XP from floor 29 hits the same gap for the rival.  
  Fix proposed: When a landing is the top floor and Level Ups are pending, deal their tables on the landing, as a shortcut's landing already does.
- **A death by Burn is not treated as a status death: wrong cause, no status hint, no matching death line** (both, `lib/combat/fight_recap.dart:37`)  
  What happens: A fire foe sets the hero burning and the Burn tick kills them as the next round opens. The end screen's recap does not class it as a status death, so "A status wore you down. Cleanse it, or strike first." is never the fallback hint. It reads as a plain, attrition or boss death, and the death line falls to the generic group.  
  Fix proposed: Make isStatus true for 'poison' and 'burn', and let towerDeathGroupsOf map tick 'burn' to the 'fire' group.
- **A Pack Leader that dies on its own turn still makes the rest of the pack hit 25% harder that turn** (both, `lib/screens/fight/fight_enemy_turn.dart:367`)  
  What happens: In a pack with a Pack Leader ("While it stands, the rest of the pack hits harder. Kill it first."), the hero leaves the leader with a lethal Burn or Poison. The leader is the first foe, so it acts first and dies to the tick. The other foes then still strike with its +25%, although it is already dead on screen.  
  Fix proposed: Read whether the leader stands just before each foe's blow instead of once per turn, in the fight and in the simulator.
- **The status a ward lays on its attacker loses one of its two turns at once (Frost Margin, Thornwall)** (both, `lib/screens/fight/fight_enemy_turn.dart:756`)  
  What happens: The Drawer plays Frost Margin (Weaken 25% for 2 turns on whoever strikes it), or the Carver plays Thornwall (Poison for 2 turns). The foe strikes the ward. Its Weaken covers only one later blow, and Thornwall's poison ticks only once. The same 2-turn status laid by an ordinary skill covers two foe turns.  
  Fix proposed: Apply wardBite after the foe's end-of-turn tickStatusEffects, as the guard signs do.

## What the players met

### beginner

- **A code name shows on the Descent boss page** (high, already-planned; Green Descent, depth 12, the page before the boss)  
  Under 'FLOOR 12 · BOSS' the page prints 'tower_boss_line_12'. The panel in front of it says 'FLOOR 10 · BOSS: He holds the gatehouse in the name of a pact sealed in blood', which is the Tower's floor 10 boss, not the Bone Terrace's Keeper. In the code only lines 10, 20 and 30 exist, so other Descent bosses may show the same; I only saw depth 12.  
  Proposed: Hide this box in the Descent until its bosses have a line of their own; the foe already has one ('It keeps a shelf of Titan bone...') that could be used.
- **Stunned round after round, and the game never says the word** (high, partly; Tower, floor 6, ordinary fight (Frenzied Sentinel of the Choir), Carver)  
  I was stunned in two rounds in a row and again later: I acted in about 4 of 8 rounds. Roll and the potion were grey while the foe kept hitting, from 28 health to 5, then I died during a stun. The screen says 'Nobody can act this round.' although the foe acts.  
  Proposed: Never stun the hero two rounds in a row, and write 'You are stunned: you lose this round.'
- **The purse takes 10% of your health in silence** (high, true; Reward cards after a fight (seen in the Green Descent, depth 7, '4 coins' PURSE))  
  Taking the purse dropped me from 71 to 63 health of 82. The card shows only four coins, and the confirm page says '+1 coin'. I repeated it: same drop at Confirm. The code has a large purse with a 10% health catch, but I found no text for it on screen.  
  Proposed: Write '-8 health' in red on the purse card and on the confirm page, next to the coins.
- **Floor 1 does not say what to do** (high, already-planned; Tower, first climb, floor 1)  
  With a single die there is no Fight button and no hint. The hero walks in and sits down. The line 'Tap again to fight' appears only after the first tap on the foe's banner.  
  Proposed: Show the existing line ('Next: Slum Thug / Tap to fight') on arrival at floor 1. May already be covered by the newcomer fixes waiting to ship.
- **The arrow that looks like 'go on' ends the climb** (medium, true; Top bar of every floor page, both modes)  
  The small arrow at the top right points forward, but opens 'Leave the Tower? The climb ends and earns its marks.' with a red Leave button.  
  Proposed: Replace the arrow with a door icon.
- **With no ink, a Drawer's line costs health without saying so** (high, true; Fight, Drawer, list of lines, ink 0/5)  
  Frost Flick looked available with one dot. I cast it: health went from 21 to 15 and the foe took 0 damage.  
  Proposed: When ink is short, write 'costs 6 health' in red on that row.
- **My first purchase starves the Drawer** (medium, true; Marks shop, then the 'Fight with ...' list, Drawer)  
  The Flame Die has no mana face, yet it is listed first and in red. With it my ink stayed at 0/5 for most of the boss fight. Neither the shop nor the list says so.  
  Proposed: Keep the calling's own die first in the list when the other die has no mana face, and add 'no ink on this die'.
- **The second foe vanishes at full health** (medium, true; Fights with two foes: Descent depth 7 (Crow Expeditions) and Tower floor 8 (Street Bandit and Slum Thug))  
  When the first foe fell, the second went from 42/42 to 0/42 within the same round and I won. On floor 8 the Slum Thug, at 41/41, was gone after I rolled a mana face. In the code it runs away when its leader falls; I saw no word of it on the fight page (I did not open the log). Its figure stays standing.  
  Proposed: Print 'flees' over the foe when it runs, and remove its figure.
- **Two 'Pack Leaders', and each says 'Kill it first'** (medium, true; Tower floor 8, page before the fight, two foes)  
  Both foes are named Pack Leader and carry the same text: 'While it stands, the rest of the pack hits harder. Kill it first.'  
  Proposed: Give Pack Leader to one foe only in a group.
- **FAST stays on and starts the next fight for you** (medium, partly; Fight page, from the third fight, Tower)  
  I turned FAST on for one easy fight. The next fight, an Elite, started playing itself.  
  Proposed: Turn FAST off at the start of every Elite, Warden and boss.
- **Shoulder In spends Fury for nothing** (medium, true; Fight, Carver, floor 2 onward)  
  The button is lit and takes 2 Fury, but it adds a quarter of the armour. With 2 armour it added 0: the preview stayed at 5 and so did the hit.  
  Proposed: Grey the button while its bonus is 0.
- **New abilities arrive without a word** (medium, true; Fight page: Drawer (Frost Flick, Held Breath, Ruled Line, Margin, Brittle Page), Carver (Shoulder In, Brace))  
  New lines and buttons were simply there in a later fight.  
  Proposed: Mark a new line with the same 'NEW' tag the die page already uses, until it is first tapped.
- **The Trial door does not match what follows** (medium, partly; Tower, three doors, Trial (floor 4))  
  The door says a pass gives 'a finer chest above'. The test page says 'hold on and take a potion' (my bag was full at 5) and 'Forced: this one you cannot refuse', though I chose it. An Elite fight comes first, not announced. The intro card says 'SUDDEN EVENT / Setback' before I have rolled.  
  Proposed: Use the door's wording on the test page, and skip the 'SUDDEN EVENT' card when the player came through a door.
- **The Stair door asks the same question twice** (low, true; Tower floor 8, three doors, Stair)  
  I chose Stair ('Win to land on floor 10') and pressed 'Go through'. Then came a 'SUDDEN EVENT' card, then a page asking 'Take the stair' or 'Take the door'. Only this second page says 'The whole pack fights as Elites' and 'Lose: The climb ends here'.  
  Proposed: Put 'The whole pack fights as Elites' on the door and go straight to the fight after it.
- **One bad roll replays two floors for no reward** (medium, true; Tower, failed setback on floor 4)  
  I had to fight floor 3 and the Elite of floor 4 again. The page says 'this floor pays nothing', and that Elite fight gave the same rolls and the same foe moves as before.  
  Proposed: Send the hero back for the lower floor only, not the fight already won.
- **Coming back, the big red button starts a new climb** (medium, true; Tower entry page with a climb under way)  
  'Enter' is big, red and on top and starts a new climb; 'Continue the climb' is lower down and was covered by a message. A confirm does protect the climb.  
  Proposed: While a climb is under way, swap the two buttons.
- **The way forward changes from floor to floor** (medium, true; Tower, floors 1 to 6)  
  Floors 1 to 3: tap the banner twice. Floors 4 and 5: a small 'Fight' button. Floor 6 cleared: 'Continue the climb'. 'Floor 2 cleared' has no button at all, and tapping the banner there skipped the die choice for floor 3.  
  Proposed: Show the same 'Continue the climb' button on every cleared floor.
- **The training card names one stat and gives any** (medium, true; Level up, both modes)  
  The card is titled '+1 WIS' (or CON, DEX, STR), while below it says 'Put +1 in a stat of your choice' and '+1 ?'.  
  Proposed: Title it '+1 in a stat of your choice'.
- **Stats are never explained** (medium, partly; Stats page and the stat choice)  
  Tapping a stat on the Stats page does nothing. In the choice, nothing shows until one is tapped. 'Tower setbacks 2 → 4' reads as getting worse. For a Carver, INT says 'No effect in the Tower' and is still offered.  
  Proposed: Hide a stat that has no effect for the calling, and write 'better chance in setback tests' instead of 'Tower setbacks 2 → 4'.
- **'Choose a clan' does not say what a clan gives** (medium, partly; Every level up, both modes)  
  The panel gives a motto, 'Standing 0/6' and 'STR · CON'. It asks again at each level, as if the first choice had not counted. Cards list 'Penitents +2 · Dominion -1 · Vigil +1 · Compact -1 · Mire -1'.  
  Proposed: Add one line on the clan panel saying what the next standing step gives.
- **Prices jump after the first purchase** (medium, true; Marks shop)  
  Every unlock shows 6 marks. After one purchase the others cost 10, 20, 25 or 40, with no warning, and the one bought for 6 reads '15 marks'. Nothing says what a Flame Die or a Knight's Bulwark does.  
  Proposed: Write 'first unlock: 6 marks' beside the normal price.
- **The Descent speaks of 'floors' and 'the Tower'** (low, already-planned; Green Descent, after fights and on death)  
  'Floor 7 cleared', 'Floor 7: spoils', 'You reached floor 12', 'The piece you wear is lost: the Tower has no inventory', and the death line 'The Middle Halls keep their guests' on a page titled 'Depth 12 of 24'. May be part of the Descent wording waiting to ship.  
  Proposed: Say 'depth' in these lines, and drop 'the Tower has no inventory'.
- **Resting does not say what you get back** (medium, already-planned; Green Descent, depth 11, 'A dry hollow')  
  The choices are 'Rest' and 'Train', with no numbers, and my health is not shown on the page. After resting: 'You sleep, and your strength comes back.' Only on the next page could I see I had gone from 21 to 51 of 85. The two buttons are small and tucked in the top left corner.  
  Proposed: Write '+30 health' under Rest.
- **Descent fights grow long with the same tap** (low, partly; Green Descent, depths 9 and 10)  
  The depth 9 Elite has 170 health and took 9 rounds; the ordinary depth 10 foe has 151 and took 12, because most of my rolls did about 10. I did not reroll or cast, so a good player would be quicker.  
  Proposed: Compare the health of an ordinary depth 10 foe with the depth 8 one (59) and lower it if the simulator agrees.
- **The wind-up warning gives too small a number** (low, partly; Green Descent, depth 12 boss page)  
  The page warns 'Can wind up: −22'. The recap shows 'Heavy Windup −26'.  
  Proposed: Write the highest value the blow can reach.
- **One element, two names, and a bolt that means two things** (medium, true; Fight page and weather panel)  
  Weather and weaknesses say 'Lightning', the Drawer's Sharp Stroke says 'Electricity'. The weakness mark 'bolt ×3' is the same bolt that is drawn on every Attack face.  
  Proposed: Use 'Lightning' everywhere and another drawing for the Attack face or for the weakness.
- **The same rain panel on nearly every floor** (medium, true; Tower floors 1, 2, 4, 5, 6, 8 and 9; Descent depths 8 and 10)  
  A panel explains the same rain again on arrival, once even over an event.  
  Proposed: Open it only when the weather has changed or the foe has a new trait.
- **Vica talks over the panel she arrives with** (low, true; Tower, floor 2 (fog) and floor 5 (first Warden))  
  Her balloon covers the arrival panel, and on floor 5 her frame points at an empty place.  
  Proposed: Let her speak after the panel is closed.
- **Extra confirmations and unexplained words on the rewards** (low, partly; Reward steps, both modes)  
  'Equip ...?' appears even when the slot is empty; after Take comes another Confirm page. 'Change the hand' opens 'Reroll · 3' and 'Banish · 4' without explanation. A signet ring goes on the head.  
  Proposed: Skip the 'Equip?' page when the slot is empty.
- **The hero page does not give your health** (low, partly; New climb, choice of people and calling)  
  It shows 'It unlocks: Heritage branch, Power medium: stone-mark' and 'Weapon accent · rank 4 · 300 points', but not that a Dwarf Carver starts with 33 health and an Elf Drawer with 15. After swiping, the figure's head was cut off.  
  Proposed: Show total health under 'You will play as', in place of the 'It unlocks' line.

### hurried

- **The big purse takes 10% of my max health and nothing says so** (high, true; Purse pouch, third card, Tower and Descent)  
  The large purse costs a tenth of max health. The card in the hand, the lifted card and the confirm page only say '6 coins / PURSE / x6' and '+5 coins'. Seen twice: Carver floor 10, 52/70 became 45/70; Carver depth 12, 38/87 became 29/87. A one-off test on the same saves gave the same loss for Inker and Kindler. I found no screen or string that uses this cost.  
  Proposed: Print the price on the card and on the confirm page, in red under the coins: '-9 health'. Or remove the cost.
- **The bonfire floors have no button: the way on is an unmarked flag tapped twice** (high, true; Floor 1 of a new climb, and later bonfire floors (3, 7, 17))  
  Hero, fire, flag, no text. Tapping the hall, the fire and the hero does nothing. The flag only then says 'Next: Street Bandit / Tap again to fight', and the next page still asks 'Enter Battle'. Other floors have a red 'Fight' button instead.  
  Proposed: Keep the flag's caption open from arrival, worded 'Next: Street Bandit. Tap to fight', and let the first tap start the fight.
- **Coming back, the big red button is the one that throws the climb away** (high, true; Tower door, with a climb under way)  
  'Would you like to enter?' with a red 'Enter' at the top starts a new climb; 'Continue the climb' is a black button at the bottom. After 'Enter', the red button of the warning is again 'Start a new climb', with 'Cancel' as small text. On the menu, 'Load' says 'No saved game yet' and 'The Tower' does not mention the climb.  
  Proposed: While a climb is under way, swap the two: the red top button says 'Continue, floor 4', and 'New climb' goes to the small one. In the warning, make 'Keep climbing' the red button.
- **The page before the fight repeats what I just tapped** (medium, true; 'Enter Battle' page, both modes, every fight)  
  After the flag, 'Fight' or 'Fight with ... Die', a second page shows the foe, my gear and the die I just picked, with one button, 'Enter Battle'. After a parley it is the third yes in a row: Fight, Fight, Enter Battle. With three foes the button is below the screen.  
  Proposed: Skip this page in the Tower and the Descent and go straight to the fight. The foe's details are already behind the (i) on its plate.
- **Asked to equip into an empty slot** (medium, true; After taking a piece of gear)  
  'Equip the Bone Shiv?' shows 'WORN: Empty slot' against 'NEW: ATK 1 +1'. The other answers are 'Leave them' (for one knife) and 'Change', which does not say what it changes.  
  Proposed: When the slot is empty, wear the piece at once and skip the question. Keep it for real swaps, with 'Keep what I wear' and 'Pick another card'.
- **Taking one reward takes five taps** (medium, true; Spoils of a floor, both modes)  
  Pouch, 'Take', card, 'Take', then a new page 'Keep this card, or go back and choose again' with 'Confirm'. Swiping the card up saves one tap but still leads to the confirm page.  
  Proposed: Drop the Confirm page for supplies, purse and gear: the card was already lifted and 'Take' pressed. Keep it for a skill that cannot be undone.
- **The same weather panel stops me floor after floor** (medium, true; Arrival on a floor, both modes)  
  Fog on floors 2 and 4 of the same climb; Rain at depths 6, 7 and 8, with the same picture and sentences. The weather is already written on the page under it ('Rain · Fire -30%...'). On floor 2 the dog's tip opens on top of the fog panel.  
  Proposed: Open the panel only when the weather changes or a foe has a new trait. Otherwise the small tag is enough.
- **'Choose a clan': three banners without a name, again at every level** (medium, true; Clan temple before each Level Up card, both modes)  
  Nothing says the banners can be tapped and they carry no name. The card then gives a motto, 'Standing 0/6', 'CON · PER' and a button 'Open'. It never says this decides which skill cards come next. It came back at each level up I had, even right after I swore an oath to Mire.  
  Proposed: Write the clan's name under each banner, title the page 'Whose cards do you want to see?', and let one tap on a banner deal the cards.
- **A better die never becomes the red button** (medium, partly; 'Fight with ... Die' buttons, floors 10 and 21 (Tower), depth 6 (Descent))  
  The red button is the die used last. On these saves that is still the starter: on floor 21 'Fight with Apprentice Die' shows mostly 1s, while the Tearglass Die, full of 6s, is a black button third or fourth in the list. Once I picked it by hand it did become the red one.  
  Proposed: When a die is won, ask once on its card 'Fight with it from now on?', so the red button follows.
- **The starter die has two names** (medium, true; Floor page, then the page before the fight (Inker Descent, Tracker Tower))  
  I tap 'Fight with Starter Die' and the next page says 'Equipped Die: Lucky Die, 6 faces'.  
  Proposed: Use the calling's name everywhere: 'Fight with Lucky Die'.
- **FAST disappears and does not say when it can be used** (medium, true; Fights on floor 4 (Kindler, Tower), depth 7 and the boss fights)  
  FAST stopped by itself in round 7 at 18/40 health and the button vanished. The code shows a red line for 2.6 seconds, 'Fast stopped: HP below half'; I never saw it, and after that nothing is left. Below half health at the start, or on a boss, the button is simply not there. In the floor 4 fight FAST left 8/8 mana untouched, with a healing spell in hand.  
  Proposed: Keep the pill in place, greyed, with its reason: 'FAST: above half health' or 'FAST: not on bosses'.
- **'AMBUSH!' in giant letters means 'you slipped'** (medium, partly; Failed test after floor 6)  
  The failed Wisdom test shows 'AMBUSH! 3 + 6 = 9, DC 10, FAILED'. No foe attacks: the hero falls back and must climb floor 6 again, which 'pays nothing the second time'. Before the roll the event was already titled 'Setback'.  
  Proposed: Put the result in the big word: 'YOU SLIP', with 'Back to floor 6' under it. Keep 'Ambush' for foes who strike first.
- **Empty pages between two steps** (medium, true; Event floors, and after a floor without loot)  
  (1) After floor 6 a whole page holds 'Floor 6 cleared' and one button, 'Continue the climb'. (2) Every event opens with 'SUDDEN EVENT ... Tap to continue', then a second page says the same with the choices, even when I had just picked that door.  
  Proposed: Remove both: go straight to the next floor, and open the event on its page with the choices.
- **In a parley, the red button gives up the loot** (medium, partly; Parley, floor 4)  
  'Talk · Charisma +6, 85%' is the big red button. Passing means no spoils, no card and no healing, said in the last grey italic line. 'Fight', which keeps them, is the plain button.  
  Proposed: Put the price in the Pass line: 'Pass: on to floor 5, without this floor's loot'. Give both buttons the same weight.
- **A card called '+1 CON' then asks which stat** (low, true; Level 2 cards, floor 3)  
  The card's title is '+1 CON', its text 'Put +1 in a stat of your choice', its chip '+1 ?'. Taking it opens 'CHOOSE A STAT' with eight stats and no hint of what helps a Kindler. An effect only shows after a tap ('Max mana 8 to 9').  
  Proposed: Title it '+1 to a stat', and put the calling's own stat first, already selected, so that one Confirm is enough.
- **The skill's text is cut on the page where I must confirm it** (low, already-planned; 'Your choice', Level 3 (Void Blast))  
  The big card reads 'Unfurl the shroud and unleash a wave of abso...' with free space around it. No number. The page for placing the skill does not say what it does either.  
  Proposed: Show the whole sentence on this large card.
- **The clan message covers the button I need** (low, already-planned; Bottom of the screen after a skill card, both modes)  
  'The Crows think more of you. Standing 1 to 2' is a white box exactly over 'Go down', and over the lower buttons when placing a skill.  
  Proposed: Show the message at the top, under the title.
- **Snow piles up on top of the words** (low, true; Arrival panel, floor 21, Snow)  
  White drifts are drawn across the title 'Snow', across 'Skills cut through' and across the line about dice, and they cross the die buttons under it.  
  Proposed: Let snow settle on the panel's top edge only, never on text.
- **Two cards with the same name and half their content hidden** (low, true; Supplies pouch, floors 1 and 4 and depth 7)  
  Two cards are both titled 'Flasks'. In the fan the left one shows only 'x1' and looks worse than the 'x2' beside it. Lifted, it is '1 potion, 1 antidote'.  
  Proposed: Use the content as the title: '2 potions', 'Potion + antidote'.
- **The four tabs cover 'Next loot'** (low, true; Floor page at 360 px wide, Tower, once DICE and SPELLS are there)  
  The points of the STATS and GEAR tabs fall on the chip 'Next loot: floor 7'.  
  Proposed: Move that line below the tabs, or shorten it to 'Loot: 7'.

### expert

- **One bought die beats every other, from floor 1 to 30** (high, partly; Tower and Descent, the list of 'Fight with...' dice; Marks page)  
  The Tearglass Die (a permanent unlock) has six ATK 6 faces and a rarer Guard and Heal; the Starter Die has ATK 1. Same Carver, floors 1 and 2: Strike 8 with Tearglass, 3 with Starter. Same Inker, floors 17-18: 15-17 a hit against 7-11 for most of the Starter's. Skills set on the hero also appear on it. Every late save I opened owned it, in both modes.  
  Proposed: Bring the Tearglass Strikes down from 6 to 3, so it is a real side-grade as the other two bought dice are. Nothing else to add.
- **The Elite door promises a finer chest and gives no chest** (high, true; Tower, floor 18, three doors)  
  The door says 'A finer chest and 2 more coins.' I beat the Elite (135 health) and the page only said 'Floor 18 cleared / Continue the climb': no pouch, no gear. Loot comes every third floor only (1, 4, 7... 16, 19) and the screen itself said 'Next loot: floor 19'. The code confirms a floor off that rhythm deals no loot table, Elite or not.  
  Proposed: Let a floor entered by the Elite door always deal its loot table. If that is too generous, drop 'A finer chest and' from the door on floors without loot.
- **A skill on a Guard face works at 70%, and the placing step never says so** (high, true; Level Up, 'Place your new skill')  
  The step put the thumb on my Guard face and said only 'Guard 1 is lost for the rest of the climb.' In the next fights Improvised Strike hit for 4 and my plain Strike for 6. The rule appears only in the fight, by holding the die: 'Set on a Guard face, a skill replaces the face's own action and works at 70% power. On an Attack face it never hits for less than the attack'.  
  Proposed: Write it on the line already there when a Guard face is picked: 'Guard 1 is lost. The skill works at 70% here.' (The suggested-faces work waiting to ship may move the thumb, but the rule still needs saying.)
- **The Drawer's lines take health without a word** (high, true; Drawer's fights, both modes, the Lines menu)  
  With 1 ink of 7 the menu offers Sharp Stroke (two drops) as if it could be paid. Drawing it took 6 health (39 to 33). Neither the menu nor the line's own sheet mentions it. The cause, Open Nib ('a line one drop short is paid in blood'), is behind a small icon on another row.  
  Proposed: In the menu, replace the missing drop by a red '-6 health' on that line, as 'needs 3' is already written on the ones out of reach.
- **A die card is a trap: it does not say it replaces yours, and its faces cannot be read** (high, partly; Level Up tables and the Confirm step)  
  The Tempest Die card says 'DIE, D12' over twelve tiny circles, larger on neither the lifted card nor the Confirm step. I learned afterwards, in the Dice tab, that only one die is played at a time, that it has 3 Strikes in 12, and a Mana face I could not use with no spells. A skill would also have given +1 in a stat; the die gives none.  
  Proposed: Replace 'd12' under the lifted card by one line: 'Played instead of your die: 3 Strike, 3 Guard, 2 Mend, 1 Mana, 3 skills.'
- **Potions are free, unlimited in a turn, and strongest when least expected** (medium, true; All fights; the potions pouch; early floors)  
  Drinking costs no action and has no limit a round. On floor 9 I went from 13 to 37 out of 39 in one turn with three taps. The pouch on floor 7 offered 5 potions (8 health each, more than my whole bar) against a helmet of 1 armour. At floor 30 the same potion is 7% of 114 health. No card says what a potion heals.  
  Proposed: One potion a round, and '+8 health each' under the Flasks card. If one a round proves too hard, make each heal a share of health instead.
- **A 2-coin salve makes the Shrine door pointless** (medium, partly; Tower, floor 8, three doors)  
  Side by side: Shrine 'Heal 6 health', and a Merchant whose Salve is '2 coins, heals 40% of your health' (about 16). Refusing any reward pays 2 coins, so 'Not now' is worth 40% health at the next stall. A boon costs 15.  
  Proposed: Raise the Salve to 5 coins. The boon at 15 and the bundle at 3 can stay.
- **Wardens are softer than the Elites around them** (medium, partly; Tower, floors 9, 15 and 18)  
  The arrival panel on floor 15 says 'A Warden guards the way up: a long, hard fight.' It had 83 health and died in three rounds; the Kindler ended at 96 of 96. On floor 9 a plain-floor Elite had 88 health, on floor 18 an Elite had 135. (Different callings and saves, so take the exact gap with care.)  
  Proposed: Give the floor 15 warden at least the health of an Elite of its floor (about 120).
- **The last boss of the Descent falls to a script that ignores it** (medium, partly; Green Descent, depth 24, the Gardener, Drawer)  
  Starting at 39 of 65 health, I drank three potions, then only drew the strongest line and confirmed the first roll, never rerolling and never reacting to 'Big hit! next turn'. 331 health gone in about twelve rounds; I ended at 22 health and most of what I lost was my own blood cost.  
  Proposed: Make the Gardener's announced blow worth reacting to: raise it from 16 to about 30, so that Ink Ward or a Guard is the right answer that round.
- **The Inker's +30 Gold does not exist in the Tower** (medium, true; Hero choice, the Inker's card)  
  The card's first bonus is '+30 Gold'. After floor 1 my purse held 1 coin.  
  Proposed: Remove the '+30 Gold' chip from the card in the Tower and the Descent.
- **Coins pile up in the Descent and are lost** (medium, partly; Green Descent, depths 19 to 24)  
  Purses in the late saves: 49 at depth 19, 73 at depth 22, 54 at depth 24. The end page then says 'Coins left: 54 (lost)'. The saves come from a bot, and the lost-store fix that is waiting will help some.  
  Proposed: Draw one trader on the map at depth 22 or 23, in place of a fight, so the purse has a last meaning before the boss.
- **Three confirmations that decide nothing** (medium, true; Before every fight and after every gear pick)  
  (1) After choosing 'Fight with Starter Die' a second page shows that single die, calls it 'Lucky Die', shows 'Mana 4/4, Spells: -' to an Inker with no spell, and asks 'Enter Battle'. (2) The foe banner needs two taps first. (3) A weapon taken for an empty hand opens 'Equip the Thug's Knuckle Wrap?' with 'Empty slot'.  
  Proposed: Skip the setup page in the Tower and the Descent when the die is already chosen or is the only one, and wear a piece at once when its slot is empty.
- **The full-bag potion bundle also says I lack coin** (low, true; The ordinary Trader, floor 8)  
  With 10 coins and a full bag, the 3-coin Potion bundle is red and says 'The stall wants more coin than you have.' Issue 1729 reports this for the rare merchants; the ordinary Trader does it too.  
  Proposed: Same fix as 1729, applied here: 'Your bag is full.'
- **The oath offer has no price and its die cannot be looked at** (low, partly; Floor 15, 'Swear to Mire Courts?')  
  The page offers Swear, with a die named but not shown (tapping it does nothing), or 'Not now (+2 coins)'. No rule, no cost. The clan rules waiting to ship should fill part of this.  
  Proposed: When the clan rules ship, also open the die's faces on a tap of 'Their die', as the Dice tab already does.
- **Eight stats raised at every level, none explained** (medium, true; Stats tab and Level Up tables)  
  Every skill card gives +1 in a stat and the Training card lets me pick one, but tapping LUCK on the Stats page does nothing and no page says what a point buys. The Training card is beaten by any skill whose stat I already want.  
  Proposed: Make a tap on a stat in the Stats tab show one line, for example 'Dexterity: dodge, now 14%'.
- **The Elite warning is unreadable behind the doors' page** (low, true; Tower, floor 4, above the three doors)  
  'An Elite waits on floor 4.' is written in dark red over the lit windows of the background and reads 'An Elite waits on floo...'.  
  Proposed: Put the line on the same dark plate as 'Next loot'.

### small-phone

- **The bargain story is written one word per line** (high, true; Tower floor 18, bargain 'Marche', 320x640, larger text)  
  The text sits in a very narrow column beside the portrait: about 25 lines. The choices Vendre / Garder are about a full screen lower, with no cue.  
  Proposed: On narrow screens put the portrait above and the text at full width below it, as the Descent event 'Une graine tombe' already does.
- **With several dice, fight buttons, bonfire and foe banner cover each other** (high, true; Tower floors 17 and 21, bottom of the floor page)  
  One large button per die ('Combattre avec De porte-bonheur', ...) lies over the bonfire and the hero, and the foe's banner covers the die names.  
  Proposed: When there are two dice or more, do not show the foe banner: the buttons already say what a tap does.
- **The banner promises a fight and gives three doors** (medium, true; Tower, bonfire after floor 17)  
  It says 'Prochain : Acolyte cultiste' and 'Touchez encore pour combattre'. The tap opens 'Trois portes'.  
  Proposed: When the next floor has doors, say only 'Touchez encore pour monter', without a foe's name.
- **English words in the French game** (medium, true; New-climb box, leaving a climb, placing a skill, every die face)  
  'Cancel' in two boxes, 'NEW' on the placed face, 'ATK', 'DEF', 'SKL', 'HEAL' on faces. The code confirms it: the box uses the default English label and the face words are fixed in tower_ink_tabs.dart and tower_place_skill.dart.  
  Proposed: 'Annuler' and 'NOUVEAU' (that string already exists as reward_new); on faces keep the icon and remove the word.
- **The four hero tabs hide titles** (medium, partly; 'Choisissez un clan' in both modes, card choices and events, 320 and 360)  
  The STATS / EQUIP. / DES / SORTS banners hang over the title, so it reads 'Choisissez ... n'.  
  Proposed: Hide the four tabs on steps where I must choose something.
- **False reason at the ordinary merchant** (medium, true; Tower floor 21, Marchand)  
  Potions cost 5 and are red. The message says 'L'etal en demande plus que vous n'avez' while I hold 15 coins. Same family as #1729, but here on the everyday merchant.  
  Proposed: Give the real reason, for example 'Votre sac est plein', and keep red for a price I cannot pay.
- **The potion count changes from screen to screen** (medium, partly; Bag, merchant, fight, end screen)  
  The bag and merchant say 2 (2/5), the fight button says 8 (Carver) or 5 (Inker), the end screen says 5 left. Related to #1744, seen here with other callings and screens.  
  Proposed: Show one number everywhere: what I can drink in the next fight.
- **A boss's big blow has no size during the fight** (medium, partly; Tower floor 20, Hesk Morrow, as Tracker)  
  The floor page says 'Peut preparer : -18'. In the fight the sign says only 'Gros coup ! ce tour-ci'. That turn my health went from 65 to 14 with 6 armour. Other turns show just '?'.  
  Proposed: Put the expected total in the sign: 'Gros coup ! environ -50', including the tide of the fight.
- **The cost of a merge is the part that is cut** (medium, true; Tower floor 16, merge card and its confirm step, 320)  
  The line about the lost ranks stops at 'Leurs rangs sont pe...', and stays cut when confirming.  
  Proposed: Make it a short line of its own that always fits: 'Rangs perdus'.
- **The page before the fight asks again what I just chose** (medium, partly; After choosing a die and touching Combattre, both modes)  
  Another page with the foe's lore, '(ajuste au niveau 2)', 'Mana 4/4 - Sorts : -' for a Carver without spells, the same die, and the button to go in, below the screen with 2-3 foes.  
  Proposed: In the Tower and the Descent, go straight from the die to the fight.
- **The arrival panel hides part of its text without saying so** (medium, partly; Arrival on floors 1, 6, 20 and Descent depth 1)  
  Half the panel is a picture and the text is cut at 'Chaque adversaire frappe' or before the coming storm. No cue that it scrolls. The same rain text comes back on floors 1, 2, 5 and 6.  
  Proposed: Remove the picture on short screens and describe a weather only when it changes.
- **Vica's coin tip opens over the arrival panel and points at nothing** (medium, true; Tower floor 2, first climb)  
  Her tip appears while the arrival panel is still open; its gold frame surrounds an empty part of the picture.  
  Proposed: Show the tip only once the arrival panel is closed.
- **'The Tower has no inventory', yet there is a bag of set-aside gear** (medium, true; Replacing gear; EQUIP. tab)  
  The replace box says 'La piece portee est perdue : la Tour n'a pas d'inventaire'. The EQUIP. tab shows 'Sac - mis de cote' full of gear.  
  Proposed: Say what happens to this piece only ('La piece portee est perdue') and remove the sentence about the inventory.
- **The hero sheet has two rows of the same tabs** (medium, true; STATS / EQUIP. / DES / SORTS sheet, 320)  
  Under the hanging banners, a second row 'Equipement / Caracteristiques / Des / Sorts' in tiny letters and another order. Some stat labels are dark on black.  
  Proposed: Remove the inner row.
- **A spell's text is cut and touching it does nothing** (medium, partly; SORTS tab)  
  The effect stops at 'ouvre une ve...' and a tap on the row opens nothing.  
  Proposed: Let the row grow and show the whole sentence.
- **Words broken inside buttons and tabs** (medium, true; Clan choice buttons; tabs of the Marks page, 320)  
  'RETOU / R', 'OUVRI / R', and tabs 'Debloc / ages', 'Apparen / ces' cut at the edge.  
  Proposed: Shrink a label to stay on one line, and never split a single word.
- **Health number cut in half and die mostly hidden with larger text** (medium, partly; Floor page hero plate (several dice); current fight page at 360 too)  
  '61/61' and '42/48' lose their lower half under 'Votre sante'. In the fight, the die shows only its bottom edge. The fight page is being replaced: please check these two on the new one at 640 px and text 1.3.  
  Proposed: Remove the words 'Votre sante' (the red bar says it) so the number has room.
- **A 'sudden event' for the door I chose, and two things called 'Marche'** (medium, true; Tower doors, floor 18; market)  
  After I pick the market door, a pop-up announces 'EVENEMENT SOUDAIN : Marche'. It is a bargain with one dealer, while 'Le marche' is also the page with the stalls.  
  Proposed: Remove the pop-up after a door, and call the bargain 'Pacte' or 'Troc' on the door and the page.
- **Only one of the three doors is visible** (medium, true; Tower, 'Trois portes', 320)  
  The doors are stacked with large pictures; the confirm button 'Franchir' is almost two screens down.  
  Proposed: On short screens keep each door's name and gain, without its picture.
- **Names of the market's merchants fall below the screen** (medium, true; 'Le marche', floors 20 and 21, 360x640)  
  'Marchand' and 'Forgeron' are drawn at the very bottom edge, unseen, while the middle of the page is empty. In the merchant's list, the third ware 'Une faveur' is hidden with no cue.  
  Proposed: Put the names above the figures, in the empty space.
- **Snow, sand and rain cross the text** (low, partly; Arrival panel, hero sheet, end screen, fight)  
  White flakes strike through 'Vous avez peri', sand lines cross the calling buttons and the panels.  
  Proposed: Draw the weather behind panels and buttons, never over them.
- **The harder climb is chosen in advance, under two names** (low, true; New climb, difficulty step; Descent depth 1)  
  After a first win, 'Braises' is already selected. In the climb the arrival panel calls it 'Braises', the floor page 'Fievre 1'.  
  Proposed: Preselect the plain climb, and write 'Braises' in both places.
- **Three yeses to take one card** (low, partly; Level-up card, Tower)  
  'Prendre', then 'Confirmer', then 'La placer ici'.  
  Proposed: Remove 'Confirmer': placing the card is already the confirmation.
- **The first screens hide the useful half and explain too little** (low, partly; Main menu, Tower entry, calling step, first bonfire, 320)  
  The Tower card is below the fold; the Descent blurb is cut at 'carte de 24'; the calling step opens with the calling names and cards out of sight and 'Attiseur' preselected; 'Eclat d'arme - rang 4 - 300 points' is unexplained; no word says to touch the bonfire's flag.  
  Proposed: On short screens, make the figure smaller so the five callings show first, and remove the locked 'Eclat d'arme' line until it can be earned.
- **An empty 'Serments' block before any oath exists** (low, partly; Floor page, from floor 1 / depth 1 until the oath offer)  
  'SERMENTS - Sans serment' takes a full block above the foes.  
  Proposed: Hide the block until an oath is sworn.

### story-lover

- **The Gardener is not there: the last fight of the Descent is against an empty staircase** (high, true; Descente verte, depth 24, fight page (Pisteur and Dessinateur, both saves, whole fight))  
  The portrait on the page before shows him, then in the fight the boss's panel shows only stairs, and my own hero is missing too. The walking pair at the bottom of the page before shows my hero alone. The Terrasse d'os keeper and the Doigt qui s'éveille both stand there, large and superb.  
  Proposed: Show him with the drawing that already exists. 'descent_gardener' is absent from the boss lists in lib/screens/fight/fight_boss_scene.dart and fight_boss_anim.dart, and from the descent foes in lib/widgets/fight_sprites.dart, where his four fellow guardians are listed. Check it on the new fight page as well.
- **Nobody says why I climb or why I go down** (high, true; Tower door, hero choice, floor 1; Descent card on the door screen)  
  The door asks 'Voulez-vous entrer ?', the hero page says 'Qui gravit la Tour ?', floor 1 says 'Le Pied de l'escalier'. The Descent card gives only its rules: 'Pas d'escalier : une carte de 24 profondeurs, et un chemin choisi à chaque embranchement.' No sentence gives a goal, an enemy or a reason.  
  Proposed: One line under 'Voulez-vous entrer ?', in the house voice, for instance: 'Là-haut, la déchirure porte une couronne. Personne n'est redescendu dire laquelle.' On the Descent card replace the rule with a reason: 'Sous la Tour, quelque chose dort. Quelqu'un veille à ce que cela dure.' The map explains itself once opened.
- **The tear and the Shroud are spoken of as if I knew them** (high, true; Tower: floor 9 (Chandelle grise), 15 (Zélote), 20 (Morrow), 25 (Colosse), 30 (Souverain))  
  In my climbs 'la déchirure' first appears at floor 9, in the small italic text of a candle: 'Une étincelle de la lumière froide de la déchirure, attirée ... par le Linceul'. Then Morrow 'veut la déchirure fermée par l'épée', and the last boss is 'La chose derrière la déchirure, qui veut le Linceul entier'. Neither word is ever explained.  
  Proposed: Rewrite the floor 10 line, which today says little, so that it plants the word plainly: 'Il tient la loge pour ceux qui ont vu la déchirure s'ouvrir au sommet, et ne veulent pas de témoin.' Floors 20 and 30 then pay it off with no new text.
- **A climb ends in numbers: the defeated boss is never named** (high, true; 'Étage 20 vaincu' after Morrow; victory screens of floor 30 and depth 24)  
  After Hesk Morrow the page is a title and 'Reprendre l'ascension'. After the Souverain: one good sentence, then marks, floors, wardens, coins, mastery, bars. Neither the Souverain, the Jardinier, the clan I swore to nor anyone I met is mentioned. When I lose, the killer is named with a picture.  
  Proposed: On a win, use the panel that already exists for a loss ('La chute') with the boss's name and one line, for instance 'Hesk Morrow. Trente-neuf ans de guerre, et c'est vous.' To make room, drop the 'Refus 0' and 'Pièces restantes (perdues)' rows on a win.
- **'Choisissez un clan' at floor 3 reads as joining one** (high, true; The temple (first at floor 3, then at each level gained), Tower and Descent)  
  The page asks me to choose a clan before a wall of banners, with 'Estime 0/6'. I am only choosing whose cards I will see. The true choice, 'Prêter serment', comes at floor 15, and until then floors 10 to 14 say 'Sans serment'. On my first visit Vica covered the page to explain Équipement and Stats, not the clans.  
  Proposed: Rename the title 'Quel clan écoutez-vous ?'. Let Vica's line on that first visit be about it: 'Prenez leurs cartes, cela n'engage à rien. Le serment, c'est plus haut.' Move her Stats and Équipement lines to the next quiet floor.
- **Clans have two mottoes, and two names** (medium, true; Temple cards against the oath page and Marques > Clans)  
  Temple: Pacte, 'Ce que nous forgeons, nous le choisissons.' Oath page and Marques: Pacte des cendres, 'Demandé, et pourquoi'. Temple: Marais, 'Ce que le marais prend, le marais le rend.' Marques: Cours du marais, 'La courtoisie d'abord'. The Domaine has the same motto in both places. 'Cours du marais' also reads as lessons, or a river's course.  
  Proposed: Keep the temple's mottoes everywhere (they are the good ones) and delete the second set. Write 'Cour des Marais' in the singular.
- **The oath gets no reply, and its line is unclear** (medium, partly; Floor 15 (Pacte) and depth 15 (Veille), and the 'SERMENTS' row on every page after)  
  'Il commerce la cendre, mais pas vous.' can be read as 'he trades ash but you do not'. After 'Jurer' the next screen is 'Enragé / Air poussiéreux' in the Tower, or the map in the Descent. Then a wide empty box says 'SERMENTS Pacte', and touching it does nothing.  
  Proposed: Clarify the line: 'Le Pacte vend la cendre. Vous, il ne vous vendra pas.' Let the clan answer in one sentence before the page closes. Make the row 'Serment' (one, not several) and let a touch show the clan's motto and what it gives.
- **The 'gardien' who wants a word turns out to be a candle or a scavenger** (medium, true; Pourparlers, floors 4 and 9 of the Tower)  
  'Un gardien barre l'escalier. Il veut un mot, pas un coup.' The picture beside it is that floor's ordinary foe: a Charognard d'épaves at floor 4, a small white flame at floor 9. After my failed roll: 'le gardien reprend sa garde', and I fight two Chandelles grises. A green 'Marais' tag sits below without a word. 'Gardien' is also the boss of floors 5 and 25, and a foe called 'Gardien de l'Inquisition' stood at floor 2.  
  Proposed: Give the scene the name of the one who is there: '{Chandelle grise} barre l'escalier', and 'Les mots échouent : le combat a lieu.' Never offer it for foes that do not speak (candles, rats, beasts). Keep 'Gardien' for floors 5, 15 and 25.
- **The rival is a ghoul, and 'escapes' after I kill it** (medium, true; Rival door, floor 13, then the head of floor 14 (Attiseur))  
  'Une ombre grimpe devant vous', 'Un rival vous fait la course', and in gold 'Marais : vous avez pris les dons de leurs ennemis, et cela s'est su.' The foe below is a 'Goule des catacombes'. I brought it to 0 of 124, too slowly. Next floor: 'Votre rival vous échappe : pas de saut'.  
  Proposed: After a slow win write 'Votre rival est tombé, mais trop tard : pas de saut.' Draw the rival only among foes who can be sent (thug, bandit, soldier).
- **A tree that flees with the loot, and foe adjectives that do not agree** (medium, true; Descent depth 17 (Figuier étrangleur craintif), depth 7 (Expédition des Corneilles venimeux))  
  'Une graine dans une fissure, et des siècles pour y réfléchir', then in red 'Craintif : Fuit sous un quart de sa vie, emportant une partie du butin.' Elsewhere 'Expédition des Corneilles venimeux', 'cuirassé'.  
  Proposed: Never give 'Craintif' to rooted or stone foes (fig, liana, sentinel, finger). Make the adjective agree, as 'Goule craintive' and 'Sentinelle craintive' already do in the Tower.
- **Sworn to the Corneilles, and still attacked by the Corneilles** (medium, true; Descent, depth 19)  
  The page reads 'SERMENTS Corneilles' and, right below, 'ADVERSAIRES Expédition des Corneilles' three times. I changed the oath in a ready-made save to see this screen, so I have not met it by chance. A run sworn to the Corneilles does exist among the saves (ranger, depth 24).  
  Proposed: When I am sworn to them, swap the party for Chasseurs de reliques, who already share those depths. If the numbers must not move, one line is enough: 'Vos propres gens. La prime est plus forte que le serment.'
- **The Shroud strikes for those who do not have it** (medium, partly; Fight with the Souverain at floor 30 and its recap; also seen in a Figuier étrangleur fight at depth 13)  
  The Souverain's text says he wants 'le Linceul entier'. In his fight 'Le Linceul répond' takes 12 to 15 of my health, and it is the blow that killed my Encreur: 'Le Souverain · Le Linceul répond -15'. A fig tree uses the same move.  
  Proposed: When a foe uses it, show another name, for instance 'Contrecoup'. Keep 'Le Linceul répond' for the player.
- **The floor 20 panel does not say who is waiting** (medium, true; Arrival panel, floor 20 (and 30))  
  'ÉTAGE 20 · BOSS. Il garde la Grande Salle et ne demande qu'une chose : que vous ne vous arrêtiez pas.' There is no name, and the sentence is hard to follow: a man who bars my way asks me not to stop. His real story comes two screens later, in small italics.  
  Proposed: Put the name in the title: 'Hesk Morrow, Grand Maître', and below: 'Trente-neuf ans qu'il veut fermer la déchirure par l'épée. Vous êtes entre elle et lui.' Do the same for Le Souverain at 30.
- **Vica is never introduced** (medium, partly; Floor 2, both fresh climbs (the practice fight was off in my session))  
  A small dog lands on the page with the name 'Vica' and says 'Des pièces ! Dépensez-les aux étals et chez les marchands. J'espère qu'on y vend du pain.' The two lines after it are about equipment and stats. At floor 4 she covers 'Un gardien barre l'escalier' to talk about the weather.  
  Proposed: Change her first line, whoever triggers it: 'Wouf ! Moi, c'est Vica. Je monte avec vous. Des pièces ! J'espère qu'on y vend du pain.' And let her wait until a story panel is closed.
- **Small slips in the French that break the spell** (low, true; Several screens)  
  The recap at floor 10 shows 'Burn' among the last blows. Storm panel: 'L'air s'alourdit : Orage approche.' (no article). Setback after winning floor 2: 'vous chutez à l'étage 2' while the page is still titled 'Étage 2 sur 30'. Parley door: 'un étage de moins', which sounds like a loss. 'Marché' names both a bargain with a character and the shops' page. Marques: '1 victoires'.  
  Proposed: 'Brûlure'; 'un orage approche'; 'vous restez à l'étage 2'; 'vous passez l'étage sans combattre'; call the character's offer 'Un pacte à signer' or 'Une offre', and keep 'Marché' for shops; '1 victoire'.

### returning

- **A trophy button in every Tower fight wins the fight with one tap** (high, true; Fight header, before and during a fight, Tower and Descent, floor 30 included)  
  The header shows a trophy icon next to the back arrow. I tapped it to see my records; the fight was won at full health. On floor 30 it gave a full victory: 76 Marks, 56 mastery points, rank 1. It is the edit-mode test button. The app starts in edit mode (lib/providers/app_mode_provider.dart:14) and only New Game or Load switch to In-Game; the menu's 'The Tower' does not. So whoever plays only the Tower has it all the time.  
  Proposed: Hide the trophy in Tower and Descent fights, or have 'The Tower' in the menu set In-Game as New Game does.
- **Buying the Longsword switches off the shield you bought before** (high, true; Marks shop, Unlocks; then GEAR on floor 1)  
  The Knight's Bulwark and the Silvered Longsword both go in the Weapon place. With both owned, the climb starts with the sword worn and the shield in the bag, where tapping, double-tapping or dragging it does nothing. The shop does not say they exclude each other, and an owned unlock cannot be turned off. The sword also requires the shield first, so everybody who buys it loses the shield.  
  Proposed: Let an owned unlock be tapped to switch it on or off for the next climb, as the perks already do (Worn / Owned). If that is too much, give the sword another place in the kit so both can be worn.
- **The Looks for sale change nothing in the game** (high, true; Marks shop, Looks)  
  Five trims at 10 Marks each. All five colour samples are the same grey rectangle. I bought and wore the Lamp trim and saw no difference on the floors I looked at. In the code the worn trim is read only by the shop page itself (lib/screens/tower/tower_marks_shop.dart:245), and the sample's colour is fixed (line 252).  
  Proposed: Remove the Looks tab until a trim is drawn somewhere, and give back the Marks already spent on it.
- **Every unlock says '6 marks', then the prices jump after the first purchase** (medium, true; Marks shop, Unlocks, before anything is bought)  
  With nothing bought, all five rows say 6 marks. After buying one, the others become 15, 20, 25 and 40, and the one just bought reads '10 marks'. Nothing announced that 6 is a first-purchase price.  
  Proposed: Always show the real price; on the rows that can be the first purchase write 'First one: 6 marks (then 15)'.
- **Greyed-out unlocks and looks do not say what they wait for** (medium, already-planned; Marks shop, Unlocks and Looks)  
  With 92 Marks, the Tide Die, Longsword and Tearglass Die are grey at '6 marks'. Tapping does nothing. They need the Flame Die, the shield and the Tide Die. All Looks are grey too, with no word that every unlock must be bought first. Perks does say it.  
  Proposed: Replace the price line of a locked row with its reason: 'After the Flame Die'. On Looks, reuse the sentence of Perks.
- **After a boss defeat, the advice names no weakness and hides how close you were** (high, true; End screen, 'The fall', after floor 30)  
  Two defeats to the Sovereign with two callings gave the same sentence: 'A boss punishes the wrong die. Read its weakness first.' The weakness was a small icon on the boss's plate during the fight; the end screen does not repeat it. Nothing says how much health the boss had left (168 of 346 for my Carver).  
  Proposed: Fill the sentence in: 'The Sovereign had 168 of 346 health left. It takes triple from <element>: bring a die or a spell of that kind.' Same line, no new panel.
- **The defeat advice misses what was left unused** (medium, true; End screen, 'The fall')  
  The Kindler died after 12 rounds with full mana (9/9) and 3 of 3 spells ready; the advice was 'Keep a couple of potions in the bag'. The Inker died with 5 potions left; the advice was 'Meet it with your best dice', although the Tearglass Die, the best one, was in play.  
  Proposed: Check unused resources first: if potions or mana were left, say that ('You fell with 9 mana and 3 spells unused') before any other advice.
- **The Tearglass Die makes the callings disappear** (medium, partly; Tower, any calling, once the 40-Mark unlock is owned)  
  It is offered from floor 1 with six attack faces of 6, against attack faces of 1 on the calling's own die. My Kindler at Smoke killed floor 1 in one blow and reached floor 11 mostly by pressing Confirm. Its faces rarely feed the calling: the Drawer's Ink stayed 0/8 for the whole floor 20 boss, the Kindler's Fire stayed at 0 or 1 out of about 36 for ten floors.  
  Proposed: Make this unlock 'The Tearglass Die can turn up from floor 10' instead of handing it over on floor 1. This is a balance question to check with the simulator first: I have a handful of fights, not a measure.
- **The Descent keeps a record and never shows it** (medium, already-planned; Descent end screen, Marks screen, door)  
  After dying at depth 9 the end screen says '62 Ash Marks, Best floor 30', which is the Tower's record. The Marks screen says 'Best floor 30, 26 climbs, 1 won' and nothing on the Descent. The best depth and the number of descents are saved, but no screen reads them.  
  Proposed: On the Descent's end screen write 'Best depth 9' in place of 'Best floor 30', and put 'Best depth 9 of 24' on the Descent's card at the door in place of its description once it has been played.
- **Mastery asks for points without saying what they buy** (medium, partly; Hero page (calling) and end screen)  
  'Rank 2, Shield-bearer. Next: rank 3, 86/150.' Neither page says what rank 3 gives or how points are earned. The only reward announced is a locked 'Weapon accent, rank 4, 300 points'. The clans page does it right: 'At rank 2: its guardian gives your parley more weight.'  
  Proposed: Use the clans' wording: 'At rank 3: <reward>'. If rank 3 gives only a title, say 'At rank 3: a new title'.
- **The progress bars contradict the numbers under them** (low, true; Mastery bar on the hero page and the end screen; clan bars)  
  '75/150' shows an empty bar. After a rank-up, 'Next: rank 2, 56/75' and '40/75' show a full bar. The Compact at '10/30' shows an empty bar.  
  Proposed: Fill the bar with the same fraction as the text (75/150 is half full).
- **The Marks bill does not add up** (low, true; End screen, Ash Marks)  
  Floors 20, Wardens 2, Bosses 2, Refusals 0, a line, then 'Ash Marks banked 42'. It is laid out as a sum, but it gives 24. The wardens and bosses lines are counts, not Marks.  
  Proposed: Write the Marks in the right column and the count in the name: 'Bosses (2)' with the Marks they paid.
- **The 'next goal' line is absent or says '0 more marks'** (medium, true; End screen, under the Marks)  
  With unlocks still to buy (92 Marks in hand) there is no line on what comes next. With all unlocks owned and 252 Marks it says 'Next perk: Deep pockets, 0 more marks'.  
  Proposed: One line in both cases: 'You can buy: Flame Die' when it is affordable, 'Next: Tide Die, 12 more marks' otherwise.
- **A cleared floor leaves you with no button** (medium, partly; Tower, 'Floor 2 cleared', when the floor gives no card)  
  The screen shows the hero, the fire and a banner. Nothing says how to go on, and it stayed the same after about ten seconds. You must tap the banner, read 'Tap again to fight' and tap again. That way also skips the choice of the die. On floor 20 the same step has a red 'Continue the climb' button.  
  Proposed: Show the same 'Continue the climb' button on every cleared floor.
- **'Fall to floor 6' while the page says you are on floor 6** (low, true; Setback event after clearing floor 6)  
  The header reads 'Floor 6 of 30' and the side ladder 7. The event's penalty is 'Fail: the trap springs: fall to floor 6'.  
  Proposed: Show 'Floor 7' in the header during this event, or write 'fall back one floor'.
- **The ordinary Trader also says you are too poor when you are not** (medium, true; Market, Trader, floor 20, Potion bundle)  
  I had 10 coins. The bundle costs 5, in red, and its page says 'The stall wants more coin than you have.' with Buy greyed. The bag held 8 potions, so probably it was full. The known issue 1729 speaks of the rare merchants only; this is the common one.  
  Proposed: Say 'Your bag is full (8 potions)' when that is the reason, and keep the price in white.
- **When choosing a clan, your lasting rank with it is not shown** (medium, true; Clan temple, 'Choose a clan', Tower floors 3 and up)  
  The card says 'Dominion, Standing 0/6'. The Clans page counts something else, 'favour', at '4/10', and calls the clan 'Unknown'. The choice does not mention the favour or what the next rank would give.  
  Proposed: Replace the card's second motto line ('Law, order, one flame over all') with the clan's rank: 'Known Face, 20 favour to the next rank'.
- **The hardest open Heat is chosen for you** (low, true; The Heat, entering from the door)  
  The highest open level is already framed: Embers with one win, Flame with Heat 2 won. The page has no button other than a small 'Climb' in the bottom-left corner. 'Climb again, same hero' does keep the last Heat.  
  Proposed: Frame the Heat of the last climb, as 'Climb again' does, and leave the harder ones to be chosen.
- **Starting over from the door pays your Marks without telling you** (low, true; Door, Enter, 'A new climb?', 'Start a new climb')  
  The dialog says the old climb 'ends and earns its marks'. My Marks went from 29 to 42 without a word, and the end screen (mastery, clans) was never shown. Leaving with the arrow inside the climb does show it.  
  Proposed: Put the numbers in the dialog: 'It ends on floor 10 and earns 13 Marks.'
- **The Starter Die becomes the Lucky Die one tap later** (low, true; Floor page, then the page before the fight)  
  'Fight with Starter Die' leads to 'Equipped Die: Lucky Die'. Two sources name the same die (dice.json and lib/combat/dice_faces.dart:433).  
  Proposed: Keep one name everywhere: Lucky Die.

## The floors: the judges' readings

### Verdict: three plans, read as a first-time player (clarity and surprise)

**How I checked.** I read the code at v2.10.441 and drew 3,000 Tower seeds and 1,500 Descent maps. I did not re-run the plans' win rates; those stay the authors' own. My temporary test file is removed.

#### Main facts, confirmed in the code
- **Street foes in the Crown:** 99.8% of climbs draw a Slum Thug or a Street Bandit between floors 21 and 29. Floors 24 and 29 use the same 12 foes at almost equal odds.
- **Descent depths 1-4:** only Jaguar or Thorn Liana. Leaf-cutters appear only at depth 5, on 8% of its Fight nodes.
- **Blind ways down:** `lineOf` exists in `descent_map_view.dart`. Neither `_descentRoute` nor `_openDescentMap` passes it.
- **Hidden Elites:** 7.5% of all Fight nodes, none on depths 1-4. Small-additions' 9-11% fits from depth 5 down.
- **Elite door:** fork landings are 4, 8, 13, 18, 23 and 28, with Elites from 13. Loot is on 13 and 28, not on 18 and 23, yet the door says "a richer chest". The promise is broken.
- **Failed test on 6, 11, 16, 21 or 26:** always lands on the same floor (`_towerSetbackFallTo`).
- **Named foes:** all have phases and none can be drawn today. All get an entrance card, whose line comes from `description`, which all ten have.
- **Descent events:** drawn evenly from ten, so they can repeat. The den's mother is simply the node's fight.

#### Something all three plans missed
- **The Test door makes a promise that is almost never kept.** It says "Pass: a finer chest above", but the bonus applies only to the next floor's loot table (`towerDoorTiersOf`). Those floors are 5, 9, 14, 19, 24 and 29, and today only 19 has a table.
  - Player-story 9 (loot from 19 to 18) removes the only one that works.
  - Reorder 3 breaks 19 but makes 9 work.
  - Small-additions 4 skips floor 19's table only after an Elite, so it does no harm here.
  - **Fix:** carry the "finer chest" to the next loot table, whichever floor it is on.
- **Most named foes have no body in the fight.** In `fight_sprites.dart` only the Iron Golem and the Inquisition High Warden have a standing figure. The others show only their card, while ordinary foes stand there. A "big moment" with nobody standing is a poor surprise, so start with those two and ask Art for the rest.

#### Wrong or weak claims

**reorder**
- **Change 10, "the certain storm moves from depths 5 and 10":** wrong. The Descent plays rules 16, where 5 and 10 storm only if the sky draws rain (40%). The certain storms, sandstorms, are at depths 15 and 20, which it does not mention.
- **Change 1 contradicts its own idea:** it keeps Harbour Rats on 26-29 and Bandits on 21-24, beside mirrors and knights.
- **Change 3 repairs floor 18 only:** the Elite door on 23 still has no loot. The plan does not say so.
- **Change 2, "UX checks each portrait":** the portraits exist (except the Rime Bailiff's). The figures are what is missing.

**small-additions**
- **Change 6, "Listen at the door" shows the first two moves:** mostly redundant. The fight already shows a foe's next move when Perception reads it (`fight_cards.dart`).
- **Change 3, the other guardian at 1.45 strength:** Moss Warden and Stone Sentinel have one move, which only answers an element. Seven to eight rounds of plain blows with 0-3% lost is slow, not a surprise. They also count as bosses, so an ordinary node would open with a boss entrance card.
- **Change 1:** the line is right, but the +20% and +35% counterweight punishes the newcomer who does not yet read it.

**player-story**
- **Change 6, "floor 1: roll and strike; floor 2: foes that brace or wind up":** wrong. All three floor-1 foes already wind up (20-25%), and Thug and Scavenger also brace. The Thug is on both lists. Only keeping Sentinel and Pit Wretch for floor 3 is a real lesson.
- **Change 2, "four lack an opening line":** five lack `encounterText` (High Warden, Judicator, Tormentor, Archon, Stalker). It does not matter, since the card reads `description`.
- **Change 2, "only the Iron Golem has a standing figure":** the High Warden has one too.
- **Change 2, floor 18:** it is the landing of the door after 17, so an Elite door would make the named foe an Elite, and an Event door puts an event on it. Not addressed.
- **Change 5, "three ground rules":** its table uses four. It also calls this the new mechanic of the middle, but the Tower already has skies, anomalies and storms. This would be another layer of the same kind.
- **Change 4, Hollow Reflection in the Descent:** its text speaks of "the Hollow Shore" and the Shroud, so it needs new words. The Drowned Pilgrim fits as written ("holds out a hand to lead you down").
- **Change 9:** repairs the failed test only on 11 and 16. Floors 6, 21 and 26 have the same fault.

#### Scores (0 to 10)

| # | reorder | small-additions | player-story |
|---|---|---|---|
| 1 | Foe lists by stretch: **8** | Ways down name the foe: **9** (counterweight too hard) | Foes leave as you climb, fair packs: **9** |
| 2 | Named foe on 14 and 24: **8** | Named duels 14, 22, 27: **7** | Five named foes: **5** (too many, clash on 18) |
| 3 | Loot tables moved: **6** | Other guardian in the Cistern: **3** | Sign says what waits, in steps: **9** |
| 4 | Descent lists by half-stretch: **9** | Elite door always pays: **9** | Descent stretch foes: **7** |
| 5 | Shop from 20 to 24: **5** | Events by stretch, none twice: **8** | Ground rules: **4** |
| 6 | Ways down name the foe: **9** | Eve of a guardian: **4** | Three first floors: **6** |
| 7 | Affixes by stretch: **6** | Walk round the bad step: **8** | Guardians change (12, 18, 24): **7** |
| 8 | Remove empty test, say what is ahead: **7** | Deep guardians change halfway: **8** | Last stall after 29: **6** |
| 9 | Events by depth: **8** | Reliquarist before the Sovereign: **8** | Rewards and stakes: **4** |
| 10 | Guardians that differ: **6** | Pairs sooner: **8** | Events in the place's voice: **6** |

#### My best list of 8, in order
1. **The ways down name their foe** (player-story 3, the wording of small-additions 1). Name first, affix from depth 7, number from 13. An Elite always shows the Elite sign. The number should show whenever there is more than one foe, even early. Keep the counterweight mild and tune it with item 4.
2. **The street stays in the street** (player-story 1, with the casts of reorder 1). No Thug from floor 8, no Rat or Bandit from 16, and fair packs from 21. Each stretch opens with a foe not seen before. Ship only with its retune.
3. **The doors keep their word** (small-additions 4, plus the Test door). The Elite door always gives its chest, and a passed Test carries its finer chest to the next loot table.
4. **The Descent's foes by half-stretch** (reorder 4). Something new at 2, 4, 7, 9, 13, 15 and 19, the Pilgrim alone in the Cistern, and no trio of Relic-hunters.
5. **A named foe on floors 14 and 24 only** (reorder 2). On 14, start with the Iron Golem and the High Warden, which have figures. On 24, Gorm once Art has drawn him. Two rare moments surprise more than five. No parley on these floors.
6. **The bad step can be walked round** (small-additions 7). "Try it" or "Go round" for 10% of health. On 6, 11, 16, 21 and 26, where a fall only replays the floor, drop the test (reorder 8).
7. **Descent events by depth, never twice, with the right foe** (small-additions 5, checked against reorder 9). The mother is a beast and the camp's owners are Relic-hunters or Crows. Put the Seed at 7-11 or earlier, because planted at 22 or 23 it never pays.
8. **The Finger and the Gardener change at half health** (small-additions 8). One clear change each, with its line. Fix the raw boss key first (issue 1778).

**Just missed:** the Reliquarist after floor 29 (small-additions 9), a fine last breath before the Sovereign, and pairs on floor 3 (small-additions 10), which is cheap and could ship with item 2.

**Leave out:** the ground rules, five named foes, the returning guardian and "Listen at the door". Each adds something to read without a new decision a newcomer would understand.

### Verdict: replay value and real decisions

I read the code at the review checkout. I did not re-run the plans' win-rate tests, so I take those figures as given. The bot also cannot measure choice, which is the main thing at stake.

**Overall**
- **small-additions (best):** it adds the most real choices (named ways, go round, Elite chest) and keeps its costs honest.
- **reorder:** the best structure and housekeeping. Its headline change, short foe lists, creates repeats in the last stretch.
- **player-story:** the best diagnosis of the Crown (fair packs, foes that leave). Two of its ideas, ground and "three lessons", decide little.
- **Shared gap:** all three mostly change what you meet, not what you choose. The Descent's named ways are the only change that alters every run.

#### Scores

##### reorder
| # | Change | Score | Why |
|---|---|---|---|
| 1 | Own foes per stretch | 6 | Good casts, but lists of 6 are too short for packs of 2-3 (see wrong claims). |
| 2 | Named foe on 14 and 24 | 8 | Four candidates on 14 is good variety. Floor 24 followed by Warden 25 is long. |
| 3 | Move loot tables | 6 | Better rhythm. Fixes the Elite door on 18 but not on 23. |
| 4 | Descent foes by half-stretch, packs from depth 1 | 8 | Best Descent roster. A new thing at seven depths, and no trio of Relic-hunters. |
| 5 | Shop from 20 to 24 | 5 | Sensible, but it removes the reward stop after Morrow. |
| 6 | Ways name their foe | 9 | The real decision of the mode. Names the affix too. |
| 7 | 2-4 affixes per stretch | 4 | Readable, but cuts variety. Players will barely notice. |
| 8 | No empty test, better signposts | 6 | Removes a non-event. Going round is better than deleting. |
| 9 | Events by depth, no repeats | 7 | Clear gain for repeat players. 13-17 has only two events, so it falls back often. |
| 10 | Guardians differ | 7 | Right target, and the only plan that fixes depth 6. Unmeasured. |

##### small-additions
| # | Change | Score | Why |
|---|---|---|---|
| 1 | Forks say who waits, how many, Elite or not | 9 | Best single change in the three plans. |
| 2 | Named duel on 14, 22, 27 | 8 | Best placing: mid-stretch, on floors that can hold no event. It breaks up the pack floors without two long fights in a row. |
| 3 | The other guardian at 19-23 | 3 | Nice line, dull fight: see wrong claims. |
| 4 | Elite door always gives its chest | 9 | Makes a false risk/reward choice a true one, on both 18 and 23, with no extra loot. |
| 5 | Events by stretch, none twice | 7 | Best grouping (Seed early, Pool in the Cistern). |
| 6 | Eve of a guardian | 4 | 10% health beats a two-move preview nearly always. |
| 7 | Go round the bad step | 7 | Turns a roll into a price. Small but frequent. |
| 8 | Finger and Gardener change halfway | 8 | Rot on die faces attacks the player's build, so the end of the fight plays differently. |
| 9 | Reliquarist after 29 | 7 | Relic or health with saved coins is a real last choice. Being certain every climb dulls it a little. |
| 10 | Pairs sooner | 7 | "Whom first?" is the cheapest real tactical question. |

##### player-story
| # | Change | Score | Why |
|---|---|---|---|
| 1 | Foes leave, fair packs 45-80 | 8 | Best Crown fix. Eight foes is about the smallest list that works. |
| 2 | Five named foes | 6 | Good casts, too many. 24, 25, 29 and 30 become four long fights. 0% lost on 7 and 14 is not a "moment". |
| 3 | Sign says what waits, in steps | 7 | Same idea, but it hides the count until 13. Pairs already come at 7-12, so the sign would mislead. |
| 4 | Descent foes by stretch | 7 | Good, but depth 19 becomes 28% lost. |
| 5 | Ground rules | 4 | Mostly a slow tax with no choice attached. |
| 6 | Three first floors | 2 | Cuts floor 1 to three foes, on the floor replayed most. |
| 7 | Guardian phases on 12, 18, 24 | 7 | Good. Mostly numbers and heals, so weaker than small-additions 8. |
| 8 | Ordinary stall after 29 | 5 | Useful, less memorable than the Reliquarist. |
| 9 | Loot 19 to 18, Hex instead of replay | 6 | Hex is a real cost. Leaves 23 broken. |
| 10 | Events in the voice of the place | 5 | No-repeat is good. The new texts do not change play. |

#### Wrong or weak claims
1. **reorder: "16 ordinary foes".** There are 18, by `towerPoolOf`'s own filter. Its own lists name all 18.
2. **reorder: "four strong foes that are never used".** Its own change 2 names eight. In all, ten are never drawn in the Tower: Golem, High Warden, Judicator, Tormentor, Bone Warden, Teind-Rider, Gorm, Rime Bailiff, Void Stalker, Void Archon. player-story counts them right.
3. **reorder: short lists cure repeats.**
   - The game avoids foes from the last 3 floors (`towerNoRepeatFloors = 3`).
   - I ran a quick draw model of 26-29, packs only. With 6 foes, about 66% of runs meet a repeat inside the stretch and the "fresh" list often runs dry. With 8 foes it is about 9%. With today's 12 it is about 0%.
   - 21-23 is fine with 6, since floor 24 becomes a duel. 26-29 needs at least 8, or a duel on 27.
4. **reorder 3 and player-story 9: the Elite door is repaired.** Only for floor 18. Floor 23 still deals no table in either plan. Only small-additions 4 fixes both. The door's own text promises "A finer chest", so this is a real broken promise.
5. **small-additions 3: "a change of pace".** Moss Warden and Stone Sentinel own a single move, `molten_backlash`, which fires only when you hit them with Fire. At 1.45 strength that is 7-8 rounds of plain blows with 0-3% lost. The plan does not say so.
6. **small-additions 6: "Listen" as an equal choice.** The Tower's landing already names the foes and computes each one's wind-up blow (`towerFoeWindUpOf`), so listening adds little.
7. **player-story 6: "three lessons".** False split. All three floor-1 foes already wind up, and two of them brace. The Inquisition Warden, placed on floor 2, only braces.
8. **player-story 5: "finish fast, or hold?"** Mist, heat and holy ground only punish long fights. Only rising water rewards holding. Mist and heat take 1% of max health per level. The three grounds are indeed switched off in the Tower, and the marks and tips exist.
9. **reorder 9: a Seed "always pays".** Not certain. Its fallback to the group above can still deal a Seed late. small-additions puts it at 2-5, which is safe.

**Checked and true**
- `lineOf` exists and no screen fills it.
- `isBossEnemy` shuts out foes with phases.
- Floors 21-29 are packs only.
- Floors 6 and 7 use the same pool and settings.
- A failed test on 11 or 16 replays the same floor.
- The Waking Finger has exactly the Bone Keeper's three moves.
- None of the five Descent guardians has a phase.
- The den's mother can be a lamp.
- The Rime Bailiff has no portrait of his own (he borrows the Bone Sexton's).
- Four of the ten named foes lack an opening line: Void Stalker, Void Archon, Judicator, Tormentor.

#### My 8, in order
1. **Named ways in the Descent** (small-additions 1). Name, count, Elite and affix, from depth 1, with no staged unlocking.
   - Condition: an Elite sign must pay a better chest. Today it pays one extra coin per band and 1 more XP, so once it is visible nobody should ever pick it. Without this, half the new decision is dead.
2. **The Elite door always gives its chest** (small-additions 4), on 18 and 23.
3. **Foes leave as you climb, with fair packs** (player-story 1). Keep 8 or more foes in any stretch of four pack floors. Take reorder 1's casts for 6-9, 11-14 and 16-19.
4. **Named duels on 14, 22 and 27** (small-additions 2). Use reorder's wider pool on 14 (Golem, High Warden, Tormentor, and Judicator with his own scale), so the third climb still surprises.
5. **Descent foes by half-stretch, with pairs early** (reorder 4). Add pairs on Tower floor 3 from small-additions 10. Keep the Pilgrim alone.
6. **Guardians that change** (small-additions 8). Add reorder 10's new moves for the two depth-6 gates, which every run meets first.
7. **Descent events by stretch, never twice** (small-additions 5). The den holds a beast, and the camp announces its owners.
8. **The bad step can be walked around** (small-additions 7). This makes reorder's deletion of the tests unnecessary.

**Just missed:** the Reliquarist after 29 (small-additions 9). Add it if the Sovereign's counterweight holds.

**Leave out:** the other guardian in the Cistern, three first floors, ground rules as written, the eve of a guardian, affixes by stretch.

**Order to ship**
- 2, 7 and 8 first, as they carry little balance risk.
- 3 and 4 in one Tower retune.
- 1, 5 and 6 in one Descent retune, on top of the waiting +10%. Named ways alone moved the bot by 2.5 to 10 points across the plans, and people will read signs better than the bot does.

### Verdict on cost and risk

I read the code and the three planners' raw result files. I ran no new simulation.

**Overall**
- **reorder, 7/10:** the best measured. It shows results by calling and with no unlocks, and admits which changes were not measured.
- **small-additions, 7/10:** the cheapest per change and the easiest to ship one at a time. Its weak point is the Descent counterweight.
- **player-story, 5.5/10:** the best structure of feeling, but the largest build. It has one real design clash (floor 18) and one new fight system.

#### What the code confirms
- **Strong foes unused in the Tower.** All ten named foes exist with phases. `towerPoolOf` shuts them out through `isBossEnemy`, and none is in `towerWardens`. The entrance card comes free with the phases.
- **Same foes from bottom to top.** Pools only grow with `minChapter`, so Slum Thug still appears on floor 29.
- **Descent signs.** `lineOf` exists on both map widgets, and `tower_floor_screen.dart` never passes it. It is a true small win.
- **Loot tables** fall on 1, 4, 7 and so on up to 28. The Elite door says "A harder fight, a richer chest", but floors 18 and 23 deal no table.
- **Skill test on 11 and 16.** A fall cannot go below the last gate, so it only replays the same floor.
- **Descent guardians.** They have no phases. Moss Warden and Stone Sentinel share one move, and the Finger copies the Keeper's three.
- **Descent events** are drawn evenly from all ten, with no memory.
- **Shops** are at 10, 19 and 20. A shop moved to 24 keeps its smith with no extra code.

#### Wrong or incomplete claims
1. **player-story 2, floor 18: a clash.** Floor 18 is the floor behind the Elite door (fork after 17). The door forces Elite on a lone foe, so the Teind-Rider or Bone Warden would be fought as an Elite on top of its x1.25. The plan does not mention it. Floors 14 and 24 are clean.
2. **reorder 2 and small-additions 2: "finished" or "have portraits" is only half true.** Only Iron Golem has its own standing figure. High Warden borrows the pole-arm soldier. The other eight have no line in `fight_sprites.dart`, so they stand as a card only. player-story says this almost correctly; it misses the High Warden's stand-in.
3. **player-story 2: "four lack an opening line".** Five have no `encounterText`: High Warden, Judicator, Tormentor, Archon and Stalker. High Warden has a battle cry.
4. **player-story 5: "three ground rules".** Its own table uses four (holy ground, water, mist, heat). "Switched off" also understates the work. `fightContextRuleFor` returns the Tide for every Tower fight, and the start rounds (6 and 8) are shared with the story. Tower weather already adds sky effects and anomalies, so this would be a second layer of ground on some floors.
5. **player-story: "the Descent needs its own saved number".** One is already saved: `TowerRun.descentRules`, today 1 and used only for the map. Raising it is enough, if the foe and event draws read it.
6. **The Descent baselines disagree:** 28.6, 29.5 and 32.4% for the same game. The gain from readable signs disagrees more: +10.5 points in small-additions, +2.5 in player-story. So "+20% and +35%" and "x0.95" are both guesses tied to one bot. Do not ship a counterweight that strong blind.
7. **small-additions, Tower total.** The final figure (+1.3) is the average of 21.6 and 20.6. The two runs match their baselines, so it is honest but weak. The balance rests on raising the Sovereign.
8. **reorder 3 does not repair every Elite door.** 18 gets a table, 23 still has none.
9. **reorder 1: an accepted cost.** For a player with no unlocks, floor 16 goes from 12 to 22% lost and floor 28 from 22 to 30%. That goes against "simple first".
10. **Phases added in `enemies.json` reach descents already begun.** Only player-story says so.

#### Scores
Value for the cost and risk to a small team.

| # | reorder | | small-additions | | player-story | |
|---|---|---|---|---|---|---|
| 1 | Foe list per stretch | 7 | Signs say who waits | 9 (counterweight 4) | Foes leave, fair packs | 7 |
| 2 | Named foe on 14 and 24 | 8 | Named duels on 14, 22, 27 | 7 | Named foes on 5 floors | 5 |
| 3 | Loot tables moved | 9 | Other guardian at 19-23 | 6 | Signs, detail grows with depth | 8 |
| 4 | Descent foes, packs from 1 | 6 | Elite door always pays | 7 | Descent foes per stretch | 5 |
| 5 | Shop from 20 to 24 | 8 | Events by stretch | 7 | Ground rules in the fight | 3 |
| 6 | Signs name the foe | 9 | Eve of a guardian | 4 | Three first floors | 7 |
| 7 | Affixes per stretch | 7 | Go round the bad step | 7 | Guardians change | 6 |
| 8 | Empty test removed, lines | 8 | Two guardians change halfway | 7 | Last stall after 29 | 7 |
| 9 | Events by depth, no repeat | 8 | Reliquarist after 29 | 5 | Loot to 18, Hex on failed test | 6 |
| 10 | Four guardians reworked | 4 | Pairs sooner | 8 | Events in the place's voice | 5 |

**Reasons for the low scores**
- **Ground rules (3):** touches the fight, the bot, the texts and every balance number.
- **Eve of a guardian (4):** a new saved field and one more stop. "Its first two moves" is unmeasured, and I found no code that knows a second move ahead.
- **Four guardians reworked (4):** nothing is measured.
- **Reliquarist (5):** special code for one keeper, and it raises wins, so the Sovereign must be retuned. The plain stall does nearly the same with one number plus a retune.

#### My best 8, in shipping order

**No Tower or Descent retune needed**
1. **Descent signs name the foe** (reorder 6; "how many" and "Elite" from small-additions 1). Only on Fight and Elite nodes, only for the next ways. Ship with the waiting +10% and no other counterweight, then adjust from real play.
2. **Loot tables on 1, 4, 6, 9, 13, 16, 18, 21, 25, 28** (reorder 3). One function, measured within 0.3 point. Floor 23's Elite door stays unpaid, so do not offer the Elite door at that fork, or accept it.
3. **No skill test on 6, 11, 16, 21, 26** (reorder 8, first line only). Measured within noise.
4. **Descent: pairs of Howlers or Leaf-cutters on 3 and 4, no trio of Relic-hunters before 22** (small-additions 10 and 3). Measured alone: pairs 32.25 and no trio 33.4, against 32.35.
5. **Descent events by depth, never twice, with the right den mother and camp owners** (reorder 9). Needs the raised `descentRules` and a fallback when a group is empty. Two Relic-hunters at the camp must be announced.

**One Tower tuning pass, under new rules**

6. **A named foe on 14 and 24** (reorder 2). Start with Iron Golem and High Warden on 14 and Gorm on 24, using reorder's strengths (.58 and .42) as a first try. Leave out the Rime Bailiff (no portrait) and the Judicator (18.7% lost with no unlocks in one test). Ask Art for Gorm's figure first.
7. **Weak foes leave as you climb** (player-story 1, without the pack health budget at first). This is the biggest gain in identity and the biggest risk: without a retune, wins fall to about 8%. Use reorder's method of one factor per stretch, and refuse any set where a floor's loss with no unlocks rises by more than 5 points.

**One Descent tuning pass, after the waiting build lands**

8. **The Finger and the Gardener change at half health** (small-additions 8). Data only, and neutral when measured alone. Fix issue 1778 (raw key on the boss page) first, and read the phases only from the new `descentRules`.

**Next in line:** shop from 20 to 24 (reorder 5; one constant, neutral), then two to four affixes per stretch (reorder 7).

**Do not start now:** ground rules, the eve of a guardian, Tower foes borrowed for the Descent.

**Effort:** items 1 to 5 are small and can be separate PRs. Items 6 and 7 must be tuned and shipped together. Test cost is real: 31 test files read the Tower's floors, pools, shops or loot tables, so gate everything behind the new rules and leave the old rules' results untouched.

**Release check for 6 to 8:** every unlock and no unlocks, by calling, at least 3,000 climbs on two seed ranges. The raw runs show the same settings moving by 1 to 4 points between samples.
