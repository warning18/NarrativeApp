# The Tower in plain words, for someone who has never played a game (a draft for the user)

The manager's brief (22 December 2026): the Tower's mechanics clearer for a newcomer; Vica's voice, one idea per line,
everyday words, same length or shorter. **Text only, no key changes**: the "before" is the line on main (v2.10.411); where a
line is new, it says so and the place and key are Core's and UX's to name. Rules and numbers are Core's: anything I am
unsure of is in section 6, and I have not guessed. Core's evidence is `docs/proposals/tower-mechanics-core.md` on `claude/core`, section A.

How the words changed everywhere: **notch / carves** → "point / adds"; **kindles** → "feeds the fire"; **Flurry** → "quick hits";
**sure criticals** → "critical (extra strong), every time"; **pierces** → "goes through armour"; **scatter** → "wipes out";
**Trail** → "the strip that shows your next face"; **starters** → "your first power" (the Drawer: "your first stroke"); **mana** → "(spell power)" the first time.
French follows the same ideas (« point », « ajoute », « frappe rapide », « critique », « passe l’armure », « efface »).

## 1. The advice that was wrong or incomplete

Core's measures say each calling's best play differs; the practice lines must teach it.

| Key | Before (EN / FR) | After (EN / FR) | Why |
|---|---|---|---|
| `practice_rogue_full` (the Inker) | Fill the Edge to 5: roll and reroll striking faces. / Remplissez le Fil jusqu’à 5 : lancez et relancez des faces qui frappent. | **Do not reroll for Edge: it fills by itself. Keep your good faces and confirm them until it is full.** / **Ne relancez pas pour le Fil : il se remplit tout seul. Gardez vos bonnes faces et confirmez-les jusqu’à ce qu’il soit plein.** | Fishing for Edge cuts the Inker's wins from 15.6 % to 8.8 %. The step still waits for the Edge to be full (the practice's fixed first rolls fill it). |
| `practice_warrior_full` (the Carver) | Fill the Fury to 5: roll and reroll striking faces. You can do it! / Remplissez la Fureur jusqu’à 5 : lancez et relancez des faces qui frappent. Vous allez y arriver ! | **Reroll the faces that hit until you have 4 points. The next hit fills it.** / **Relancez les faces qui frappent jusqu’à 4 points. La prochaine frappe remplit la jauge.** *(to confirm with Core, question 2)* | Fishing takes the Carver from 10.4 % to 17.1 %; stop rerolling at 4 (Core, A1). |
| `practice_ranger_full` (the Tracker) | Fill the Aim to 5: roll and reroll striking faces. / Remplissez la Visée jusqu’à 5 : lancez et relancez des faces qui frappent. | **Fill the Aim to 5: reroll the faces that hit. Watch the Trail, the strip that shows your next face.** / **Remplissez la Visée jusqu’à 5 : relancez les faces qui frappent. Surveillez la Piste, la bande qui montre votre prochaine face.** | Read the Trail (Core, A5). See the question on the stopping point (section 6). |
| `practice_cleric_meter` (the Kindler) | That is your Watchfire. A Mana face, or one that heals or gives mana, adds 1 fire when it lands, rerolls too. With Ember Ward, a Ward you roll away kindles it as well. / Voilà votre Feu de veille. Une face de mana, ou qui soigne ou donne du mana, ajoute 1 feu dès qu’elle tombe, relances comprises. Avec Garde de braise, une Garde relancée l’attise aussi. | **That is your Watchfire. A face that heals or gives mana feeds it 1 fire, even at full health. Keep those faces.** / **Voilà votre Feu de veille. Une face qui soigne ou donne du mana lui ajoute 1 feu, même en pleine santé. Gardez ces faces.** | Keep healing faces even at full health: the overflow is fire (Core, A4). Ember Ward moves to the starters step. |
| `practice_mage_spell` (the Drawer) | Now draw a line, between rolls, before you confirm. Use the ink you poured! / Tirez un trait maintenant, entre deux jets, avant de confirmer. Servez-vous de l’encre versée ! | **Now draw a line before you confirm: it spends the ink you poured. Pour first, then draw!** / **Tirez maintenant un trait avant de confirmer : il dépense l’encre versée. D’abord verser, ensuite tirer !** | The manager's reading of Core: pour, then draw before confirming. Core's doc says "cast before the die so the pour has room": see section 6. |

## 2. The jargon in the other practice lines

| Key | Before (EN / FR) | After (EN / FR) |
|---|---|---|
| `practice_face` | That face is what you do this round: a strike, a guard, a heal, or mana. Tap the die and I will tell you what it does. / Cette face, c’est ce que vous faites ce tour : une frappe, une garde, un soin ou du mana. Touchez le dé et je vous dis ce qu’elle fait. | That face is what you do this round: hit, guard, heal or mana (spell power). Tap the die to read it. / Cette face, c’est ce que vous faites ce tour : frapper, parer, soigner ou du mana (la force des sorts). Touchez le dé pour la lire. |
| `practice_face_mage` | …a strike, a guard, a heal, or ink. Tap the die and I will tell you what it does. / …une frappe, une garde, un soin ou de l’encre. Touchez le dé et je vous dis ce qu’elle fait. | That face is what you do this round: hit, guard, heal or ink (line power). Tap the die to read it. / Cette face, c’est ce que vous faites ce tour : frapper, parer, soigner ou de l’encre (la force des traits). Touchez le dé pour la lire. |
| `practice_reroll` | Not the face you wanted? Reroll it, twice a round. Tap a die to keep it, and it stays put. Try one now! / Pas la face voulue ? Relancez-la, deux fois par tour. Touchez un dé pour le garder : il reste en place. Essayez ! | Not the face you wanted? Roll it again: that is a reroll, twice a round. Tap a die to keep it. Try one now! / Pas la face voulue ? Relancez-la, deux fois par tour. Touchez un dé pour le garder. Essayez ! |
| `practice_close` | That is the fight! The rest is the climb: the Heat, the doors, the merchant by the fire (I hope for bread). Finish the dummy, or end the practice. / Voilà le combat ! Le reste, c’est l’ascension : la Chaleur, les portes, le marchand au coin du feu (j’espère du pain). Achevez le mannequin, ou finissez l’entraînement. | That is the fight! The rest is the climb: floors, doors to choose, merchants at the fire (I hope for bread). Finish the dummy, or end the practice. / Voilà le combat ! Le reste, c’est l’ascension : des étages, des portes à choisir, des marchands au coin du feu (j’espère du pain). Achevez le mannequin, ou finissez l’entraînement. |
| `practice_warrior_meter` | That is your Fury. Each striking face carves 1 the moment it lands, rerolls too, and a face you roll away keeps its notch. / Voilà votre Fureur. Chaque face qui frappe en grave 1 dès qu’elle tombe, relances comprises, et une face relancée garde son cran. | That is your Fury. Each face that hits adds 1 point the moment it lands, even if you roll it away after. / Voilà votre Fureur. Chaque face qui frappe ajoute 1 point dès qu’elle tombe, même si vous la relancez ensuite. |
| `practice_warrior_strike` | At 5, your next damaging face is a heavy blow, and it spends all the Fury. Confirm it! / À 5, votre prochaine face de dégâts est un coup lourd, et elle dépense toute la Fureur. Confirmez-la ! | At 5, your next hit is a heavy blow, and it uses up the Fury. Confirm it! / À 5, votre prochain coup est un coup lourd, et il épuise la Fureur. Confirmez-le ! |
| `practice_rogue_meter` | That is your Edge. Each striking face adds 1 the moment it lands, rerolls too, and it carries from round to round. / Voilà votre Fil. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises, et il passe d’un tour à l’autre. | That is your Edge. Each face that hits adds 1 point by itself, and the points stay from round to round. / Voilà votre Fil. Chaque face qui frappe ajoute 1 point toute seule, et les points restent d’un tour à l’autre. |
| `practice_rogue_strike` | At 5, your strike is an Edge strike: both hits of the Flurry are sure criticals, and the Edge is spent. Sneaky! / À 5, votre frappe est une frappe de Fil : les deux coups de la Rafale sont des critiques sûrs, et le Fil est dépensé. Sournois ! | At 5, your strike is an Edge strike: both quick hits are critical (extra strong), every time. The Edge is used up. / À 5, votre frappe est une frappe de Fil : vos deux coups rapides sont critiques (très forts), à coup sûr. Le Fil est épuisé. |
| `practice_cleric_burn` | The fire takes the dummy’s blow before you do, and when the round ends it burns the dummy with what is left. I like it: it is warm. / Le feu encaisse le coup du mannequin avant vous, et à la fin du tour il brûle le mannequin de ce qui reste. Je l’aime bien : il est chaud. | The fire takes the dummy’s hit before you do. At the round’s end, what is left burns the dummy. I like it: it is warm. / Le feu encaisse le coup du mannequin avant vous. En fin de tour, ce qui reste brûle le mannequin. Je l’aime bien : il est chaud. |
| `practice_ranger_meter` | That is your Aim. Each striking face adds 1 the moment it lands, rerolls too. With Steady Breath, a face that does not strike adds 1 as well, once a round. / Voilà votre Visée. Chaque face qui frappe ajoute 1 dès qu’elle tombe, relances comprises. Avec Souffle posé, une face qui ne frappe pas ajoute aussi 1, une fois par tour. | That is your Aim. Each face that hits adds 1 point the moment it lands, even on a reroll. / Voilà votre Visée. Chaque face qui frappe ajoute 1 point dès qu’elle tombe, même relancée. |
| `practice_ranger_scatter` | Careful: at 5, a striking face that lands scatters all your Aim. The Trail shows your next face, and the bar warns you when a reroll would scatter it. / Attention : à 5, une face qui frappe en tombant disperse toute votre Visée. La Piste montre votre prochaine face, et la jauge vous prévient quand une relance la disperserait. | Careful: at 5, another face that hits wipes out all your Aim. The Trail shows what comes next, and the bar warns you before a reroll would. / Attention : à 5, une autre face qui frappe efface toute votre Visée. La Piste montre la suite, et la jauge vous prévient avant qu’une relance le fasse. |
| `practice_ranger_shot` | At 5, the strike you confirm is a Called Shot: ×1.5, and it pierces. At the top, confirm rather than reroll! / À 5, la frappe que vous confirmez est un Tir visé : ×1,5, et il perce. Au sommet, confirmez plutôt que de relancer ! | At 5, your strike is a Called Shot: 1.5 times stronger, and it goes through armour. At the top, confirm; do not reroll! / À 5, votre frappe est un Tir visé : 1,5 fois plus fort, et il passe l’armure. Au sommet, confirmez, ne relancez pas ! |
| `practice_mage_meter` | That is your ink, the well every line draws from. An Ink face pours in the moment it lands, even on a reroll, and what poured stays. Reroll to fish for more! / Voilà votre encre, l’encrier où puise chaque trait. Une face d’encre s’y verse dès qu’elle tombe, même relancée, et ce qui est versé reste. Relancez pour en pêcher davantage ! | That is your ink: every line you draw spends it. An Ink face pours in the moment it lands, and what poured stays, even if you roll it away. / Voilà votre encre : chaque trait que vous tirez la dépense. Une face d’encre s’y verse dès qu’elle tombe, et ce qui est versé reste, même si vous la relancez. |

## 3. The starters step: say only the one that works now

Each calling now says its first starter and what it does, in plain words; the later two are left to the first time they open
(the lock line `starter_locked` already says "opens on floor N"). "Starter" is not said: it is "your first power" (the Drawer, whose bar says First strokes: "your first stroke"), as the manager asked.

| Key | Before (EN / FR) | After (EN / FR) |
|---|---|---|
| `practice_warrior_starters` | Your starters. Set Your Feet works from floor 1, True Edge from floor 5, Blood Price from floor 10. Your Bastion arts join the bar as you climb. / Vos départs. Prendre appui dès l’étage 1, Vrai tranchant dès l’étage 5, Prix du sang dès l’étage 10. Vos arts du Bastion rejoignent la jauge en montant. | Your first power is Set Your Feet: a guard face fills your armour bar. Tap (i) to read it. / Votre premier pouvoir : Prendre appui. Une face de garde remplit votre barre d’armure. Touchez (i) pour le lire. |
| `practice_rogue_starters` | Your starters. Quick Hands works from floor 1, Twist the Knife from floor 5, Low Blow from floor 10. Tap (i) to read them. / Vos départs. Mains lestes dès l’étage 1, Retourner la lame dès l’étage 5, Coup bas dès l’étage 10. Touchez (i) pour les lire. | Your first power is Quick Hands: a weak face you roll away still adds 1 Edge, once a round. Tap (i) to read it. / Votre premier pouvoir : Mains lestes. Une face faible que vous relancez ajoute quand même 1 Fil, une fois par tour. Touchez (i) pour le lire. |
| `practice_cleric_starters` | Your starters. Ember Ward works from floor 1, Bank the Coals from floor 5, Sanctuary from floor 10. Tap (i) to read them. / Vos départs. Garde de braise dès l’étage 1, Garder la braise dès l’étage 5, Sanctuaire dès l’étage 10. Touchez (i) pour les lire. | Your first power is Ember Ward: a guard face you roll away still feeds the fire, once a round. Tap (i) to read it. / Votre premier pouvoir : Garde de braise. Une face de garde que vous relancez nourrit quand même le feu, une fois par tour. Touchez (i) pour le lire. |
| `practice_ranger_starters` | Your starters. Steady Breath works from floor 1, Hobble from floor 5, Patience from floor 10. Tap (i) to read them. / Vos départs. Souffle posé dès l’étage 1, Entrave dès l’étage 5, Patience dès l’étage 10. Touchez (i) pour les lire. | Your first power is Steady Breath: a face that does not hit still adds 1 Aim, once a round. Tap (i) to read it. / Votre premier pouvoir : Souffle posé. Une face qui ne frappe pas ajoute quand même 1 Visée, une fois par tour. Touchez (i) pour le lire. |
| `practice_mage_starters` | Your first strokes, by the bar. Full Nib works from floor 1, Both Strokes from floor 5, Open Nib from floor 10. Tap (i) to read them. / Vos premiers traits, près de la jauge. Plume pleine dès l’étage 1, Deux traits dès l’étage 5, Plume ouverte dès l’étage 10. Touchez (i) pour les lire. | Your first stroke is Full Nib: ink that lands just short of full tops itself up, once a round. Tap (i) to read it. / Votre premier trait : Plume pleine. L’encre qui tombe à peine sous le plein se remplit, une fois par tour. Touchez (i) pour le lire. |

## 4. Three things before floor 1 (new lines, one each)

New text; the keys and the place are Core's and UX's (a bubble after the practice's close, or three short lines on the Tower's start page).

| Idea | EN | FR |
|---|---|---|
| The goal | The goal: climb {n} floors, to the top of the Tower. | Le but : grimper {n} étages, jusqu’au sommet de la Tour. |
| If you fall | If you fall, that climb ends, and you start a new one from floor 1. | Si vous tombez, cette ascension s’arrête, et vous en recommencez une depuis l’étage 1. |
| What you keep | You keep your Ash Marks, what you unlocked and your clans’ favour. Coins, gear and cards are lost. | Vous gardez vos Marques de cendre, ce que vous avez débloqué et la faveur des clans. Pièces, équipement et cartes sont perdus. |

(`{n}` is the number of floors, which Core fills: no figure is written in the text. The "what you keep" line is **unconfirmed**: section 6.)

## 5. One line the first time each matters (new lines)

| Moment (the manager's list for 423) | EN | FR |
|---|---|---|
| The first big blow an enemy announces | A big blow is coming! Break it (hit hard, stun it, strike its weakness) or brace. | Un gros coup arrive ! Brisez-le (frappez fort, étourdissez-le, visez sa faiblesse) ou protégez-vous. |
| The first card choice | A card choice: first, is it better than what you wear? Then take the kind your calling likes. | Une carte à choisir : d’abord, est-elle meilleure que ce que vous portez ? Ensuite, prenez celle que votre vocation aime. |
| *(optional)* Block, the first time you gain some | Block stays with you all fight: it soaks each blow first, and empties when the fight ends. | La parade reste toute la bataille : elle absorbe chaque coup d’abord, et se vide quand le combat finit. |
| *(optional)* Your calling's bar, the first time it fills | Your calling’s bar is your best trick: fill it, then spend it, every fight. | La jauge de votre vocation est votre meilleur atout : remplissez-la, puis dépensez-la, à chaque combat. |

## 5b. One short hint per calling on the Reroll button or its bar (for 424)

About 30 characters, EN + FR. `{n}` is a slot the fight fills.

| Calling | EN | FR |
|---|---|---|
| Carver | Rerolled strikes still add Fury | Coup relancé = Fureur gardée |
| Inker | Keep good dice: Edge fills itself | Gardez : le Fil monte tout seul |
| Tracker | About to lose your Aim! | Vous allez perdre votre Visée ! |
| Drawer | Ink already poured stays | L’encre versée reste |
| Kindler | The fire will burn {n} | Le feu brûlera {n} |

The Tracker's hint shows only when a reroll would wipe the Aim (Core's `nextScatters`), so it is a warning, not a standing text.

## 5c. The Inker's step, by words alone

The step waits for a full Edge. With the practice's fixed first rolls the Edge fills on its own: five landings in three rounds. So
"keep your good faces and confirm them until it is full" works by words alone, and **Next** always moves the step on. No change to
what the step waits for is needed, unless Core wants the step to wait for the Edge strike itself (the payoff), which is the same
moment.

## Core's answers (22 December, from the code on main 2.10.411)

1. **Tracker.** The practice line is right (the scatter is at 5): a hitting face landing with Aim already at 5 scatters it; the face that carves the 5th is itself the Called Shot when confirmed. Once the bar is full, stop rerolling and confirm.
2. **Carver.** The face that lands and brings Fury to 5 is the heavy blow when confirmed; the practice step sees 5 as soon as that face lands. "Stop at 4" meant "stop once the face just landed brings you to 5".
3. **Drawer.** Both phrasings are one rule: cast when you can pay, before you reroll, so the next pour has room.
4. **What you keep when you fall.** The Marks (every climb, won or lost), everything unlocked, the calling's mastery points and the clans' favour. Lost: coins, gear, cards, dice won, the oath. `{n}` floors is fine.
5. **Cards.** First: is it an upgrade to what you wear? Then the kind your calling wants (Drawer and Kindler: rank-ups; Carver and Inker: stat cards; the Kindler spells too).
6. **Block** lasts all fight (the armour meter soaks each blow first and carries over, up to its cap, until the fight ends). My first line was wrong and is replaced above.
7. **Wind-up.** "Guard now" is not the best line: it is best to break it (a quarter of its health in one round, a stun, or a hit on its weakness), otherwise it lands double; if not, brace (Defend faces fill the meter; Drawer Mana faces too; the Kindler's fire takes blows first). The line above says that.

The user prefers the original style for the practice lines: sections 2 and 3 above are a reference only (on hold); only the Inker's line, the new lines of sections 4 and 5 and the hints of 5b go forward.

## 6. Questions for Core (answered; kept for the record)

(Block counts double against an announced big blow, from the manager's brief of 22 December; checked in 7 below.)

1. **Tracker, where to stop.** Core's A5 says "at 4 Aim, stop rerolling if the next face strikes: it would scatter"; the practice line says the scatter comes when a hitting face lands **at 5**. Which is right, 4 or 5? I kept "at 5, another face that hits wipes out all your Aim", as the fight's rule reads.
2. **Carver, "stop at 4".** The practice step waits for the Fury to be at 5. If the player stops at 4 and confirms, does the heavy blow come at 4 (so the step never sees 5), or does the confirmed face carve the fifth point? Say which and I will adjust the line (Next always moves the step on).
3. **Drawer, which order.** Core's best play: "cast before the die, so the pour has room". The manager's brief: "pours, then draws before confirming". The practice's first rolls fix the order (a Focus pour first, then a spell); I wrote "Pour first, then draw". Please confirm this is the line to teach.
4. **What you keep when you fall.** Is it the Ash Marks and what was unlocked, only the Marks, or also clan favour? And is the goal floor count a slot we can fill, or fixed text?
5. **The card choice.** What is the one thing to look at first (what it does, its rarity, its cost)? I wrote "what it does".
6. **Block.** Confirm "only lasts for the next blow": in the armour meter and the Defend face it may last until drained.
7. **The wind-up.** Is "guard now" the right action when a foe winds up a big blow (build Block, or the Kindler's fire soaks it)? One line fits all five callings only if so.
8. **Where the new lines go** (sections 4 and 5 have no key today): Core and UX to name keys and triggers.
