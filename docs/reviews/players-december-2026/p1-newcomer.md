# p1-newcomer: first-time player, 360x800, English, 2.10.450
Pictures: rv/out2/p1-newcomer/ (names below, .png)

## 1. Climbs
- **Carver** (Dwarf, plain climb, new install): died on floor 29 of 30, round 6, to a Catacomb Ghoul with an Unmade Knight and a Slum Thug. About 30 actions a floor (roll included). Every fight by hand.
- **Inker** (Elf, same save, plain climb, Flame Die bought with 6 marks): floors 1-14 cleared (12 skipped by the shortcut), 41/41 health. **Not played to the death: stopped on the coordinator's order**, on the test after floor 14. About 25 actions a floor. Every fight by hand.
- Minutes: not measured (driven by commands). Rounds: 1-9 a fight.
- Only opened: marks page, clans tab, people/calling page. My slips: missed the floor 25 merchant; one round on floor 27 not seen; some mis-taps.

## 2. Floors (fun / frustration)
**Carver**
| Floor | Fun | Frust. | Why |
|---|---|---|---|
| 1 | 4 | 6 | about 7 slow turns, unknown words |
| 2 | 3 | 6 | prize: 1 coin |
| 3 | 7 | 3 | new d12 |
| 4 | 5 | 3 | cache, easy |
| 5 | 9 | 1 | Warden, HEAVY 20 twice |
| 6 | 4 | 6 | parley lost, Fight button off-screen |
| 7 | 5 | 2 | one turn |
| 8 | 6 | 3 | clear bargain |
| 9 | 5 | 3 | routine |
| 10 | 8 | 3 | tense boss, not announced |
| 11 | 8 | 4 | pack, Blood Price KO |
| 12 | 5 | 5 | 11 health becomes 0, no word |
| 13 | 3 | 9 | trial failed, two floors replayed for nothing, same rolls |
| 14 | 8 | 3 | HEAVY 70 |
| 15 | 5 | 6 | Warden down in 2 rounds, no prize |
| 16 | 5 | 6 | forecast 30, dealt 15 |
| 17 | 7 | 2 | HEAVY 55 |
| 18 | 6 | 2 | rest door |
| 19 | 6 | 3 | parley says its price |
| 20 | 10 | 2 | boss, 314 health, 9 rounds |
| 21 | 6 | 6 | race won, no word, floor 22 loot lost |
| 22 | - | - | skipped |
| 23 | 6 | 6 | race impossible, -31 in one round |
| 24 | 7 | 5 | survived on 12 |
| 25 | 6 | 4 | Warden, 7 rounds |
| 26 | 5 | 7 | forecast 43, dealt 22 |
| 27 | 6 | 5 | crowded, unexplained deaths |
| 28 | 5 | 8 | bought a spell I cannot cast |
| 29 | 6 | 8 | forecast 43, dealt 16, twice, then death |

**Inker**
| Floor | Fun | Frust. | Why |
|---|---|---|---|
| 1 | 6 | 2 | quick |
| 2 | 6 | 4 | sees the foe's blow; empty "cleared" page |
| 3 | 7 | 2 | Elite, no damage taken |
| 4 | 7 | 4 | "EDGE 30 KO", foe left on 7 |
| 5 | 6 | 3 | Warden in 3 turns |
| 6-7 | 6 | 3 | quick, Edge KO |
| 8 | 8 | 2 | spell works, down to 10 health |
| 9 | 6 | 4 | cannot tell why I won |
| 10 | 9 | 2 | boss beaten on 5 health |
| 11 | 7 | 6 | clear shortcut, but the shop lies about coins |
| 13 | 9 | 1 | Edge cancels a -31 blow |
| 14 | 7 | 5 | Edge strike lost in 18 armour |

## 3. Screens
- **Door, art**: superb. After Enter, about 4 s of empty snow.
- **Practice**: Vica is charming, but her bubble hides the die (step 8) and "Confirm it!" comes after the blow played itself. Nudge is never taught: it hides under a long press.
- **Floor page**: tabs cover "Next loot" and titles. Fight button often off-screen. "Armoured" (the foe's) sits under MY health bar. "Can wind up: -31" is excellent.
- **Before the fight**: an extra page, repeats; "(scaled to level 1)" unexplained.
- **Fight**: next action clear. Icon pop-ups excellent. Potion button has no word and does not say +8. Three-foe plates tiny; the die's name is lost on red floors.
- **Pouches**: pictures only, no word on contents. Five taps for one reward. "Change the hand" unexplained; "Flasks x4" next to "Flasks x5" is no choice.
- **Skill cards**: one line of flavour, no number. "Oath" shows 2 pips and "0/4". With the right card open, the middle one is almost hidden (I took the wrong card twice).
- **Skill placing**: best screen ("Face 8 is open: nothing is lost"). "Profession Te..." means nothing.
- **Clans, oath**: beautiful; no benefit or consequence told. Tally Die cannot be inspected before swearing.
- **Stats**: "Damage 6 to 7 / Dodge 28 to 30%" is a model line. But I confirmed DEX 11 to 12 and later read 11 (seen once, cause not checked).
- **Stores**: warm. Goods described only after a tap; my health is not shown.
- **End**: excellent: killer, last blows, advice. Marks: 6 becomes 10-40 after one purchase, unannounced.

## 4. Five worst
1. **The damage forecast lies.** It ignores the foe's armour, and the x1/2 or x3 already on its plate: 43 gave 22 and 16; 30 gave 15; 30 against 18 armour gave 13; still "KO". Both callings, floors 11-29; it misled me twice in the fight that killed me. Fix: include armour and known badges. `forecast43_got22_half_badge_ignored`, `inker_forecast30_vs_armour18_got13`
2. **A 15-coin spell a Carver cannot cast.** Vica and the setup page say to cast it; a Carver has no Spells button. (An Inker has one.) Bought once, offered on floors 20 and 28. Fix: do not offer spells to a Carver. `spell_told_but_no_button_in_fight`
3. **Trial door.** Titled "Setback" before the roll; failing means "AMBUSH!" and two won floors again with identical rolls. Once. Fix: fall for the lower floor only. `fall_ambush_unexplained`
4. **I cannot tell why things die or how strong a skill is.** Second foes drop with no word (5 floors). "Damage 3 to 4" for three ranks while hits went 14 to 30. "EDGE x2 crit" shows 15 becoming 23, 20 becoming 30. Fix: "flees"/"struck too", and real damage on cards. `second_foe_dies_no_number`, `upgrade_damage3to4_third_time`
5. **"The stall wants more coin than you have"**: I had 6, the bundle cost 3. Floor 11, repeated after reopening; just after buying a salve. Fix: true reason, or allow it. `shop_6_coins_refuses_3_coin_good`

Also: won races and Wardens give no prize or word; "last roll... when you confirm" but it plays itself; potion wasted at full health; snow over words.

## 5. Five best (do not lose)
1. HEAVY and KO chains (`heavy20_great`, `blood_price_combo_great`).
2. Bosses 10 and 20 (`boss20_defeated_great`).
3. "Big hit! next turn", then an Edge CRITICAL cancels it (`edge_critical_cancels_big_hit_great`).
4. Icon pop-ups and skill ring (`icon_popups_great`, `skill_ring_great_but_profession_te`).
5. Scenery, temple, Vica, and the end page's last blows.

## 6. Marks
- Fights **7**: tense, but the forecast misleads.
- Choices **6**: doors, bargains and placing are clear; cards and clans are blind.
- Progress **6**: health and dice grow; upgrades cannot be read, big wins pay little.
- Clarity **4**: many numbers, several wrong.
- Look **9**: rich and coherent; overlaps at 360 px.
- Rhythm **6**: Inker brisk; too many pages between fights.
- Play again **7**: I wanted the Inker at once, and to see floor 30.

## 7. First playthrough's problems
- **Still there**: silent second-foe deaths; trial door wording and replay; 70% on Guard faces told too late; clans unexplained; "+1 LUCK" card that gives any stat; price jump; weather panel repeated; five-tap rewards, "Equip?" for an empty slot; page before the fight; tabs over "Next loot"; snow over words; twin Flasks; unreadable die cards; "AMBUSH!" for a slip; "Setback" before the roll; empty "cleared" pages; new powers unannounced.
- **Partly fixed**: way forward on floor 1 (the Inker had "Fight with ..." buttons; the bonfire flag remains); parley now states what you give up.
- **Worse**: none proven.
- **Not met or checked**: purse cost, FAST, continue/new climb button, Drawer's ink, Elite door on a floor without loot.

## Not tested
Inker beyond floor 14, floor 30, Heat, the other three callings, Descent, French, other widths, sound, real speed on a phone.
