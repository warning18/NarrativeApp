# Tower reward cards as built (v2.10.404), 412 px phone, real TowerFloorScreen

Each board row: the offer screen (3 cards, the middle one in front) + one close-up of each card.
Boards (1400 px wide): 
1. 1-skills.png: skill cards (common, uncommon, rare, epic, legendary)
2. 2-dice-gear.png: die cards, gear cards (common/uncommon/rare)
3. 3-relic-gold-potions-gamble.png: gear incl. a relic, purse (coins), bundle (potions/supplies), face-down gamble card
4. 4-stat-rankup-rare-fuse.png: stat pick ("+1 ?"), rank-up ("Upgrade", gold frame, "+1"), rare rule cards, fuse card
5. 5-spells-clan-gifts.png: spell cards (a mage's, worded in ink), clan gift cards (green/blue/purple clan edge, "Standing 0/6")
6. 6-clan-oath-and-french.png: clan oath offer; skill cards in French
7. 7-french-gear.png: gear cards in French

## What I'd improve (nothing changed yet; for the user's feedback)
**Readability**
- The three cards fan and overlap: the two side cards show only a sliver (name cut: "SECOND WIN", "LAST"), so the player can't compare without tapping each. Show the full names and the key number of all three (a narrower fan, smaller overlap, or a row of three smaller cards with the held one enlarged).
- Descriptions are cut with "…" on the clan cards ("attacks…", "abso…") and the gear line "Nothing worn in this slot yet" repeats on every gear card and pushes the useful lines (what it adds vs what I wear now) down; show "+3 ATK vs your sword" instead.
- Half of the screen under the cards is empty/decor (the radar, the door) while the cards are small: give the cards more height.
**Hierarchy**
- Every card has the same grey/black title band: the card's kind (SKILL / GEAR / DIE / SPELL / RULE / FUSE) is a small grey caps word. Make the kind the first read (a coloured tab or icon band) and the name second.
- The number a player decides on (ATK 5, ARM 2, +1 CON, the die's faces) is the same size as flavour text. Put it big, at one fixed place on every kind.
- Purse and Supplies (bundle) cards are almost empty: a big black/tan block with one word. Show the amount (coins) and what is inside (potions count, which potions).
**Rarity cues**
- Rarity is only a thin frame colour (and a gold frame on rank-up, rare and fuse): common, uncommon and rare gear look the same, a relic ("Phoenix Sigil") has a thin gold edge that reads as "gold coins" more than "relic". Give each tier a distinct frame and corner gem (grey, green, blue, purple, gold), the same on every kind, plus a word ("Rare") in the kind line.
- The clan gifts have a coloured top edge (green/blue/purple) that is a clan colour, not a rarity: the two cues compete. Keep clan as an emblem, rarity as the frame.
**Consistency between kinds**
- Skill = cream card, black band, cream body; gear = cream card, black band, slate body; die = black body; spell = navy body; rule/fuse = gold frame, black/red body; purse = tan/black dashed frame; stat = teal body. Seven body colours for kinds, plus rarity, plus clan: too many systems. Pick one body colour (cream), one kind tab colour and one rarity frame.
- Stat chips differ: "+1 CON" pill on skills, "+1 ?" on the stat card, "+1" gold corner on a rank-up, "Standing 0/6" on clan gifts, none on gear.
- Gear shows its slot icon at the top left and its type icon again in the kind line (duplicate); skills show a stat icon top left that does not say what it is.
- Art style varies from card to card (big painted ink for skills/spells, tiny pixel icons for gear, a flat bag for coins).
**French**
- It fits at 412 px (no overflow seen) but the kind line "COMPÉTENCE" and the longer names crowd the band; check at 360 px.
