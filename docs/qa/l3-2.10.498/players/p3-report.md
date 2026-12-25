# p3 report (experienced roguelike player), v2.10.498, 384x832, EN

## BLOCKS OR HIDES (first)
No hard block, no crash. No app ERRORS lines (only my own script's "no key" messages).
1. Bookmark ribbons STATS/GEAR/DICE/LINES cover the floor page's titles: "Floor N of 30", "Floor N cleared", "Choose a clan", "Level N", region name. MEASURED, always from floor 4 on. ribbons-over-title.png, clan-choose.png
2. Lines (spell) list covers my health and armour bar; with 6 lines it also covers most of the boss. Foe plate stays visible. MEASURED, always. lines-hide-health.png, lines6.png
3. Card detail is cut by Take/Change the hand. The set bonus ("At 2: +1 armour... takes 20% of the blow back") is under the lore and needs a scroll, with no hint. set-bonus-hidden.png
4. Raised card lifts over the page header and covers the other cards; with 3-4 cards titles are cut ("Thug's Knuck"). cards-overlap.png, four-cards.png
5. Fight title with 3 foes shrinks to about 5px, unreadable. tiny-title.png
6. 5 die buttons start below the fold on boss/late floors; die faces are about 22px. dice-choice.png

## Numbers that disagree
- A. Boss 20 heavy blow (MEASURED, identical on replay): plate said "22" + "HEAVY this turn", I had 35/56 and 0/12 block; it dealt "Heavy blow 38, blocked 4" and killed me. Two turns earlier plate "20" -> "21, blocked 10" (31). The first heavy, before "Tide", was right (18 = 2 + 16). Floor page had said "Can wind up: -18". heavy22-told.png, died.png. With the true number I would have drunk potions.
- B. F4 Harbour Rat (seed climb): die "Flicked Line 10", plate preview "10→5", real blow "-10", rat dead. Once. flicked10-plate5.png
- C. Weather: floor box announced only "Thunderstorm on floor 5"; the F4 fight chip said "Hailstorm soon". F15 box showed Ash fall/Shrine, fight had "Ember pits soon". Box does not tell what is coming mid-fight. hailstorm-soon.png
- D. Told "4 Damage", block 2, I lost 1 (F5). F16 told "11 Damage", ambush blow spent only 8 block. Once each, cause unknown.
- E. Heavy blow "blocked 16" with a 12/12 block bar. blocked16.png
- F. Foe shield: Sharp Stroke "Damage 9" x3 into shield 8 did 19 (absorbed). But die Strikes went straight through foe shields 11 (F16) and 8/9 (boss 20): 45→36, 200→176. MEASURED. shield11-preview.png, guard8.png
- G. Caged Flame: plate "20" while its sheet said "Big hit: ?". heavy-sheet.png
- H. "-12" red number over me while all 12 were blocked and health did not move. minus12-block.png
Checked and correct: Sharp Stroke 11 (15→4), Venomous Wretch 3 dmg vs 2 armour (-1), Thunderstorm -12% of 35 = 4, potion +8, Strike 22/17 on giants and 3-foe fight, floor 6 burn + blow.

## Choices that aren't, or blind ones
- Fuse card "Arcane Focus and Flicked Line become one skill... Their ranks are lost." Nothing says what Arcane Convergence does (card, confirm, dice tab: "Profession Technique"). Irreversible and blind. fuse-noeffect.png
- Infernal Pact card: lore only, no damage (only the later rank-up showed "Damage 3 to 4"). Precision Thrust: "A single, exact strike". Skill faces on dice, placement screen: names and pictures only. infernal-flavour.png, dice-tab.png, place-noeffects.png
- Oath "Swear to Ashen Penitents?": no rule of what swearing does, die picture dead to tap and long-press. Swearing moved health 24/47 to 27/50 without saying so. "Standing 4/4" then "2/6". oath.png
- Frost Die card: "d8" plus 8 tiny icons, each to be tapped separately. frost-die.png
- Market: Salve "Heals 40% of your health" but my health is not shown anywhere in the market. MEASURED. salve-nohp.png
- "Flasks" vs "Flasks" (4+1 antidote vs 5 potions): same name, differ only inside. two-flasks.png
- Potions are a free action, any number per turn: once low it's just tap-tap-tap.
- Lightning x3 makes Sharp Stroke the only answer on floors 3 and elite (33 vs 17 HP).

## Could not understand
- "The Cage Opens: 2 foes +14" (one foe on screen). cage-opens.png
- "Tide in 3 / Tide ×1..×5": Strike went 24→43→48; the tag did not open when tapped. tide43.png
- "The Third That Fell: +29" (boss healed 29). "Corruption", "The Writ" give no numbers.
- Die face with a lightning bolt, "Strike 24" vs "lightning ×3" boss: 24, not 72. I expected 72 (FEELING: bolt misleads).
- Foes "FLED" without Skittish: Auxiliary (Frenzied only) and a Drowned Pilgrim at 69/69, never hit. Shows "0/65". pilgrim-fled-full.png, fled.png
- "Ward 1" on placement screen = "Guard" elsewhere. place-ward.png
- "Ink 2/4 · Lines: Sharp Stroke, Ink Ward" at setup, but 4 or 6 lines in the fight. Always.
- "Dip the Nib", "Margin", "Held Breath": no idea before opening each.

## Could not see when needed
- Foe's blow amount on the plate is a "?" or icon almost always (Perception); "Damage N" only in the long-press sheet. In 3-foe fight I went 33→4 in one foe turn with two "?".
- Break rule (quarter of its health) only in the sheet, not on the plate.
- After the die is rolled, a tap on the plate did nothing on F6; long-press worked (once).
- Boss identity: floor page says "keeps the Great Hall under sand, one eye still lit" with a knight picture, setup says "Grand Master of the Order" with a knight, the fight is a giant stone head. boss20-page.png, boss20-setup.png, boss20-fight.png
- Caged Flame has no figure on floor page or setup ground. boss-nopicture.png, boss-setup.png

## Bored / frustrated / dead taps
- Boss 20: 12 rounds of near-identical "Strike 24", 288 HP, no ink, Lines unusable without blood; died at 9 HP.
- Arrival weather popup again on every floor, even unchanged.
- Warden reward after a great fight: "+6 coins, +4 marks" only.
- Voidkin card shows 4 stat chips, Compare shows 6 (+1 Damage, -1 Charisma missing). voidkin-card.png. "more ▾" drew as a box. Callings card cut by button bar (calling-cut.png).

## Climbs
1. p3a: Voidkin Drawer, seed 2061199757, floors 1-6 cleared, stopped as asked. Rounds about 1,2,1,1,2,3. Lowest 6/18 on F6.
2. p3b boss15: Caged Flame won in 4 rounds, F16 won (foe fled).
3. p3c 3foes F21: market, then won, 34/56 (was 4/56).
4. p3d oath: swore, F14 won.
5. p3e merge: took fuse, parley (fought), Elite F4 killed with 2 Sharp Strokes.
6. p3f boss20: died round 12 (twice, same numbers; second run on purpose; potions unused because I trusted the plate and auto-confirmed).

## Per floor (seed climb)
- F1 fun 6, frust 2: one-shot, no decision.
- F2 fun 7, frust 2: venom, weakness, Lines matter.
- F3 fun 6, frust 3: x3 lightning solves it.
- F4 fun 7, frust 4: doors and bargain are clear; preview lied.
- F5 fun 7, frust 3: warden, storm; good.
- F6 fun 7, frust 4: real danger (burn, first strike), good tension.

## The new things
(a) Weather box: my reading "Rain until floor 5, then clear; healing +15%, Fire/Burn -30%; storm on floor 5 from round 2" - mostly right (storm came on F5, 4 rounds, -12% HP to foe). Unclear whether floor 5 itself is rain or clear. The storm's effect is not readable before the fight (tap does not explain). In fight the chip is excellent, and the "percentage counts on base damage only" sentence is honest but heavy. Snow box "foes' blows -5%, yours -10%" is clear.
(b) Conditions: Armoured, Venomous, Skittish, Frenzied are clear sentences. Armoured "-1 from every Attack face" I could not see applied (17 told, 17 taken: unsure whether Strike is an Attack face). Poison/burn numbers on me are small icons, no explanation met.
(c) Empty face: guessed "nothing happens / free slot"; dice tab says only "Empty", placement says "the empty face takes it" - right.

## Best moments (keep)
- Giant fights: full-screen Caged Flame and stone head.
- Break a heavy blow with exactly 22 damage; "Its heavy blow is broken".
- Event screens with Gain/Cost and Pass/Fail + odds (bargain, parley).
- "X is lost for the rest of the climb" warning on placement.
- Preview "12→KO" on the plate; gear compare WORN/NEW.
- Death screen with last blows and "9 health" to go.

## Marks /10
Look 9, Fights 7, Choices 5, Progress 7, Clarity 4, Rhythm 6, Play again 7.
